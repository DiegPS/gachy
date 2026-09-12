# Auditoría de promesas de interfaz — 10 de septiembre de 2026

## Estado de las correcciones

Los nueve hallazgos están corregidos en el código. La descripción original se conserva debajo como registro del diagnóstico; sus referencias de línea corresponden a la versión auditada, no al código corregido.

| # | Comportamiento corregido | Implementación y cobertura |
| --- | --- | --- |
| 1 | Un objetivo vencido invalida la cronología y muestra su estado. | Validación en el motor, reloj inyectable y actualización automática al vencer. Pruebas del motor y del ciclo de vida del proveedor. |
| 2 | Los puntos de destino corresponden a una cuenta, un arma y un banner concretos. | Selección de arma, estado persistente compartido y validación de identidad antes de aplicar la garantía. Gachy 1.0 crea directamente el esquema canónico con estas identidades. Con pity 42, el punto coincidente reduce 118 a 38; otros banners o armas no lo hacen. |
| 3 | Los totales terminan en la última ejecución de la cola; la viabilidad respeta cada vencimiento. | El resumen y las ramas usan el mismo registro de recursos, conservando restos de protogemas. Ingresos diarios y de 42 días siguen un calendario estable; un ingreso tardío no financia un objetivo anterior. |
| 4 | Una cuenta nueva puede crear, activar, editar y borrar ingresos. | Editor con plantillas deshabilitadas al crearse, importes, frecuencias y fechas configurables; validación común y persistencia por cuenta. Pruebas del flujo de interfaz y de SQLite reabierto. |
| 5 | Los objetivos admiten fechas manuales o selección de un banner conocido y edición posterior. | Editor reutilizable, fechas oficiales resueltas para el servidor de la cuenta, identidad persistida y origen de fechas visible. Se conserva el orden al editar. |
| 6 | «Un intento» comunica el coste del próximo cinco estrellas y la probabilidad de obtener el objeto. | Encabezados y métricas específicos; validación de exactamente una copia adicional. Pruebas de C6 inválido, fechas editables y matriz con probabilidad del arma. |
| 7 | El comando «Crear punto de recuperación» crea la copia y confirma el resultado. | Llama al mismo servicio que la pantalla de copias, con protección contra operaciones simultáneas y aviso de error. Prueba de ejecución desde Ctrl+K. |
| 8 | Alt+A abre el cambio de cuenta. | El atajo mostrado y el ejecutado proceden del mismo registro de comandos. Prueba de teclado sobre el shell. |
| 9 | El historial conserva el orden global tras filtrar, borrar o deshacer. | Una ruta de carga aplica el orden a todas las coincidencias cuando es necesario y descarta respuestas de consultas anteriores. Regresión con más de 200 coincidencias. |

La lógica de configuración se separó de los formularios; los proveedores de banners, pity y puntos de destino se extrajeron de Resumen para compartirlos con el Planificador sin dependencia circular. El motor consume fechas e identidades resueltas y no consulta un catálogo mutable por nombre.

### Verificación de las correcciones

- `flutter analyze --no-pub`: sin incidencias.
- `flutter test --no-pub --reporter expanded`: **368 pruebas correctas, 21 omitidas, 0 fallos**. Las omisiones ya estaban declaradas en el proyecto para pruebas del equipo local, red real y migraciones anteriores al lanzamiento.
- `flutter build windows --no-pub`: compilación Release correcta; ejecutable en `build/windows/x64/runner/Release/gachy.exe`.
- `git diff --check`: sin errores de formato del diff.

Se añadieron regresiones en `test/domain/services/ui_contract_audit_test.dart`, `test/domain/services/planner_configuration_test.dart`, `test/database/planner_configuration_persistence_test.dart`, `test/features/planner/planner_state_lifecycle_test.dart` y `test/ui/planner_contract_widgets_test.dart`; se amplió `test/features/wishes/wish_history_sort_test.dart`.

Las pruebas usan bases y directorios aislados. La interfaz se verificó mediante pruebas de widgets; no se realizó una sesión interactiva del ejecutable, una importación contra HoYoverse ni una modificación de la base de datos real del usuario.

## Alcance y resultado

La auditoría inicial revisó el código de las pantallas principales, sus callbacks, proveedores y persistencia, y comprobó el motor del planificador mediante cuatro pruebas de diagnóstico. En esa fase no se modificó la lógica de producción ni se realizó una sesión interactiva de la aplicación. Las correcciones y su validación se documentan arriba.

El mayor desfase está en el planificador: dispone de cálculos y modelos que la interfaz no permite configurar correctamente. No encontré evidencia de que la entrada normal de producción use los repositorios de demostración: `lib/main.dart` crea la base de producción y `database_provider.dart` exige una base o una inyección explícita. La existencia de `mock_data.dart` no demuestra datos ficticios en producción.

