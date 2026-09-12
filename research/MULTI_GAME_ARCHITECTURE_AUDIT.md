# Auditoría para convertir Gachy en multi-juego

Fecha: 2026-09-12

Actualización de implementación (2026-09-12): las Fases A-C descritas en esta
auditoría ya se implementaron para historial, importación local, persistencia,
pity básico y transferencia UIGF 4.2 de Genshin Impact, Honkai: Star Rail y
Zenless Zone Zero. El planner, los recursos y los catálogos de objetos siguen
habilitados únicamente para Genshin; no se aplican silenciosamente a otros
juegos.

## Estado implementado de la Fase A

La frontera multi-juego ya está incorporada y los tres juegos están habilitados:

- `GameId` y `GameAccountKey` hacen que la identidad persistente sea
  `(game_id, uid)` y generan IDs internos con namespace.
- `GameAdapterRegistry` registra `GenshinGameAdapter` y adaptadores HoYoverse
  configurados independientemente para Star Rail y Zenless.
- `GameDescriptor` encapsula vocabulario, capacidades, pools, recursos y
  formatos de intercambio por juego.
- `PullRecord` proporciona el contrato neutral de historial sin forzar que los
  demás juegos llamen "wish" a sus tiradas.
- El flujo de importación obtiene su implementación desde el adaptador activo,
  en lugar de construir una dependencia de Genshin desde la UI.
- SQLite nace directamente con el esquema canónico v1: `accounts` usa la clave
  única `(game_id, uid)` y los auth bindings usan
  `(game_id, authkey_fingerprint)`.

No hay migraciones, aliases de esquema ni lectura de bases del producto viejo.
La base v1 nace con `game_id`; los IDs de cuenta y tirada están namespaced. HSR
modela por separado sus seis historiales, incluidos los códigos 21/22 de
colaboración cuyo pity no se mezcla con 11/12. ZZZ normaliza el `rank_type` de
API/UIGF (2/3/4) al dominio común (3/4/5) y lo revierte al exportar.

## Veredicto original (histórico)

La implementación actual es sólida para Genshin Impact, pero no es todavía una
arquitectura multi-juego. La extracción local ya está dividida en piezas útiles,
pero el dominio, la persistencia, las reglas de pity, el planner, los recursos y
los formatos de intercambio están modelados con conceptos propios de Genshin.

No conviene añadir Star Rail y ZZZ copiando `GenshinWishImporter`. Primero debe
crearse una frontera de juego y hacer que Genshin sea el primer adaptador. Como
Gachy 1.0 todavía usa un esquema limpio de versión 1 y no migra datos del producto
anterior, este es el momento menos costoso para corregir las claves de base de
datos.

## Qué hacen los seis scripts

Los seis comparten el mismo algoritmo general:

1. Localizan el log del cliente y derivan la carpeta del juego.
2. Eligen el `webCaches` más reciente.
3. Copian `Cache/Cache_Data/data_2` a un archivo temporal.
4. Separan el contenido binario con `1/0/` y extraen URLs HTTPS.
5. Ordenan candidatas por `timestamp`, prueban la más reciente y aceptan
   `retcode == 0`.
6. Copian al portapapeles la URL completa, incluido el `authkey`.

| Juego | Descubrimiento de instalación | Firma de URL | Diferencia Global/CN |
|---|---|---|---|
| Genshin Impact | `output_log.txt`; busca `GenshinImpact_Data` o `YuanShen_Data` | `webview_gacha`; reescribe a `/gacha_info/api/getGachaLog` | Cambian ruta local y host API: `hk4e-sg.hoyoverse.com` / `hk4e.mihoyo.com` |
| Honkai: Star Rail | `Player.log` o `Player-prev.log`; línea `Loading player data from ...data.unity3d` | `getGachaLog` o `getLdGachaLog` | Solo cambia la ruta local Cognosphere/miHoYo; conserva la URL extraída |
| Zenless Zone Zero | `Player.log` o `Player-prev.log`; línea `[Subsystems] Discovering subsystems at path .../UnitySubsystems` | `getGachaLog` | Solo cambia la ruta local inglesa/china; conserva la URL extraída |

La diferencia importante no es Wish/Warp/Signal: la tubería de Chromium es casi
la misma. Lo variable es un adaptador pequeño compuesto por descubrimiento del
juego, firmas aceptadas, normalización del endpoint, parámetros/pools y mapeo de
respuesta.

## Comparación con Gachy actual

### Lo que ya está bien separado

- `GenshinLogParser`, `WebCacheLocator`, `WishUrlExtractor`, `GachaLogClient` y
  `GachaResponseMapper` separan descubrimiento, caché, credenciales, red y mapeo.
- `WebCacheLocator` ya implementa la parte común de `webCaches` de forma más
  robusta que los scripts: ordena por modificación y conserva una ruta legacy.
- El cliente pagina, clasifica errores y aplica reintentos/rate limit.
- La implementación de seguridad es superior a los scripts: requiere HTTPS,
  valida host/puerto/ruta, no guarda ni registra el `authkey`, no lo expone al
  estado de UI y no lo copia al portapapeles. Solo persiste un fingerprint.
- El repositorio de historial abstrae Drift de la UI.

### Dónde está el acoplamiento real

| Capa | Evidencia actual | Consecuencia multi-juego |
|---|---|---|
| Entrada de dominio | `LocalGameBridge.importWishes()` no recibe juego y su implementación crea siempre `GenshinWishImporter` | No se puede seleccionar adaptador |
| Orquestación | `GenshinWishImporter` conoce parser, caché, URL, banners `301/302/200/500`, API, UID, sync, DB y backup | Duplicarlo produciría tres importadores monolíticos |
| Credenciales | `WishAuthContext` usa nombres y defaults `hk4e_global`, `webview_gacha`, `gacha_type` | Star Rail/ZZZ quedan obligados a fingir ser Genshin |
| Cuenta | `accounts.uid` es único global y `Account` no tiene `gameId` | Un UID de otro juego no puede coexistir si coincide; tampoco se sabe a qué juego pertenece |
| Historial | Tabla/modelo/repositorio se llaman `wishes`; clave única `(accountId, externalWishId)` | El vocabulario y la identidad no expresan juego |
| Pools | `BannerType` fija Character/Weapon/Standard/Chronicled/Beginner y códigos de Genshin | No representa pools y categorías propias de los otros juegos |
| Reglas | Pity, 50/50, Capturing Radiance y Epitomized Path están en el dominio compartido | Aplicarían reglas incorrectas fuera de Genshin |
| Recursos/planner | `primogems`, `intertwinedFates`, `acquaintFates` y reglas del planner | No puede modelar monedas ni costes por juego |
| Intercambio | Implementación centrada en UIGF 4.2 y modelos `hk4e` | Los formatos de otros juegos necesitan codecs/adaptadores independientes |
| Metadata | Catálogos y proveedores se asumen de Genshin | IDs, tipos, banners y arte visual pueden colisionar |

La medición de superficie confirma que no es solo nomenclatura: 96 de 314
archivos Dart no generados mencionan Genshin/HK4E y 158 mencionan Wish/Wishes.
No todos deben renombrarse, porque la terminología de Genshin debe sobrevivir
dentro de su adaptador y su presentación específica.

## Arquitectura objetivo

```text
UI de Gachy
  -> contexto activo (gameId + accountId)
  -> casos de uso neutrales (importar, listar pulls, calcular pity, planificar)
  -> GameAdapterRegistry
       -> GenshinAdapter
       -> StarRailAdapter
       -> ZenlessAdapter
  -> repositorios neutrales
  -> SQLite con game_id en identidades y claves
```

Contrato sugerido (conceptual, no API definitiva):

```dart
abstract interface class GameAdapter {
  GameId get id;
  GameVocabulary get vocabulary;
  LocalSessionExtractor get localSessionExtractor;
  GachaApiAdapter get api;
  PoolCatalog get pools;
  PullRulesEngine get rules;
  ResourceRules get resources;
  TransferCodecRegistry get transferCodecs;
}
```