P1 = puede inducir decisiones con un resultado incorrecto. P2 = funcionalidad incompleta o promesa de interacción incumplida.

## 1. P1 — Objetivos vencidos todavía aparecen seguros

- **Promesa:** evaluar si se puede conseguir un objetivo dentro de su disponibilidad.
- **Resultado:** la validación recibe `now`, pero únicamente compara la ejecución con `availableFrom`; no rechaza una ejecución anterior a hoy. Con 180 deseos, un objetivo que venció ayer obtiene `isChronologyValid = true` y `areAllTargetsSafe = true`.
- **Evidencia:** `lib/domain/services/planner_engine.dart:56`, especialmente la validación en la línea 106. Reproducido en la primera prueba de diagnóstico.
- **Corrección:** rechazar fechas de ejecución anteriores a hoy y mostrar el objetivo como vencido, con una acción para actualizarlo o retirarlo. También hay que invalidar el cálculo al cambiar el día: actualmente el proveedor no observa un reloj.

## 2. P1 — Los puntos de destino no llegan a funcionar para el primer objetivo de arma

- **Promesa:** configurar el estado del banner y usarlo para calcular el presupuesto del arma.
- **Resultado:** `weaponPityProvider` sí transmite el número configurado; sin embargo, `evaluatePlan` construye el estado sin identidad del arma elegida ni del banner. La comprobación de garantía requiere ambas. Además, el formulario de objetivo guarda únicamente un nombre libre y omite `canonicalItemId` y `bannerInstanceId`.
- **Reproducción:** con pity 42, el presupuesto sigue siendo 118 tanto con 0 como con 1 punto. La prueba proporciona incluso identidad al objetivo; la identidad del estado inicial continúa faltando.
- **Evidencia:** `lib/domain/services/planner_engine.dart:756`, `lib/domain/models/planner_state_machine.dart:129`, `lib/features/planner/presentation/planner_screen.dart:337`.
- **Corrección:** seleccionar un arma y un banner identificados, persistir la ruta elegida y conectar esa información con la simulación. No basta con reducir el presupuesto al detectar un punto: debe corresponder al arma y banner correctos.

## 3. P1 — El total disponible usa un horizonte fijo de 90 días

- **Promesa:** presentar recursos útiles para la cola y las fechas de los objetivos.
- **Resultado:** cada objetivo calcula ingresos hasta su fecha de ejecución, pero los indicadores generales calculan siempre 90 días. El veredicto general localizado también compara ese total con el presupuesto esperado.
- **Reproducción:** objetivo que vence mañana, sin reservas, ingreso de 160 protogemas diarias: el objetivo tiene 1 deseo disponible, pero el resumen tiene 90.
- **Evidencia:** `lib/domain/services/planner_engine.dart:1253`, `lib/features/planner/presentation/planner_screen.dart:469`, `lib/features/planner/presentation/planner_localization.dart:60`. Reproducido mediante prueba.
- **Corrección:** usar el horizonte real de la cola y comprobar cada vencimiento. Si se conserva un pronóstico a 90 días, etiquetarlo por separado y no usarlo para declarar viable la cola.
- **Alcance:** el cálculo se observa cuando hay ingresos persistidos, por ejemplo en un archivo restaurado o en demostración. El siguiente hallazgo bloquea su configuración normal en cuentas nuevas.

## 4. P2 — «Fuentes de ingresos» no permite crear ni personalizar fuentes

- **Promesa literal:** «Personaliza las protogemas futuras de encargos, eventos y suscripciones»; el texto también habla de plantillas inicialmente deshabilitadas.
- **Resultado:** el diálogo solo recorre fuentes existentes y muestra interruptores. No hay alta, edición de importe, fechas, frecuencia ni eliminación. La ruta de producción consultada no crea plantillas: los datos iniciales aparecen en `mock_data.dart` y en el sembrado de demostración. En una cuenta nueva el diálogo carece de fuentes que activar.
- **Evidencia:** `lib/features/planner/presentation/widgets/income_sources_dialog.dart:62`, `lib/features/planner/providers/planner_provider.dart:170`, `lib/data/repositories/drift/drift_planner_repository.dart:55`, `lib/l10n/app_es.arb:363`.
- **Corrección:** proporcionar plantillas reales y alta/edición con validación. Verificar el flujo con una base nueva, además de pruebas con fixtures.

## 5. P2 — Las fechas de los objetivos están fijadas a hoy y hoy + 21 días