El núcleo debería hablar de `PullRecord`, `PoolId`, `GameAccount`,
`ImportAuthContext` y `GameId`. La UI obtiene del adaptador las palabras visibles:
Genshin muestra “Deseos”, Star Rail “Saltos/Warp” y ZZZ “Señales/Signal”. No hace
falta borrar “Wish” dentro del adaptador de Genshin.

## Cambio mínimo de base de datos antes de ampliar

1. Añadir `game_id` obligatorio a `accounts` y hacer única la pareja
   `(game_id, uid)`, no `uid` a secas.
2. Guardar `game_id` también en pulls/import sessions/auth bindings/checkpoints o
   garantizarlo de manera inequívoca mediante la FK de cuenta. Para credenciales,
   usar al menos `(game_id, authkey_fingerprint)`.
3. Neutralizar `wishes` a `pulls` ahora, o mantener el nombre físico temporalmente
   y exponer modelos/repositorios neutrales. La segunda opción reduce el cambio
   inmediato, pero deja deuda explícita.
4. Hacer que cualquier clave externa y cache de metadata esté namespaced por
   juego: `(game_id, external_pull_id)` y `(game_id, item_id)`.
5. Separar estado de mecánicas especiales. `weapon_fate_states` y Capturing
   Radiance deben pertenecer al módulo Genshin, no al contrato común.

## Secuencia recomendada

### Fase A — frontera sin cambiar comportamiento (completada)

- Crear `GameId`, `GameAccountKey` y contexto activo de juego/cuenta.
- Introducir `GameAdapterRegistry` y envolver la implementación actual como
  `GenshinAdapter`.
- Exponer contratos neutrales nuevos sin aliases para formatos históricos.
- Definir directamente el esquema canónico v1 multi-juego y agregar pruebas de
  aislamiento.

### Fase B — extraer el pipeline común

- Reutilizar un `ChromiumWebCacheLocator` para los tres juegos.
- Crear estrategias independientes para analizar `output_log.txt`, la línea
  `Loading player data from` y la línea `Discovering subsystems`.
- Parametrizar allowlist de hosts, patrones de endpoint y construcción de query
  por adaptador. No aceptar cualquier subdominio solo porque termina en
  `hoyoverse.com`/`mihoyo.com`; cada adaptador debe declarar hosts exactos.
- Mantener validación de candidatos dentro de la app y nunca copiar authkeys.

### Fase C — incorporar un segundo juego verticalmente

- Implementar primero Star Rail de extremo a extremo: detección, importación,
  persistencia, historial y pity básico.
- Añadir fixtures sanitizados de respuestas reales antes de codificar reglas.
- Solo después añadir planner, recursos, metadata y formatos de intercambio.
- Usar ese segundo adaptador para corregir el contrato; luego ZZZ debería requerir
  principalmente implementación, no otra reescritura del núcleo.

## Decisión de publicación

- Si Gachy 1.0 se anuncia explícitamente como herramienta para Genshin, la
  arquitectura actual es publicable y la ampliación puede llegar después con una
  migración.
- Si Gachy 1.0 se anuncia como gestor de Genshin + Star Rail + ZZZ, todavía no es
  publicable con esa promesa: hoy solo soporta Genshin.
- Si el objetivo cercano es multi-juego, conviene completar al menos la Fase A
  antes de publicar. Así se evita estrenar una base de usuarios con un esquema
  `uid` global y luego migrar identidades reales bajo presión.

## Seguridad de los scripts de referencia

La inspección estática de estas seis copias encontró acceso de red solo mediante
`Invoke-WebRequest` a la URL oficial extraída/normalizada y escritura al
portapapeles. Las copias de Genshin también contienen un flujo opcional que se
relanza como administrador. Aunque estas versiones concretas no muestran envío
de datos a StarDB, `iwr <URL> | iex` ejecuta contenido remoto mutable y no debería
ser el mecanismo de Gachy. La implementación interna actual es el modelo correcto
de seguridad; hay que generalizarla mediante adaptadores.