- **Promesa:** planificar objetivos, disponibilidad y una cronología futura.
- **Resultado:** todas las altas desde la pantalla usan la misma ventana relativa de 21 días. El formulario no ofrece selector de fechas ni selección de banner; tampoco existe una acción de edición en las tarjetas, aunque el proveedor tenga `updateTarget`.
- **Reproducción:** añadir cualquier personaje o arma. Su nombre no determina el calendario; obtiene la ventana fija. No se puede modificar desde la tarjeta.
- **Evidencia:** `lib/features/planner/presentation/planner_screen.dart:35`, alta en la línea 337; `lib/features/planner/presentation/widgets/target_list_view.dart` ofrece mover y borrar.
- **Corrección:** selección explícita entre fechas manuales y un banner conocido, edición posterior y etiqueta visible del origen de las fechas. Un valor predeterminado es razonable; imponerlo sin poder cambiarlo no permite planificar otros escenarios.

## 6. P2 — La matriz de «un intento» sugiere garantía del objetivo

- **Promesa visual:** la matriz se titula con el nombre y las copias deseadas y conserva «Límite mecánico de garantía», además de porcentajes de confianza.
- **Resultado:** en `oneShot` se calcula el coste de llegar a un solo cinco estrellas. Los porcentajes describen ese ciclo, no la probabilidad de conseguir el objetivo o todas sus copias. La interfaz permite escoger C6 y mantiene esa presentación. C0 y C6 dan el mismo presupuesto en la prueba.
- **Evidencia:** `lib/domain/services/planner_engine.dart:308`, `lib/features/planner/presentation/widgets/scenario_matrix_card.dart:28` y línea 85.
- **Matiz:** limitar el coste a un ciclo es correcto para esta estrategia. El problema es el significado que comunica la matriz. El texto inferior sí menciona un intento, pero no cambia los encabezados y métricas ambiguos.
- **Corrección:** distinguir «coste hasta el próximo cinco estrellas» y «probabilidad de obtener el objetivo»; restringir o explicar las metas de múltiples copias en este modo.

## 7. P2 — «Crear instantánea» solo navega

- **Promesa:** ejecutar la creación de una copia desde la paleta de comandos.
- **Resultado:** el callback abre Copias y muestra un aviso de que se abrió el gestor. No llama a la creación de instantáneas.
- **Reproducción:** Ctrl+K → Crear instantánea. El usuario debe realizar otra acción en la pantalla de copias.
- **Evidencia:** `lib/ui/layout/app_shell.dart:135`.
- **Corrección:** ejecutar la creación y confirmar el resultado, o renombrar la acción a «Abrir gestor de instantáneas».

## 8. P2 — Se anuncia Alt+A sin implementar ese atajo

- **Promesa:** abrir el cambio de cuenta con Alt+A, mostrado junto al comando.
- **Resultado:** el manejador global contempla Ctrl+I, Ctrl+K, Ctrl+coma, Ctrl+E y Ctrl+Z. La búsqueda en `lib` no encuentra un manejador de Alt+A. El comando seleccionado con clic sí funciona.
- **Evidencia:** `lib/ui/layout/app_shell.dart:100` y manejador desde la línea 242.
- **Corrección:** implementar el atajo y comprobarlo con foco en distintos controles, o retirar la indicación.

## 9. P2 — El historial pierde el orden global al recargar con un filtro

- **Promesa:** mantener el orden seleccionado al cambiar una búsqueda o filtro.
- **Resultado:** `setSorting` carga todas las páginas para ordenar globalmente. Sin embargo, `loadWishes` conserva el criterio, carga solo 200 registros y ordena esa primera página; los cambios de filtro invocan esa ruta. Con más de 200 coincidencias, las filas anteriores fuera de esa página quedan fuera del orden visible hasta cargar más.
- **Reproducción propuesta:** ordenar por fecha ascendente o nombre, cambiar un filtro que conserve más de 200 coincidencias y comparar el primer registro con el resultado completo. Confirmado por trazado del código; no ejecutado como prueba de interfaz.
- **Evidencia:** `lib/features/wishes/providers/wish_history_provider.dart:153`, `:177`, `:241`, `:264`.
- **Corrección:** propagar el orden a la consulta y al cursor, o volver a materializar todas las coincidencias cuando el criterio conservado lo requiera.

## Validación inicial y prioridades del diagnóstico

En la auditoría inicial, `flutter test --no-pub test/domain/services/ui_contract_audit_test.dart --reporter expanded` reprodujo los defectos mediante **4 pruebas de diagnóstico**. Ese archivo ya se convirtió a pruebas de regresión que exigen el comportamiento corregido y amplían los casos límite. Las pruebas usan recursos aislados de la base real.

El orden recomendado en el diagnóstico fue corregir vencimientos y transmisión del estado del arma; unificar el horizonte presupuestario; completar fechas e ingresos en la interfaz; aclarar la matriz de un intento; reparar comandos y recargas del historial. La aceptación automatizada ahora cubre cuentas sin ingresos previos, persistencia real en SQLite temporal e historiales de varias páginas.
