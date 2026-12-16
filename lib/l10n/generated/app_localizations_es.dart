// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get chooseGame => 'Elige un juego';

  @override
  String get chooseGameSubtitle =>
      'Selecciona el cliente cuyo historial de gacha quieres conectar.';

  @override
  String get addGameAccount => 'Añadir cuenta de juego';

  @override
  String get addGameAccountSubtitle =>
      'Abre el historial del juego seleccionado y Gachy identificará su UID.';

  @override
  String get automaticGachaImport => 'Importación automática de gacha';

  @override
  String get automaticGachaImportSubtitle =>
      'Lee la sesión local del juego seleccionado y la sincroniza de forma segura.';

  @override
  String gameInstallationDetected(String game) {
    return 'Instalación de $game detectada';
  }

  @override
  String searchingGameInstallation(String game) {
    return 'Buscando $game';
  }

  @override
  String historyCacheReady(String history) {
    return 'Caché de $history lista';
  }

  @override
  String historyCacheNotReady(String history) {
    return 'Caché de $history no disponible';
  }

  @override
  String prepareGameHistory(String history) {
    return 'Preparar $history';
  }

  @override
  String prepareGameAccountSteps(String game, String history) {
    return '1. Abre $game con la cuenta que quieres añadir.\n2. Abre $history y espera a que cargue.\n3. Regresa a Gachy y vuelve a comprobar.';
  }

  @override
  String prepareGameHistorySteps(String game, String history) {
    return '1. Abre $game.\n2. Abre $history y espera a que cargue.\n3. Regresa a Gachy y vuelve a comprobar.';
  }

  @override
  String get pityForThisPool =>
      'Pity calculado de forma independiente para este pool';

  @override
  String syncFromGame(String game) {
    return 'Sincronizar desde $game';
  }

  @override
  String syncFromGameDescription(String history) {
    return 'Lee $history desde el cliente local del juego.';
  }

  @override
  String get appTitle => 'Gachy';

  @override
  String get overview => 'Resumen';

  @override
  String get overviewTitle => 'Resumen de deseos';

  @override
  String get overviewSubtitle =>
      'Seguimiento de pity, viabilidad de tiradas e historial en tiempo real';

  @override
  String get wishHistory => 'Historial de deseos';

  @override
  String get pullPlanner => 'Planificador de tiradas';

  @override
  String get plannerTitle => 'Planificador de deseos y recursos';

  @override
  String get plannerSubtitle =>
      'Viabilidad secuencial de varios banners con presupuesto de peor caso e ingresos proyectados';

  @override
  String get statistics => 'Estadísticas';

  @override
  String get statisticsTitle => 'Estadísticas y análisis de deseos';

  @override
  String get statisticsSubtitle =>
      'Análisis empírico basado exclusivamente en tu historial local real';

  @override
  String get dataAndBackup => 'Datos y respaldos';

  @override
  String get settings => 'Ajustes';

  @override
  String get expandSidebar => 'Expandir barra lateral';

  @override
  String get collapseSidebar => 'Contraer barra lateral';

  @override
  String get selectAccount => 'Seleccionar cuenta';

  @override
  String get switchAccount => 'Cambiar cuenta';

  @override
  String get searchCommands => 'Buscar comandos';

  @override
  String get importWishes => 'Importar deseos';

  @override
  String get navigation => 'Navegación';

  @override
  String get accounts => 'Cuentas';

  @override
  String get dataImport => 'Importación de datos';

  @override
  String get safety => 'Seguridad';

  @override
  String get openPlanner => 'Abrir planificador de tiradas';

  @override
  String get openHistory => 'Abrir historial de deseos';

  @override
  String get openStatistics => 'Abrir estadísticas y análisis de pity';

  @override
  String get openBackup => 'Abrir datos y respaldos';

  @override
  String get openSettings => 'Abrir ajustes de la aplicación';

  @override
  String get createSnapshot => 'Crear punto de recuperación';

  @override
  String get typeAction => 'Escribe una acción o búsqueda…';

  @override
  String get noMatchingCommands => 'No hay comandos coincidentes';

  @override
  String get applicationSettings => 'Ajustes de la aplicación';

  @override
  String get settingsSubtitle =>
      'Configura apariencia, almacenamiento local, importaciones y respaldos verificados';

  @override
  String get general => 'General';

  @override
  String get language => 'Idioma';

  @override
  String get languageSubtitle => 'Selecciona el idioma activo de la interfaz';

  @override
  String get appearance => 'Apariencia';

  @override
  String get interfaceTheme => 'Tema de la interfaz';

  @override
  String get interfaceThemeSubtitle =>
      'Sigue Windows automáticamente o conserva una apariencia fija';

  @override
  String get system => 'Sistema';

  @override
  String get dark => 'Oscuro';

  @override
  String get light => 'Claro';

  @override
  String get compactSidebar => 'Barra lateral compacta';

  @override
  String get compactSidebarSubtitle =>
      'Reduce la navegación a iconos y maximiza el espacio de trabajo';

  @override
  String get dataStorage => 'Datos y almacenamiento';

  @override
  String get databaseLocation => 'Ubicación de la base SQLite local';

  @override
  String get openDirectory => 'Abrir carpeta';

  @override
  String get storageFootprint => 'Espacio utilizado';

  @override
  String get backupPolicies => 'Respaldos y políticas de seguridad';

  @override
  String get automaticSnapshots => 'Puntos de recuperación automáticos';

  @override
  String get automaticSnapshotsSubtitle =>
      'Conserva la última importación verificada de hoy y un respaldo del día o sesión anterior';

  @override
  String get snapshotRetention => 'Límite de respaldos manuales';

  @override
  String get snapshotRetentionSubtitle =>
      'Número máximo de respaldos conservados cuando tú creas puntos de recuperación manualmente';

  @override
  String get snapshotNow => 'Respaldar ahora';

  @override
  String get advanced => 'Mantenimiento avanzado de la base de datos';

  @override
  String get verifyIntegrity => 'Verificar integridad';

  @override
  String get vacuumDatabase => 'Compactar base de datos';

  @override
  String get radianceCalculations => 'Cálculos de Capturing Radiance (5.0+)';

  @override
  String get about => 'Acerca de la aplicación';

  @override
  String get wishHistorySubtitle =>
      'Base local permanente con recálculo de pity y validación de garantías';

  @override
  String get manualEntry => 'Entrada manual';

  @override
  String get allRarities => 'Todas las rarezas';

  @override
  String get allWishes => 'Todos los deseos';

  @override
  String get noWishesFound => 'No se encontraron deseos';

  @override
  String get historyLoadFailed => 'No se pudo cargar el historial de deseos';

  @override
  String get retry => 'Reintentar';

  @override
  String get dateServer => 'Fecha y hora (servidor)';

  @override
  String get itemName => 'Nombre del objeto';

  @override
  String get rarity => 'Rareza';

  @override
  String get type => 'Tipo';

  @override
  String get banner => 'Banner';

  @override
  String get resultGuarantee => 'Resultado / Garantía';

  @override
  String showingWishes(int loaded, int total) {
    return 'Mostrando $loaded de $total deseos';
  }

  @override
  String get backupManagement => 'Administración de datos y respaldos';

  @override
  String get backupManagementSubtitle =>
      'Respaldos SQLite verificados y portabilidad de datos UIGF 4.2';

  @override
  String get cancel => 'Cancelar';

  @override
  String get restore => 'Restaurar';

  @override
  String get delete => 'Eliminar';

  @override
  String get close => 'Cerrar';

  @override
  String get serverTime => 'hora del servidor';

  @override
  String get checkingCache => 'Revisando caché';

  @override
  String get syncingWishes => 'Sincronizando deseos';

  @override
  String get launchSyncChecking => 'Comprobando el historial de tu juego…';

  @override
  String get launchSyncDescription =>
      'Gachy está leyendo la caché local del juego y buscando deseos nuevos. Tus datos guardados siguen disponibles.';

  @override
  String get globalImportAlreadyRunning =>
      'Ya hay una importación en curso. Gachy solo permite una importación de datos a la vez.';

  @override
  String get upToDate => 'Todo actualizado';

  @override
  String get openGenshin => 'Abrir Genshin';

  @override
  String get syncWishes => 'Sincronizar deseos';

  @override
  String get otherUidSynced => 'Se sincronizó otro UID';

  @override
  String get openHistoryShort => 'Abrir historial';

  @override
  String get offline => 'Sin conexión';

  @override
  String get tryLater => 'Intentar después';

  @override
  String get needsAttention => 'Requiere atención';

  @override
  String get backupPendingShort => 'Respaldo pendiente';

  @override
  String get backupPendingMessage =>
      'Tus deseos se guardaron correctamente. El respaldo de recuperación verificado está pendiente y Gachy volverá a intentarlo automáticamente.';

  @override
  String get syncCacheMissing =>
      'No se encontró el caché del historial. Ábrelo una vez dentro de Genshin.';

  @override
  String get syncCredentialExpired =>
      'La sesión de Genshin expiró. Abre el historial una vez y reintenta.';

  @override
  String get syncCredentialInvalid =>
      'La sesión guardada de Genshin no es válida. Abre el historial una vez y reintenta.';

  @override
  String get syncNetworkUnavailable =>
      'No hay conexión con HoYoverse. Tu historial guardado sigue disponible.';

  @override
  String get syncRateLimited =>
      'HoYoverse limitó temporalmente las solicitudes. Espera un momento y reintenta.';

  @override
  String get syncUnexpected =>
      'La sincronización automática requiere atención. Haz clic para reintentar.';

  @override
  String syncNewWishes(int count) {
    return '+$count deseos';
  }

  @override
  String syncPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas',
      one: '1 página',
    );
    return '$_temp0';
  }

  @override
  String get characterBannerShort => 'Personaje';

  @override
  String get weaponBannerShort => 'Arma';

  @override
  String get standardBannerShort => 'Permanente';

  @override
  String get chronicledBannerShort => 'Crónica';

  @override
  String get epitomizedPathConfiguration => 'Configuración del Camino Divino';

  @override
  String get epitomizedPathExplanation =>
      'Los Puntos de Destino del banner de armas no pueden deducirse solo del historial: se reinician en cada banner y requieren elegir un objetivo dentro del juego.';

  @override
  String get currentFatePoints =>
      'Puntos de Destino actuales (umbral de un punto desde 5.0)';

  @override
  String get fateConfigurationUnavailable =>
      'No se pudo cargar el banner de armas de esta cuenta. Comprueba la cuenta activa y vuelve a intentarlo.';

  @override
  String get unknownNotConfigured => 'Desconocido / Sin configurar';

  @override
  String get doNotAssumeFatePoints => 'No asumir 0 ni 1 punto';

  @override
  String get zeroFatePoints => '0 / 1 Puntos de Destino';

  @override
  String get zeroFatePointsExplanation =>
      'Arma objetivo seleccionada; aún no salió un arma de 5★ distinta';

  @override
  String get guaranteedFatePoint => '1 / 1 Puntos de Destino (Garantizado)';

  @override
  String get guaranteedFatePointExplanation =>
      'La próxima arma de 5★ será el objetivo seleccionado';

  @override
  String get saveConfiguration => 'Guardar configuración';

  @override
  String couldNotSaveFatePoints(String error) {
    return 'No se pudieron guardar los Puntos de Destino: $error';
  }

  @override
  String radianceConfirmedFor(String name) {
    return 'Resplandor Capturante confirmado para $name';
  }

  @override
  String normalFiftyFiftyConfirmedFor(String name) {
    return '50/50 normal confirmado para $name';
  }

  @override
  String pullCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deseos',
      one: '1 deseo',
    );
    return '$_temp0';
  }

  @override
  String medianPityValue(int count) {
    return 'Pity mediano: $count';
  }

  @override
  String get noFiveStarPulls => 'Sin deseos de 5★';

  @override
  String winsAndLosses(int wins, int losses) {
    return '$wins ganados / $losses perdidos';
  }

  @override
  String get totalWishesTracked => 'Total de deseos registrados';

  @override
  String get acrossAllBannerCategories => 'En todas las categorías de banners';

  @override
  String get averageFiveStarPity => 'Pity promedio de 5★';

  @override
  String get fiftyFiftyWinRate => 'Victorias de 50/50';

  @override
  String get welcomeToGachy => 'Te damos la bienvenida a Gachy';

  @override
  String get noAccountOnboarding =>
      'Todavía no hay una cuenta configurada. Añade un perfil de un juego de HoYoverse compatible o importa tus datos para comenzar a registrar tiradas y pity.';

  @override
  String get importFromLocalGame => 'Importar desde un cliente de juego local';

  @override
  String get importExistingUigf => 'Importar un archivo UIGF';

  @override
  String get onboardingEyebrow => 'TU HISTORIAL DE DESEOS, POR FIN CLARO';

  @override
  String get onboardingTitle => 'Convierte tu historial en decisiones claras.';

  @override
  String get onboardingBody =>
      'Encuentra tu historial de Genshin Impact, Honkai: Star Rail o Zenless Zone Zero, entiende el pity y las garantías, y conserva los registros antiguos localmente.';

  @override
  String get onboardingPrivacy =>
      'Guardado localmente en este dispositivo — Gachy nunca lo sube';

  @override
  String get onboardingPrimaryAction => 'Encontrar el historial de mi juego';

  @override
  String get onboardingLocalHint =>
      'Elige tu juego y abre una vez su historial de tiradas si Gachy no logra encontrarlo.';

  @override
  String get onboardingOtherWays => 'Otras formas de comenzar';

  @override
  String get onboardingSyncTitle => 'Sincroniza solo lo nuevo';

  @override
  String get onboardingSyncBody =>
      'Después de la primera importación, Gachy revisa las páginas recientes en vez de reconstruirlo todo.';

  @override
  String get onboardingPityTitle => 'Haz comprensible el pity';

  @override
  String get onboardingPityBody =>
      'Consulta pity, garantías, resultados de 50/50 e historial de banners en una sola vista coherente.';

  @override
  String get onboardingArchiveTitle => 'Conserva el historial que ganaste';

  @override
  String get onboardingArchiveBody =>
      'Los deseos antiguos permanecen en tu archivo local aunque el juego deje de mostrarlos.';

  @override
  String get onboardingFlowSource => 'Historial';

  @override
  String get onboardingFlowTimeline => 'Línea temporal';

  @override
  String get onboardingFlowPity => 'Pity';

  @override
  String get onboardingFlowArchive => 'Respaldo local';

  @override
  String get onboardingIllustrationDescription =>
      'Registros de deseos que pasan del historial local del juego a una línea temporal organizada, un indicador de pity y un archivo local protegido.';

  @override
  String get characterEventWish => 'Gachapón promocional de personaje';

  @override
  String get sharedCharacterPity =>
      'Pity compartido entre banners simultáneos de personaje';

  @override
  String get partialHistory => 'Historial parcial';

  @override
  String partialHistoryPity(int count) {
    return 'El historial importado no contiene un 5★; el pity real es al menos $count.';
  }

  @override
  String get radianceUnknown => 'Resplandor: Desconocido';

  @override
  String get radianceUnknownExplanation =>
      'El Resplandor Capturante no puede determinarse sin un historial completo de 50/50.';

  @override
  String priorLossStreakExplanation(int count) {
    return 'Derrotas consecutivas de 50/50 antes del próximo deseo no garantizado: $count';
  }

  @override
  String lossStreak(int count) {
    return 'Racha de derrotas: $count';
  }

  @override
  String radianceState(String state) {
    return 'Resplandor: $state';
  }

  @override
  String radianceStateExplanation(String state) {
    return 'Estado del Resplandor Capturante: $state';
  }

  @override
  String pullsToHardPity(int count) {
    return '$count deseos para el hard pity';
  }

  @override
  String pullsToSoftPity(int count, int threshold) {
    return '$count deseos para el soft pity ($threshold)';
  }

  @override
  String get inSoftPityZone => 'Actualmente en la zona de soft pity';

  @override
  String get fourStarPityProgress => 'Progreso de pity de 4★';

  @override
  String fourStarPityPulls(int count) {
    return '$count / 10 deseos';
  }

  @override
  String get wishReserves => 'Reservas de deseos';

  @override
  String get editResources => 'Editar recursos';

  @override
  String get wishesReady => 'deseos disponibles';

  @override
  String get primogems => 'Protogemas';

  @override
  String get intertwinedFates => 'Destinos entrelazados';

  @override
  String get fates => 'Destinos';

  @override
  String get masterlessStarglitter => 'Brillo estelar sin dueño';

  @override
  String get genesisCrystals => 'Cristales génesis';

  @override
  String approxWishes(String count) {
    return '≈ $count deseos';
  }

  @override
  String approxExtraFates(int count) {
    return '≈ $count destinos adicionales';
  }

  @override
  String approxExtraWishes(int count) {
    return '≈ $count deseos adicionales';
  }

  @override
  String get setPlannerTarget => 'Configurar un objetivo del planificador';

  @override
  String get noTargetConfigured => 'Sin objetivo configurado';

  @override
  String get compareReserves =>
      'Compara estas reservas con tu próximo objetivo';

  @override
  String get setTarget => 'Configurar objetivo';

  @override
  String get recentFiveStarTimeline => 'Cronología de deseos recientes de 5★';

  @override
  String latestFiveStarPulls(int count) {
    return 'Últimos $count deseos de 5★';
  }

  @override
  String get noFiveStarWishesForAccount =>
      'Esta cuenta todavía no tiene deseos de 5★ registrados';

  @override
  String pityValue(int count) {
    return 'Pity $count';
  }

  @override
  String fatePointsValue(int current, int maximum) {
    return 'Puntos de Destino $current/$maximum';
  }

  @override
  String get fatePointUnknown => 'Punto de Destino: Desconocido';

  @override
  String get epitomizedPathConfiguredTooltip =>
      'Objetivo del Camino Divino configurado manualmente';

  @override
  String get epitomizedPathUnknownTooltip =>
      'El Camino Divino no está configurado. El historial por sí solo no permite conocer los Puntos de Destino.';

  @override
  String get permanent => 'Permanente';

  @override
  String pullsLeft(int count) {
    return '$count deseos restantes';
  }

  @override
  String fourStarPityValue(int count) {
    return 'Pity de 4★: $count / 10';
  }

  @override
  String softPityValue(int count) {
    return 'Soft pity: $count';
  }

  @override
  String epitomizedPathValue(int current, int maximum) {
    return 'Camino Divino: $current/$maximum';
  }

  @override
  String get epitomizedPathNotConfigured => 'Camino Divino: Sin configurar';

  @override
  String get setCurrentFatePoint => 'Configurar Punto de Destino actual';

  @override
  String get noPlannerTargetSet => 'Sin objetivo del planificador';

  @override
  String get tapToSetGoal =>
      'Pulsa para configurar tu próximo objetivo de personaje o arma';

  @override
  String get nextTargetGoal => 'Próximo objetivo';

  @override
  String targetDate(String date) {
    return 'Objetivo: $date';
  }

  @override
  String reservesOutOf(int available, int required) {
    return 'Reservas: $available / $required deseos';
  }

  @override
  String get worstCaseCovered => '100% (peor caso cubierto)';

  @override
  String towardsWorstCase(int percent) {
    return '$percent% del peor caso';
  }

  @override
  String get priorityHardLock => 'Prioridad absoluta';

  @override
  String get priorityFlexible => 'Flexible';

  @override
  String get feasibilitySafe => 'Seguro';

  @override
  String get feasibilityRisk => 'En riesgo';

  @override
  String get feasibilityInsufficient => 'Insuficiente';

  @override
  String get feasibilityInvalidChronology => 'Cronología inválida';

  @override
  String get beginnerBannerShort => 'Principiante';

  @override
  String get guaranteed => 'Garantizado';

  @override
  String get guaranteeUnknown => 'Garantía: Desconocida';

  @override
  String get guaranteedTooltip =>
      'El próximo personaje de 5★ será el personaje promocional.';

  @override
  String get fiftyFiftyTooltip =>
      'El próximo personaje de 5★ tiene la probabilidad normal de 50/50.';

  @override
  String get guaranteeUnknownTooltip =>
      'El historial importado no contiene suficientes deseos anteriores para determinar este estado.';

  @override
  String get capturingRadiance => 'Resplandor Capturante';

  @override
  String get capturingRadianceTooltip =>
      'Animación rosada confirmada por el usuario';

  @override
  String get possibleRadiance => '¿Resplandor?';

  @override
  String get possibleRadianceTooltip =>
      'Este deseo coincide con un patrón de Resplandor Capturante. Ábrelo para confirmarlo.';

  @override
  String get wonFiftyFifty => '50/50 ganado';

  @override
  String get lostFiftyFifty => '50/50 perdido';

  @override
  String get wonSeventyFiveTwentyFive => '75/25 ganado';

  @override
  String get lostSeventyFiveTwentyFive => '75/25 perdido';

  @override
  String get standard => 'Permanente';

  @override
  String get unknown => 'Desconocido';

  @override
  String get featuredItem => 'Promocional';

  @override
  String get confirmFiftyFiftyOutcome => '¿Ganó el 50/50?';

  @override
  String get confirmSeventyFiveTwentyFiveOutcome => '¿Ganó el 75/25?';

  @override
  String get featuredUnknownAcquisitionTooltip =>
      'Objeto promocional. El historial importado no contiene suficientes deseos anteriores para determinar si estaba garantizado o si fue un 50/50 ganado.';

  @override
  String get featuredUnknownWeaponAcquisitionTooltip =>
      'Arma promocional. Abre sus detalles para confirmar si estaba garantizada o si ganó el 75/25.';

  @override
  String get wonFiftyFiftyTooltip =>
      '50/50 ganado: resultado de máxima suerte; se conservaron pity y garantía.';

  @override
  String get guaranteedPullTooltip =>
      'Deseo garantizado gracias al resultado no promocional anterior.';

  @override
  String get lostFiftyFiftyTooltip =>
      '50/50 perdido: el próximo personaje de 5★ está garantizado.';

  @override
  String get wonSeventyFiveTwentyFiveTooltip =>
      '75/25 ganado: obtuviste un arma promocional sin consumir una garantía.';

  @override
  String get lostSeventyFiveTwentyFiveTooltip =>
      '75/25 perdido: la próxima arma de 5★ está garantizada como promocional.';

  @override
  String get standardWishTooltip =>
      'Banner permanente; la mecánica de 50/50 no aplica.';

  @override
  String get inspectFiveStarDetails => 'Inspeccionar detalles de 5★';

  @override
  String get copyItemName => 'Copiar nombre del objeto';

  @override
  String copiedItemToClipboard(String name) {
    return 'Se copió «$name» al portapapeles';
  }

  @override
  String get deleteRecord => 'Eliminar registro';

  @override
  String wishDeleted(String name) {
    return 'Se eliminó el deseo «$name»';
  }

  @override
  String get undo => 'Deshacer';

  @override
  String get importEllipsis => 'Importar…';

  @override
  String get syncFromGenshin => 'Sincronizar desde Genshin';

  @override
  String get characterEvent => 'Promocional de personaje';

  @override
  String get weaponEvent => 'Promocional de arma';

  @override
  String get standardWish => 'Gachapón permanente';

  @override
  String get beginnerWish => 'Gachapón de principiantes';

  @override
  String get hsrCharacterEvent => 'Salto de evento de personaje';

  @override
  String get hsrLightConeEvent => 'Salto de evento de cono de luz';

  @override
  String get hsrCollaborationCharacter => 'Salto de colaboración de personaje';

  @override
  String get hsrCollaborationLightCone =>
      'Salto de colaboración de cono de luz';

  @override
  String get hsrStandard => 'Salto estelar';

  @override
  String get hsrDeparture => 'Salto de partida';

  @override
  String get zzzExclusive => 'Canal exclusivo';

  @override
  String get zzzWEngine => 'Canal de amplificadores';

  @override
  String get zzzStable => 'Canal estable';

  @override
  String get zzzBangboo => 'Canal Bangbú';

  @override
  String get unknownPool => 'Banner desconocido';

  @override
  String get searchWishHistoryHint => 'Buscar objetos, armas o banners…';

  @override
  String get fiveStarOnly => 'Solo 5★';

  @override
  String get fourStarOnly => 'Solo 4★';

  @override
  String get threeStarOnly => 'Solo 3★';

  @override
  String noWishSearchMatches(String query) {
    return 'Ningún registro coincide con «$query». Ajusta los filtros o la búsqueda.';
  }

  @override
  String get noWishesInBanner =>
      'Este banner aún no tiene deseos registrados. Importa desde Genshin o añade uno manualmente.';

  @override
  String get importData => 'Importar datos';

  @override
  String get fiveStarPity => 'Pity de 5★';

  @override
  String get fourStarPity => 'Pity de 4★';

  @override
  String get character => 'Personaje';

  @override
  String get weapon => 'Arma';

  @override
  String afterPreviousFiveStar(String name) {
    return 'después de $name';
  }

  @override
  String get fiveStarWishInspection => 'Inspección de deseo de 5★';

  @override
  String get chainAndGuaranteeHistory =>
      'Análisis de cadena e historial de garantía';

  @override
  String get fiveStarRarity => 'Rareza 5★';

  @override
  String get obtainedAtPity => 'Obtenido en pity';

  @override
  String get pullResult => 'Resultado del deseo';

  @override
  String get previousFiveStarInChain => '5★ anterior en la cadena';

  @override
  String get noneRecordedInHistory => 'Ninguno registrado en el historial';

  @override
  String get nextPullGuaranteeState => 'Garantía del próximo deseo';

  @override
  String get fiftyFiftyReset => '50/50 (reiniciado)';

  @override
  String get seventyFiveTwentyFiveReset => '75/25 (reiniciado)';

  @override
  String get nextFiveStarGuaranteed =>
      'Garantizado (el próximo 5★ es promocional)';

  @override
  String get pullTimestamp => 'Fecha y hora del deseo';

  @override
  String get importSource => 'Origen de importación';

  @override
  String acquisitionQuestion(String name) {
    return '¿Ya tenías garantía antes de obtener $name?';
  }

  @override
  String acquisitionConfirmationSemantics(String name) {
    return 'Confirmación de garantía anterior para $name';
  }

  @override
  String get acquisitionEvidenceExplanation =>
      'Este es el primer 5★ promocional visible de la cadena. Confirma la garantía anterior para que Gachy lo clasifique correctamente.';

  @override
  String acquisitionWon(String ratio) {
    return 'No, ganó el $ratio';
  }

  @override
  String acquisitionWonChecked(String ratio) {
    return 'Ganó el $ratio ✓';
  }

  @override
  String get acquisitionGuaranteed => 'Sí, estaba garantizado';

  @override
  String get acquisitionGuaranteedChecked => 'Garantizado ✓';

  @override
  String crossGameOutcomeQuestion(String name) {
    return '¿Qué ocurrió cuando obtuviste a $name?';
  }

  @override
  String get crossGameOutcomeExplanation =>
      'Gachy todavía no tiene un catálogo histórico verificado de objetos promocionales para este juego. Tu respuesta permite calcular la siguiente garantía sin inventar datos.';

  @override
  String acquisitionLost(String ratio) {
    return 'Perdió el $ratio (objeto permanente)';
  }

  @override
  String acquisitionLostChecked(String ratio) {
    return 'Perdió el $ratio ✓';
  }

  @override
  String acquisitionLossSavedFor(String name) {
    return 'Derrota registrada para $name';
  }

  @override
  String acquisitionWinSavedFor(String name) {
    return 'Victoria confirmada para $name';
  }

  @override
  String acquisitionGuaranteeSavedFor(String name) {
    return 'Deseo garantizado confirmado para $name';
  }

  @override
  String radianceQuestion(String name) {
    return '¿Se activó el Resplandor Capturante para $name?';
  }

  @override
  String pinkAnimationConfirmed(String name) {
    return 'Animación rosada confirmada para $name.';
  }

  @override
  String normalGoldConfirmed(String name) {
    return 'Animación dorada normal confirmada para $name.';
  }

  @override
  String radianceConfirmationSemantics(String name) {
    return 'Confirmación de Resplandor Capturante para $name';
  }

  @override
  String get radianceEvidenceExplanation =>
      'Este deseo ocurrió después de dos ciclos registrados de derrota en el 50/50. La API no guarda la animación, así que necesitamos tu confirmación.';

  @override
  String get pinkAnimationChecked => 'Animación rosada ✓';

  @override
  String get yesPinkAnimation => 'Sí, animación rosada';

  @override
  String get normalGoldChecked => 'Dorado normal ✓';

  @override
  String get noNormalGold => 'No, dorado normal';

  @override
  String get sourceAutomatic => 'Sincronización automática';

  @override
  String get sourceManual => 'Entrada manual';

  @override
  String get sourceImport => 'Importación de archivo';

  @override
  String get sourcePaimonBackup => 'Importación de Paimon.moe';

  @override
  String get sourceBackupRestore => 'Restauración de respaldo';

  @override
  String get manualWishEntry => 'Entrada manual de deseo';

  @override
  String get manualWishEntrySubtitle =>
      'Añade un deseo faltante y recalcula automáticamente su cadena de pity';

  @override
  String get invalidThreeStarCharacter =>
      'Estado imposible: no existen personajes de 3★ en Genshin Impact.';

  @override
  String get invalidWeaponOnCharacterBanner =>
      'Estado imposible: no pueden obtenerse armas de 5★ en banners promocionales de personaje.';

  @override
  String get invalidCharacterOnWeaponBanner =>
      'Estado imposible: no pueden obtenerse personajes de 5★ en banners promocionales de arma.';

  @override
  String get itemNameHint => 'p. ej., Columbina, Mona o Espada de Favonius';

  @override
  String get changeDate => 'Cambiar fecha';

  @override
  String get bannerType => 'Tipo de banner';

  @override
  String rarityValue(int rarity) {
    return 'Rareza $rarity★';
  }

  @override
  String get itemType => 'Tipo de objeto';

  @override
  String get confirmManualWish =>
      'Confirmo que este deseo es correcto. Al añadirlo se recalculará automáticamente la cadena de pity de este banner.';

  @override
  String get addWish => 'Añadir deseo';

  @override
  String get addPlannerTarget => 'Añadir objetivo al planificador';

  @override
  String get addPlannerTargetSubtitle =>
      'Especifica el personaje o arma, las copias y la estrategia de prioridad';

  @override
  String get targetName => 'Nombre del objetivo';

  @override
  String get targetNameHint => 'p. ej., Columbina, Mavuika o Capitano';

  @override
  String get currentOwnership => 'Copias actuales';

  @override
  String get targetGoal => 'Meta del objetivo';

  @override
  String get copiesNeeded => 'Copias necesarias';

  @override
  String get unownedCopies => 'Sin obtener (0 copias)';

  @override
  String copyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copias',
      one: '1 copia',
    );
    return '$_temp0';
  }

  @override
  String copyCountNeeded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count copias',
      one: 'Falta 1 copia',
    );
    return '$_temp0';
  }

  @override
  String get priorityStrategy => 'Estrategia de prioridad';

  @override
  String get priorityHardLockDescription =>
      'Debe asegurarse antes que los objetivos de menor prioridad';

  @override
  String get priorityFlexibleDescription =>
      'Puede omitirse si las reservas dejan de ser suficientes';

  @override
  String get saveTarget => 'Guardar objetivo';

  @override
  String get incomeSources => 'Fuentes de ingresos';

  @override
  String get addTarget => 'Añadir objetivo';

  @override
  String get chronologyCausalityConflict =>
      'Conflicto de causalidad cronológica';

  @override
  String get immediateReserves => 'Reservas inmediatas';

  @override
  String primosAndFates(int primos, int fates) {
    return '$primos protogemas + $fates destinos';
  }

  @override
  String get projectedFutureIncome => 'Ingresos futuros proyectados';

  @override
  String get fromEnabledIncomeSources => 'De encargos y eventos habilitados';

  @override
  String get totalAvailableWishes => 'Deseos disponibles totales';

  @override
  String get immediatePlusProjected => 'Inmediatos + proyectados';

  @override
  String get worstCaseBudgetNeeded => 'Presupuesto necesario en el peor caso';

  @override
  String get sequentialTargetsQueue => 'Cola secuencial de objetivos';

  @override
  String get updateResourceReserves => 'Actualizar reservas de recursos';

  @override
  String get updateResourceReservesSubtitle =>
      'Ajusta manualmente tus monedas actuales dentro del juego';

  @override
  String get primogemsConversionLabel => 'Protogemas (160 = 1 deseo)';

  @override
  String get acquaintFatesStandard => 'Encuentros del Destino (permanente)';

  @override
  String get saveReserves => 'Guardar reservas';

  @override
  String get configurableIncomeSources => 'Fuentes de ingresos configurables';

  @override
  String get configurableIncomeSourcesSubtitle =>
      'Añade o edita ingresos futuros, importes y fechas';

  @override
  String get incomeOptInExplanation =>
      'Las fuentes nuevas comienzan desactivadas. Configura importe y fechas y activa los ingresos que esperas recibir.';

  @override
  String primogemsWithFrequency(int amount, String frequency) {
    return '$amount protogemas ($frequency)';
  }

  @override
  String get done => 'Listo';

  @override
  String get priorityOptional => 'Opcional';

  @override
  String get priorityOptionalDescription =>
      'Tirar solo si los objetivos posteriores de prioridad absoluta siguen seguros';

  @override
  String get priorityOneShot => 'Un intento';

  @override
  String get priorityOneShotDescription =>
      'Realizar un único intento limitado de 50/50 (un ciclo de pity)';

  @override
  String pullScenariosFor(String name, String transition) {
    return 'Escenarios de deseos para $name ($transition)';
  }

  @override
  String cumulativeBudget(int count) {
    return 'Presupuesto acumulado: $count deseos';
  }

  @override
  String get expectedAverage => 'Esperado (promedio)';

  @override
  String get modeledAverage => 'Promedio modelado (~50%)';

  @override
  String safeProbability(String probability) {
    return 'Seguro ($probability)';
  }

  @override
  String get highConfidenceMargin => 'Margen de alta confianza';

  @override
  String badLuckProbability(String probability) {
    return 'Mala suerte ($probability)';
  }

  @override
  String get adverseFiftyFifty => '50/50 adverso y soft pity';

  @override
  String get worstCase => 'Peor caso';

  @override
  String get mechanicalGuaranteeCeiling => 'Límite mecánico de garantía';

  @override
  String get resourceBannerRoadmap => 'Ruta de recursos y banners';

  @override
  String totalProjectedReserves(int count) {
    return 'Reservas totales proyectadas: $count deseos';
  }

  @override
  String get today => 'Hoy';

  @override
  String wishesReadyCount(int count) {
    return '$count deseos disponibles';
  }

  @override
  String averagePullsShort(int count) {
    return '$count deseos promedio';
  }

  @override
  String worstAndVerdict(int count, String verdict) {
    return '$count en el peor caso • $verdict';
  }

  @override
  String incomeWishesShort(int count) {
    return '+$count deseos de ingresos';
  }

  @override
  String get noFutureIncome => 'Sin ingresos futuros';

  @override
  String get projectedBalance => 'Balance proyectado';

  @override
  String surplusWorstCase(int count) {
    return '+$count de excedente (peor caso)';
  }

  @override
  String deficitWorstCase(int count) {
    return '$count de déficit (peor caso)';
  }

  @override
  String worstPulls(int count) {
    return 'Peor caso: $count deseos';
  }

  @override
  String expectedPulls(int count) {
    return 'Esperado: $count deseos';
  }

  @override
  String get moveUp => 'Subir';

  @override
  String get moveDown => 'Bajar';

  @override
  String get removeTarget => 'Eliminar objetivo';

  @override
  String get acrossAllBannerHistory => 'En todo el historial de banners';

  @override
  String get medianPity => 'Pity mediano';

  @override
  String get halfFiveStarsByPoint =>
      'La mitad de tus 5★ llegaron antes de este punto';

  @override
  String get overallFourStarRate => 'Tasa general de 4★';

  @override
  String get observedRateAllWishes =>
      'Tasa observada en todos los deseos registrados';

  @override
  String get earliestFiveStarPull => '5★ más temprano';

  @override
  String get luckiestRecordedArrival =>
      'Tu obtención registrada con más suerte';

  @override
  String get latestFiveStarPull => '5★ más tardío';

  @override
  String get longestRecordedWait => 'Tu espera registrada más larga';

  @override
  String pityCount(int count) {
    return '$count de pity';
  }

  @override
  String fiveAndFourStarSummary(int fiveStars, int fourStars) {
    return '$fiveStars de 5★ / $fourStars de 4★';
  }

  @override
  String get wishesInLocalHistory => 'deseos en tu historial local';

  @override
  String get fiveStarPulls => 'Deseos de 5★';

  @override
  String get fourStarPulls => 'Deseos de 4★';

  @override
  String get fiveStarShare => 'Proporción de 5★';

  @override
  String get fiftyFiftyOutcomeRate => 'Resultados de 50/50';

  @override
  String wonAndLost(int wins, int losses) {
    return '$wins ganados / $losses perdidos';
  }

  @override
  String get fiftyFiftyWinRateLabel => 'Tasa de victorias de 50/50';

  @override
  String get noFiftyFiftyOutcomes => 'No hay resultados de 50/50 registrados';

  @override
  String wonFiftyFiftyPulls(int count) {
    return '50/50 ganados ($count deseos)';
  }

  @override
  String lostFiftyFiftyPulls(int count) {
    return '50/50 perdidos ($count deseos)';
  }

  @override
  String get bannerBreakdownPerformance => 'Desglose y rendimiento por banner';

  @override
  String wishesTrackedCount(int count) {
    return '$count deseos registrados';
  }

  @override
  String fiveStarsCount(int count) {
    return '$count objetos de 5★';
  }

  @override
  String fourStarsCount(int count) {
    return '$count objetos de 4★';
  }

  @override
  String averagePityShort(String value) {
    return '$value de pity promedio';
  }

  @override
  String hardPityValue(int count) {
    return 'Hard pity: $count';
  }

  @override
  String get fiveStarPityDistribution => 'Distribución de pity de 5★';

  @override
  String peakPityZone(String range, String percentage) {
    return 'Zona máxima: $range deseos ($percentage%)';
  }

  @override
  String get noFiveStarPullsRecorded => 'No hay deseos de 5★ registrados';

  @override
  String distributionTooltip(String range, int count, String percentage) {
    return '$range deseos: $count objetos de 5★ ($percentage%)';
  }

  @override
  String get teyvatChronicles => 'Crónicas y Curiosidades de Teyvat';

  @override
  String get teyvatChroniclesSubtitle =>
      'Anécdotas, récords de fortuna, hábitos y datos singulares extraídos de tu historial de deseos.';

  @override
  String get astralExpressChronicles =>
      'Crónicas y curiosidades del Expreso Astral';

  @override
  String get astralExpressChroniclesSubtitle =>
      'Anécdotas, récords de fortuna, hábitos y datos singulares extraídos de tu historial de saltos.';

  @override
  String get newEriduChronicles => 'Crónicas y curiosidades de Nueva Eridu';

  @override
  String get newEriduChroniclesSubtitle =>
      'Anécdotas, récords de fortuna, hábitos y datos singulares extraídos de tu historial de búsquedas de señal.';

  @override
  String get tooFewWishes => 'Pocos deseos registrados aún';

  @override
  String get unlockInsightsExplanation =>
      'Importa tu historial o continúa acumulando deseos en Teyvat para desbloquear tu perfil del destino, tu némesis personal y tus rachas.';

  @override
  String get extremesOfFate => 'Extremos del Destino: Gloria vs. Resistencia';

  @override
  String get pityRecords => 'Récords de pity';

  @override
  String get extremesNeedTwo =>
      'Se requieren al menos dos deseos de 5★ para comparar tus extremos de suerte y resistencia.';

  @override
  String get luckiestPull => 'El más afortunado';

  @override
  String get maximumFortune => 'Máxima fortuna';

  @override
  String get hardestPull => 'El más resistente';

  @override
  String get testOfPatience => 'Prueba de paciencia';

  @override
  String primogemCost(String count) {
    return '($count protogemas)';
  }

  @override
  String get destinyProfile => 'Perfil del destino';

  @override
  String get noviceExplorerTitle => '✦ Explorador Novato ✦';

  @override
  String get noviceExplorerSubtitle =>
      'Tus estrellas apenas comienzan a alinearse en el firmamento de Teyvat.';

  @override
  String get noviceExplorerNeutralSubtitle =>
      'Tu viaje apenas comienza y tu perfil de suerte todavía está tomando forma.';

  @override
  String get celestiaChosenTitle => '✦ Elegido de Celestia ✦';

  @override
  String get celestiaChosenSubtitle =>
      'Los Arcontes sonríen en tus deseos. Tu tasa de 50/50 y tu pity promedio desafían las probabilidades.';

  @override
  String get honoraryBennettTitle => '✦ Hijo Honorario de Bennett ✦';

  @override
  String get honoraryBennettSubtitle =>
      'Tu suerte es legendaria por los motivos equivocados, pero cada victoria se celebra como una hazaña.';

  @override
  String get fortunesFavoriteTitle => '✦ Favorito de la fortuna ✦';

  @override
  String get fortunesFavoriteSubtitle =>
      'Tu tasa de victorias y tu pity promedio desafían las probabilidades.';

  @override
  String get unshakenSpiritTitle => '✦ Espíritu inquebrantable ✦';

  @override
  String get unshakenSpiritSubtitle =>
      'La suerte te ha puesto a prueba, pero cada victoria merece celebrarse.';

  @override
  String get earlyPityMasterTitle => '✦ Maestro del Pity Temprano ✦';

  @override
  String get earlyPityMasterSubtitle =>
      'Al menos un tercio de tus 5★ llegaron antes del soft pity. El destino se inclina ante ti.';

  @override
  String get hardPityVipTitle => '✦ Cliente VIP del Hard Pity ✦';

  @override
  String get hardPityVipSubtitle =>
      'Has mirado fijamente al abismo de los 84+ deseos. La paciencia de Morax vive en tu cuenta.';

  @override
  String get hardPityNeutralSubtitle =>
      'Has soportado 84+ tiradas. Tu paciencia es admirable.';

  @override
  String get destinyTravelerTitle => '✦ Viajero del Destino ✦';

  @override
  String get destinyTravelerSubtitle =>
      'Tus números reflejan el equilibrio de Teyvat: paciencia, perseverancia y momentos de gloria.';

  @override
  String get fortuneVoyagerTitle => '✦ Viajero de la fortuna ✦';

  @override
  String get fortuneVoyagerSubtitle =>
      'Tus números reflejan un verdadero equilibrio entre paciencia, perseverancia y momentos de gloria.';

  @override
  String get longestFiftyFiftyStreak => 'Mayor racha de 50/50';

  @override
  String victoryCount(int count) {
    return '+$count victorias';
  }

  @override
  String get noStreak => 'Sin racha';

  @override
  String get earlyPullRate => 'Tasa de deseos tempranos (antes del soft pity)';

  @override
  String percentageAndPulls(num percentage, int count) {
    return '$percentage% ($count deseos)';
  }

  @override
  String get activeStreak => 'Racha activa';

  @override
  String consecutiveWins(int count) {
    return '+$count ganados seguidos';
  }

  @override
  String consecutiveLosses(int count) {
    return '$count perdidos seguidos';
  }

  @override
  String get inProgress => 'En curso';

  @override
  String get yourFiftyFiftyNemesis => 'Tu Némesis 50/50';

  @override
  String get fiveStarSpook => 'Sorpresa de 5★';

  @override
  String nemesisLosses(int count, num percentage) {
    return 'Arruinó $count de tus deseos de 50/50 ($percentage% de todas tus derrotas).';
  }

  @override
  String get noNemesis => '¡Sin némesis!';

  @override
  String get noNemesisExplanation =>
      'No tienes derrotas de 50/50 registradas. Los Arcontes están de tu lado.';

  @override
  String get unofficialC20 => 'Tu C20 no oficial';

  @override
  String get fourStarTop => '4★ principal';

  @override
  String repeatedCharacterOverflow(int count, int overflow) {
    return 'Obtenido $count veces (+$overflow copias por encima de C6 convertidas en Brillo Estelar).';
  }

  @override
  String repeatedCharacterCount(int count) {
    return 'Obtenido $count veces en tu historial de deseos.';
  }

  @override
  String get notCrownedYet => 'Aún sin coronar';

  @override
  String get notEnoughFourStarCharacters =>
      'No hay suficientes registros de 4★ para determinar a tu acompañante más fiel.';

  @override
  String get recyclingKing => 'Rey del Reciclaje';

  @override
  String get threeStarLeader => 'Líder de 3★';

  @override
  String threeStarRefinements(int count, int refinements) {
    return 'Has obtenido $count copias: suficientes para refinar un arma a R5 $refinements veces y equipar a un ejército.';
  }

  @override
  String get pristineInventory => 'Inventario impecable';

  @override
  String get noThreeStarWeapons => 'Todavía no hay armas de 3★ registradas.';

  @override
  String get faithfulAlly => 'Tu Fiel Aliada';

  @override
  String get fourStarWeapon => 'Arma de 4★';

  @override
  String fourStarWeaponRefinements(int count, int refinements) {
    return 'Obtenida $count veces: suficiente para garantizar refinamiento R5 $refinements veces.';
  }

  @override
  String fourStarWeaponProgress(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veces',
      one: 'una vez',
    );
    return 'Obtenida $_temp0. Camino a tu primer R5.';
  }

  @override
  String get notForgedYet => 'Aún sin forjar';

  @override
  String get notEnoughFourStarWeapons =>
      'No hay suficientes registros de armas de 4★.';

  @override
  String get sacredHour => 'Tu Hora Sagrada';

  @override
  String get mysticHabits => 'Hábitos místicos';

  @override
  String get hourSlotNoData => 'Sin datos';

  @override
  String get hourSlotOvernight => 'Madrugada (00:00–06:00)';

  @override
  String get hourSlotMorning => 'Mañana (06:00–12:00)';

  @override
  String get hourSlotAfternoon => 'Tarde (12:00–18:00)';

  @override
  String get hourSlotEvening => 'Noche (18:00–24:00)';

  @override
  String get weekdayUnknown => 'Sin datos';

  @override
  String get weekdayMonday => 'lunes';

  @override
  String get weekdayTuesday => 'martes';

  @override
  String get weekdayWednesday => 'miércoles';

  @override
  String get weekdayThursday => 'jueves';

  @override
  String get weekdayFriday => 'viernes';

  @override
  String get weekdaySaturday => 'sábado';

  @override
  String get weekdaySunday => 'domingo';

  @override
  String mysticHabitSummary(num percentage, String weekday) {
    return 'El $percentage% de tus 5★ llegaron en este horario. Tu día más generoso es el $weekday.';
  }

  @override
  String get floodDay => 'El Día del Diluvio';

  @override
  String get recordSession => 'Sesión récord';

  @override
  String floodDaySummary(int count) {
    return 'Tu sesión más intensa: $count deseos en un solo día.';
  }

  @override
  String get noMassiveSession => 'Sin sesión masiva';

  @override
  String get noGroupedWishes =>
      'Aún no hay suficientes deseos agrupados en un solo día.';

  @override
  String get teyvatWallet => 'Billetera de Teyvat';

  @override
  String get astralExpressWallet => 'Billetera del Expreso Astral';

  @override
  String get newEriduWallet => 'Billetera de Nueva Eridu';

  @override
  String get realEconomy => 'Economía real';

  @override
  String get primogemName => 'protogemas';

  @override
  String get stellarJadeName => 'Jade estelar';

  @override
  String get polychromeName => 'Policromos';

  @override
  String get welkinMoonName => 'Bendiciones Lunares';

  @override
  String get expressSupplyPassName => 'Pases de suministros del Expreso';

  @override
  String get interKnotMembershipName => 'Membresías del Inter-Knot';

  @override
  String gameCurrencyTotal(String count, String currency) {
    return '$count de $currency';
  }

  @override
  String economyWithMonthlyPass(
    int passes,
    String passName,
    String cost,
    String currency,
    num pulls,
  ) {
    return 'Equivale a $passes $passName. Tu coste real por 5★ promocional es de unos $cost de $currency ($pulls tiradas).';
  }

  @override
  String economyWithoutMonthlyPass(int passes, String passName) {
    return 'Equivale a $passes $passName invertidos en tiradas.';
  }

  @override
  String primogemsTotal(String count) {
    return '$count protogemas';
  }

  @override
  String economyWithPromotional(int welkins, String cost, num pulls) {
    return 'Equivale a $welkins Bendiciones Lunares. Tu coste real por 5★ promocional es de unas $cost protogemas ($pulls deseos).';
  }

  @override
  String economyWithoutPromotional(int welkins) {
    return 'Equivale a $welkins Bendiciones Lunares invertidas en deseos.';
  }

  @override
  String get chooseImportSource =>
      'Elige de dónde debe obtener sus datos Gachy';

  @override
  String get syncFromGenshinDescription =>
      'Lee el historial de deseos desde la caché del cliente activo. No se sube ningún dato.';

  @override
  String get recommended => 'Recomendado';

  @override
  String get importUigfFile => 'Importar archivo UIGF';

  @override
  String get importUigfDescription =>
      'Combina deseos desde un archivo JSON UIGF 4.2 compatible después de revisar su contenido.';

  @override
  String get restoreFullArchive => 'Restaurar archivo completo';

  @override
  String get restoreFullArchiveDescription =>
      'Reemplaza todas las cuentas, deseos, datos del planificador y ajustes locales desde un archivo de Gachy.';

  @override
  String get switchGenshinAccount => 'Cambiar cuenta de Genshin';

  @override
  String get manageLocalProfiles =>
      'Administra perfiles locales y cambia los datos de la cuenta activa';

  @override
  String get deleteAccountQuestion => '¿Eliminar cuenta?';

  @override
  String get deleteAccountSubtitle =>
      'Elimina permanentemente este perfil y todos sus datos locales';

  @override
  String deleteAccountWarning(String label, String uid) {
    return 'Esto elimina permanentemente el historial de deseos, los objetivos del planificador, los recursos y el historial de importaciones de «$label» (UID $uid).';
  }

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get serverAmerica => 'América (UID 6xx)';

  @override
  String get serverEurope => 'Europa (UID 7xx)';

  @override
  String get serverAsia => 'Asia (UID 8xx)';

  @override
  String get serverTwHkMo => 'TW/HK/MO (UID 9xx)';

  @override
  String get serverChinaOfficial => 'China continental · Oficial (UID 1xx/2xx)';

  @override
  String get serverChinaChannel => 'China continental · Canal (UID 5xx)';

  @override
  String get addNewAccountProfile => 'Añadir perfil de cuenta';

  @override
  String get addAccountFromGenshin => 'Agregar una cuenta de Genshin';

  @override
  String get addAccountFromGenshinSubtitle =>
      'Gachy detecta la UID y el servidor desde la sesión más reciente del historial de deseos';

  @override
  String get prepareNewAccount => 'Prepara la cuenta que quieres agregar';

  @override
  String get prepareNewAccountSteps =>
      '1. Abre Genshin Impact con la otra cuenta.\n2. Entra a Deseos.\n3. Abre el Historial de deseos y espera a que cargue.\n4. Regresa aquí para que Gachy la detecte, agregue y sincronice.';

  @override
  String get detectAndAddAccount => 'Detectar y agregar cuenta';

  @override
  String get accountIdentityUnavailable =>
      'Gachy no pudo identificar una UID en la sesión más reciente del historial. Abre el historial de la otra cuenta, comprueba que tenga al menos un deseo y vuelve a intentarlo.';

  @override
  String get selectedAccountUnavailable =>
      'El historial más reciente pertenece a otra cuenta. Usa Agregar cuenta para importarla o vuelve a abrir el historial de la cuenta seleccionada.';

  @override
  String accountAddedAndSelected(String uid) {
    return 'La UID $uid está lista y seleccionada';
  }

  @override
  String get deleteProfile => 'Eliminar perfil';

  @override
  String accountUidAndServer(String uid, String server) {
    return 'UID: $uid • $server';
  }

  @override
  String get createManualSnapshot => 'Crear instantánea manual';

  @override
  String get createManualSnapshotSubtitle =>
      'Guarda una copia verificada de la base de datos local en este momento';

  @override
  String get snapshotDescription => 'Descripción o nota de la instantánea';

  @override
  String get snapshotDescriptionHint => 'p. ej., antes de una sesión de deseos';

  @override
  String get snapshotCreatedVerified => 'Instantánea local creada y verificada';

  @override
  String snapshotFailed(String error) {
    return 'Falló la instantánea: $error';
  }

  @override
  String get noAccountAvailableToExport =>
      'No hay ninguna cuenta disponible para exportar.';

  @override
  String uigfExported(String path, int count) {
    return 'UIGF 4.2 exportado a $path ($count deseos)';
  }

  @override
  String uigfExportFailed(String error) {
    return 'Falló la exportación UIGF: $error';
  }

  @override
  String fullArchiveExported(String path) {
    return 'Archivo completo exportado y verificado en $path';
  }

  @override
  String archiveExportFailed(String error) {
    return 'Falló la exportación del archivo: $error';
  }

  @override
  String get snapshotRestored =>
      'Base de datos restaurada desde la instantánea';

  @override
  String get snapshotRemoved => 'Archivo de instantánea eliminado';

  @override
  String snapshotRemoveFailed(String error) {
    return 'No se pudo eliminar la instantánea: $error';
  }

  @override
  String get standardFormatsAndUigf => 'Formatos estándar y transferencia UIGF';

  @override
  String get uigfStandard => 'Estándar UIGF v4.2';

  @override
  String get uigfTransferDescription =>
      'Migración interoperable mediante Uniformed Interchangeable GachaLog Format v4.2 • uigf.org';

  @override
  String get openUigfStandard => 'Abrir la especificación UIGF 4.2';

  @override
  String get couldNotOpenUigfStandard =>
      'No se pudo abrir la especificación UIGF.';

  @override
  String get exportUigf => 'Exportar UIGF 4.2';

  @override
  String get wishTrackerFullArchive =>
      'Archivo complementario completo de Gachy (.json)';

  @override
  String get fullArchiveContents =>
      'Incluye deseos, perfiles de cuenta, objetivos del planificador y ajustes locales';

  @override
  String get exportFullArchive => 'Exportar archivo completo';

  @override
  String get localSqliteSnapshots => 'Instantáneas locales de SQLite';

  @override
  String get localSnapshotsDescription =>
      'Última importación diaria verificada, respaldo del día o sesión anterior y los respaldos que tú crees manualmente';

  @override
  String get deleteSnapshot => 'Eliminar instantánea';

  @override
  String get automaticSafetyCopy => 'Copia de seguridad automática';

  @override
  String snapshotSummary(String note, int wishes, int accounts, String size) {
    return '$note • $wishes deseos en $accounts perfiles ($size)';
  }

  @override
  String get backupTypeAutomatic => 'Instantánea automática';

  @override
  String get backupTypeBeforeImport => 'Instantánea previa a importación';

  @override
  String get backupTypeAfterImport => 'Respaldo confirmado después de importar';

  @override
  String get backupTypeBeforeRestore =>
      'Copia de seguridad previa a restauración';

  @override
  String get backupTypeManual => 'Respaldo local manual';

  @override
  String get backupTypeCloud => 'Respaldo en la nube';

  @override
  String get sqliteDatabaseEngine => 'Motor de base de datos SQLite';

  @override
  String get sqliteTruthSource =>
      'Fuente de verdad local con comprobaciones de integridad y diario WAL';

  @override
  String get databaseHealthy => 'Correcta';

  @override
  String get databaseChecking => 'Comprobando';

  @override
  String get databaseUnavailable => 'No disponible';

  @override
  String get databaseMetric => 'Base de datos';

  @override
  String get accountsMetric => 'Cuentas';

  @override
  String get totalWishesMetric => 'Deseos totales';

  @override
  String get databaseHealthReadFailed =>
      'No se pudieron leer las métricas de la base de datos';

  @override
  String get uigfImportPreview => 'Vista previa de importación (UIGF 4.2)';

  @override
  String get reviewIncomingWishes =>
      'Revisa los deseos antes de combinarlos con la base de datos local';

  @override
  String accountInFile(String uid) {
    return 'Cuenta del archivo: UID $uid';
  }

  @override
  String accountsFoundChoose(int count) {
    return 'Se encontraron $count cuentas; elige cuáles combinar';
  }

  @override
  String get totalRecordsInFile => 'Registros totales detectados en el archivo';

  @override
  String get newWishesToImport =>
      'Deseos nuevos sin registrar que se importarán';

  @override
  String get duplicatesInDatabase =>
      'Duplicados exactos que ya existen en la base de datos';

  @override
  String get potentialConflicts => 'Posibles conflictos de contenido';

  @override
  String get nothingNewToImport => 'No hay nada nuevo que importar';

  @override
  String get selectAnAccount => 'Selecciona una cuenta';

  @override
  String mergeWishes(int count) {
    return 'Combinar $count deseos';
  }

  @override
  String get mergeSelectedAccounts => 'Combinar cuentas seleccionadas';

  @override
  String databaseDirectoryMessage(String path) {
    return 'Carpeta de la base de datos: $path';
  }

  @override
  String get storageFootprintDescription =>
      'Tamaño conjunto de la base de datos, el diario WAL y el archivo de memoria compartida';

  @override
  String get calculating => 'Calculando…';

  @override
  String get purgeTemporaryCache => 'Vaciar caché de imágenes';

  @override
  String get purgeTemporaryCacheDescription =>
      'Elimina las ilustraciones descargadas de personajes y armas. Se descargarán nuevamente cuando hagan falta.';

  @override
  String get purgeCache => 'Vaciar caché';

  @override
  String get imageCacheRemoved => 'Se eliminó la caché de imágenes descargadas';

  @override
  String get visualAssetIndex => 'Índice de recursos visuales';

  @override
  String get visualIndexWaiting =>
      'Esperando la primera actualización automática';

  @override
  String visualIndexUpdated(int count, String date) {
    return '$count objetos indexados • actualizado $date';
  }

  @override
  String get updating => 'Actualizando…';

  @override
  String get updateNow => 'Actualizar ahora';

  @override
  String copiesRetained(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copias',
      one: '1 copia',
    );
    return '$_temp0';
  }

  @override
  String get unlimitedSnapshots => 'Ilimitados';

  @override
  String get manualSnapshotTrigger => 'Punto de recuperación manual';

  @override
  String get manualSnapshotTriggerDescription =>
      'Crea de inmediato una instantánea verificada de toda la base de datos local';

  @override
  String get settingsSnapshotNote => 'Instantánea creada desde Ajustes';

  @override
  String get manualSnapshotCreated =>
      'Punto de recuperación manual creado y verificado';

  @override
  String get sqliteIntegrityCheck => 'Comprobación de integridad de SQLite';

  @override
  String get sqliteIntegrityDescription =>
      'Comprueba todas las tablas e índices para detectar corrupción de datos';

  @override
  String get databaseNotAvailable =>
      'La base de datos local no está disponible.';

  @override
  String integrityUnexpectedStatus(String status) {
    return 'La comprobación de integridad devolvió $status';
  }

  @override
  String databaseIntegrityVerified(String status) {
    return 'Integridad de la base verificada: $status';
  }

  @override
  String integrityCheckFailed(String error) {
    return 'Falló la comprobación de integridad: $error';
  }

  @override
  String get vacuumDatabaseTitle => 'Compactar base de datos SQLite';

  @override
  String get vacuumDatabaseDescription =>
      'Recupera páginas sin usar y reduce el almacenamiento local';

  @override
  String get databaseCompacted =>
      'Base de datos SQLite compactada correctamente';

  @override
  String databaseCompactionFailed(String error) {
    return 'Falló la compactación de la base: $error';
  }

  @override
  String get radianceCalculationsDescription =>
      'Muestra estimaciones de Resplandor Capturante basadas en evidencia y solicitudes de confirmación';

  @override
  String appVersionLabel(String subtitle, String version) {
    return '$subtitle • Versión $version';
  }

  @override
  String get genshinDesktopCompanion =>
      'Aplicación complementaria de historiales gacha de HoYoverse';

  @override
  String get desktopPackage => 'Escritorio de Windows / MSIX';

  @override
  String get licenseAndOpenSource => 'Licencia y código abierto';

  @override
  String get licenseDescription =>
      'Licencia MIT • sin SDK de analítica propietarios';

  @override
  String get licenseLegalese =>
      'Aplicación complementaria no oficial de Genshin Impact, Honkai: Star Rail y Zenless Zone Zero. No está afiliada ni respaldada por HoYoverse.';

  @override
  String get mitLicense => 'Licencia MIT';

  @override
  String get localFirstPrivacy => 'Privacidad local primero';

  @override
  String get privacyPromise =>
      'Gachy nunca guarda ni registra tu clave de autenticación de HoYoverse. Solo se utiliza durante la importación y se descarta inmediatamente después.';

  @override
  String get privacyArchitecture =>
      'Tu cuenta. Tus datos. Tu computadora. No existe un backend propio ni una cuenta remota de Gachy; la base SQLite local es la fuente de verdad.';

  @override
  String get systemLanguage => 'Usar el idioma de Windows';

  @override
  String get englishLanguage => 'Inglés';

  @override
  String get spanishLanguage => 'Español';

  @override
  String get automaticWishImport => 'Importación automática del historial';

  @override
  String get automaticWishImportSubtitle =>
      'Extracción privada y local desde la caché del cliente activo de Genshin';

  @override
  String get gameClientDetection => 'Detección del cliente del juego';

  @override
  String get genshinInstallationDetected =>
      'Se detectó la instalación de Genshin Impact';

  @override
  String get searchingGenshinInstallation =>
      'Buscando una instalación de Genshin Impact…';

  @override
  String gameRunning(String process) {
    return 'Juego abierto ($process)';
  }

  @override
  String get gameNotRunningCacheWorks =>
      'El juego está cerrado; una caché guardada válida todavía puede sincronizarse';

  @override
  String get wishCacheReady => 'La caché del historial está lista';

  @override
  String get wishCacheNotReady =>
      'La caché del historial todavía no está lista';

  @override
  String get prepareWishHistory => 'Actualizar la caché del historial';

  @override
  String get prepareWishHistorySteps =>
      '1. Abre Genshin Impact.\n2. Abre el menú de deseos con F3.\n3. Abre Historial en la esquina inferior izquierda.\n4. Regresa aquí y pulsa Comprobar de nuevo.';

  @override
  String get checkAgain => 'Comprobar de nuevo';

  @override
  String get importInProgress => 'Importación en curso';

  @override
  String get importingWishes => 'Importando deseos desde HoYoverse…';

  @override
  String get progressReadingCache =>
      'Leyendo la caché local y validando la sesión guardada…';

  @override
  String get progressConnecting => 'Conectando de forma segura con HoYoverse…';

  @override
  String progressDownloading(String banner, int pages, int items) {
    return 'Sincronizando $banner: $pages páginas revisadas, $items deseos encontrados';
  }

  @override
  String get progressSaving =>
      'Eliminando duplicados y guardando los deseos verificados en la base local…';

  @override
  String get progressBackingUp =>
      'Verificando la base de datos y creando el respaldo de recuperación…';

  @override
  String get progressCompleted =>
      'Sincronización terminada y guardada localmente';

  @override
  String get progressGeneric => 'Sincronizando el historial de deseos…';

  @override
  String itemsFound(int count) {
    return '$count encontrados';
  }

  @override
  String get stepReadCache => 'Leer la caché local y la sesión';

  @override
  String get stepConnect => 'Conectar con HoYoverse';

  @override
  String get stepDownload => 'Descargar solo las páginas necesarias';

  @override
  String get stepSave => 'Eliminar duplicados y guardar en SQLite';

  @override
  String get doNotCloseApplication =>
      'Mantén Gachy abierto hasta que termine la sincronización';

  @override
  String get cancelImport => 'Cancelar importación';

  @override
  String get importCompleted => 'Importación completada correctamente';

  @override
  String targetAccountSummary(String uid, String server) {
    return 'Cuenta de destino: UID $uid ($server)';
  }

  @override
  String get pityUpdatedAuthDiscarded =>
      'Se actualizaron los cálculos de pity y se descartó la referencia temporal de autenticación';

  @override
  String get targetAccount => 'Cuenta de destino';

  @override
  String wishesValue(int count) {
    return '$count deseos';
  }

  @override
  String newWishesValue(int count) {
    return '+$count nuevos';
  }

  @override
  String duplicatesValue(int count) {
    return '$count duplicados';
  }

  @override
  String pagesValue(int count) {
    return '$count páginas';
  }

  @override
  String get totalRecordsScanned => 'Registros totales revisados';

  @override
  String get newUnrecordedWishes => 'Deseos nuevos sin registrar';

  @override
  String get alreadyInLocalDatabase => 'Ya existentes en la base local';

  @override
  String get remotePagesRequested => 'Páginas remotas solicitadas';

  @override
  String get fastIncrementalBanners => 'Banners sincronizados incrementalmente';

  @override
  String get olderWishesPreserved => 'Deseos antiguos preservados localmente';

  @override
  String get historicalGapsNeedRepair =>
      'Huecos históricos que requieren importar un respaldo';

  @override
  String get dataConflictsDetected => 'Conflictos de datos detectados';

  @override
  String conflictsValue(int count) {
    return '$count conflictos';
  }

  @override
  String get authkeyDiscardedExplanation =>
      'El authkey se utilizó solo durante esta importación. Nunca se guardó ni registró y su referencia ya fue descartada.';

  @override
  String get viewInHistory => 'Ver en el historial';

  @override
  String get importFailed => 'Falló la importación';

  @override
  String get genericImportError => 'Ocurrió un error durante la importación.';

  @override
  String get hideDetails => 'Ocultar detalles';

  @override
  String get technicalDetails => 'Detalles técnicos';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get gameStatusCheckFailed =>
      'No se pudo comprobar el estado del cliente de Genshin.';

  @override
  String get expiredWishLink =>
      'La sesión guardada del historial expiró. Abre el historial una vez dentro de Genshin e inténtalo de nuevo.';

  @override
  String get invalidWishLink =>
      'La sesión guardada del historial no es válida. Abre el historial una vez dentro de Genshin e inténtalo de nuevo.';

  @override
  String get wishCacheNotFoundError =>
      'No se encontró la caché del historial de Genshin. Abre el menú con F3, entra en Historial e inténtalo de nuevo.';

  @override
  String get hoyoverseRateLimited =>
      'HoYoverse limitó temporalmente las solicitudes. Espera un momento e inténtalo de nuevo.';

  @override
  String get localDatabaseUnavailable =>
      'La base de datos local no está disponible.';

  @override
  String get invalidUigfDocument =>
      'El archivo no es un documento UIGF 4.2 válido.';

  @override
  String uigfValidationIssue(String code, String path) {
    return 'Error de validación UIGF $code en $path';
  }

  @override
  String get importOperationFailed => 'No se pudo completar la importación.';

  @override
  String uigfImportSummary(int inserted, int duplicates, int conflicts) {
    return 'Se importaron $inserted deseos; $duplicates duplicados y $conflicts conflictos';
  }

  @override
  String uigfImportFailed(String error) {
    return 'Falló la importación UIGF: $error';
  }

  @override
  String couldNotImportUigf(String error) {
    return 'No se pudo importar el archivo UIGF: $error';
  }

  @override
  String get fullRestoreReplacesData =>
      'Esto reemplaza las cuentas, deseos, recursos, datos del planificador y ajustes locales.';

  @override
  String get invalidArchive =>
      'El archivo no es válido o es incompatible con esta versión de Gachy.';

  @override
  String get fullArchiveRestored => 'Archivo completo restaurado correctamente';

  @override
  String archiveRestoreFailed(String error) {
    return 'Falló la restauración del archivo: $error';
  }

  @override
  String restoreSafetyExplanation(String filename) {
    return 'Se creará una instantánea de seguridad verificada antes de restaurar «$filename». Mantén Gachy abierto hasta que termine.';
  }

  @override
  String get restoringArchive => 'Restaurando archivo';

  @override
  String get restoreArchive => 'Restaurar archivo';

  @override
  String get databaseInitializationFailed =>
      'Falló la inicialización de la base de datos';

  @override
  String get databaseOpenFailed =>
      'Gachy no pudo abrir su almacenamiento local.';

  @override
  String get databaseDataSafeExplanation =>
      'Tu historial y tus archivos locales no fueron eliminados. La causa puede ser falta de permisos o espacio, o que otro proceso esté usando la base de datos.';

  @override
  String get openDataFolder => 'Abrir carpeta de datos';

  @override
  String get retryDatabase => 'Intentar de nuevo';

  @override
  String get openedSnapshotManager =>
      'Se abrió el administrador de puntos de recuperación en Datos y respaldos';

  @override
  String get openedExportManager => 'Se abrió Datos y respaldos para exportar';

  @override
  String historyGapsToast(int count) {
    return 'Faltan $count deseos históricos en la base local y ya no están disponibles remotamente. Importa un respaldo para repararlos.';
  }

  @override
  String newWishesImportedToast(int count) {
    return 'Se importaron $count deseos nuevos en la base de datos local';
  }

  @override
  String get wishesUpToDateToast =>
      'El historial está actualizado en la base de datos local';

  @override
  String get closeWithEscape => 'Cerrar (Esc)';

  @override
  String get unowned => 'Sin obtener';

  @override
  String copyTransition(String current, String desired, String copies) {
    return '$current → $desired ($copies)';
  }

  @override
  String get plannerSafeTitle => 'Protegido en el peor caso modelado';

  @override
  String get plannerSafeDescription =>
      'Las reservas configuradas y las fuentes de ingresos activas cubren este objetivo sin poner en riesgo bloqueos anteriores.';

  @override
  String get plannerRiskTitle => 'Cubierto solo en escenarios favorables';

  @override
  String plannerRiskDescription(int count) {
    return 'El escenario esperado cabe, pero faltan $count deseos para cubrir el peor caso modelado.';
  }

  @override
  String get plannerOneShotTitle => 'Un intento limitado de 50/50';

  @override
  String plannerOneShotDescription(int count) {
    return 'El gasto queda limitado a $count deseos para proteger los objetivos posteriores de prioridad absoluta.';
  }

  @override
  String get plannerInsufficientTitle => 'Presupuesto insuficiente';

  @override
  String plannerInsufficientDescription(int worst, int expected) {
    return 'Faltan $worst deseos para el peor caso y $expected para el escenario esperado.';
  }

  @override
  String get plannerInvalidTitle => 'Cronología de objetivos no válida';

  @override
  String get plannerInvalidDescription =>
      'Un objetivo ha vencido o las fechas entran en conflicto con el orden de la cola. Edita las fechas o reordena los objetivos.';

  @override
  String get plannerNoTargets => 'No hay objetivos en la cola';

  @override
  String get plannerQueueSafe =>
      'Toda la cola está protegida en el peor caso modelado';

  @override
  String get plannerQueueExpected =>
      'La cola cabe en el escenario esperado, pero sigue expuesta a la mala suerte';

  @override
  String get plannerQueueInsufficient =>
      'El presupuesto disponible no cubre la cola completa';

  @override
  String get incomeFrequencyDaily => 'Diaria';

  @override
  String get incomeFrequencyPatch => 'Por versión de seis semanas';

  @override
  String get incomeFrequencyOneTime => 'Una sola vez';

  @override
  String get incomeConfidenceManual => 'Fijo / manual';

  @override
  String get incomeConfidenceRecurring => 'Recurrente activado por el usuario';

  @override
  String get incomeConfidenceEstimated => 'Estimación';

  @override
  String accountSwitchTooltip(String name, String uid, String server) {
    return '$name\nUID: $uid ($server)\nSelecciona para cambiar de cuenta';
  }

  @override
  String timelineWishTooltip(
    String name,
    String banner,
    String date,
    int pity,
    String outcome,
  ) {
    return '$name\nBanner: $banner\nFecha: $date\nPity: $pity\nResultado: $outcome';
  }

  @override
  String get editTarget => 'Editar objetivo';

  @override
  String get editIncome => 'Editar fuente de ingresos';

  @override
  String get addIncome => 'Añadir fuente de ingresos';

  @override
  String get incomeName => 'Nombre del ingreso';

  @override
  String get incomeAmount => 'Protogemas por pago';

  @override
  String get incomeFrequency => 'Frecuencia';

  @override
  String get incomeEnabled => 'Incluir en proyecciones';

  @override
  String get incomeEmpty =>
      'Aún no hay fuentes. Añade una o empieza desde una plantilla.';

  @override
  String get incomeTemplate => 'Empezar desde una plantilla';

  @override
  String get incomeDailyTemplate => 'Encargos diarios';

  @override
  String get incomeSubscriptionTemplate => 'Ingreso diario de suscripción';

  @override
  String get incomeEventTemplate => 'Recompensa de evento';

  @override
  String get incomeCustomTemplate => 'Fuente personalizada';

  @override
  String get incomeTimingExplanation =>
      'Los pagos diarios se suman tras cada día completo desde el inicio. Las estimaciones por versión se suman tras cada periodo completo de 42 días. Un pago único llega en la fecha de inicio.';

  @override
  String get plannerDateMode => 'Calendario';

  @override
  String get plannerManualDates => 'Fechas manuales';

  @override
  String get plannerOfficialDates => 'Fechas de banner conocido';

  @override
  String get plannerBannerSelection => 'Banner y objeto promocional';

  @override
  String get plannerBannerUnavailable =>
      'No hay banners futuros que coincidan. Puedes introducir fechas manuales.';

  @override
  String get plannerStartDate => 'Disponible desde (hora local)';

  @override
  String get plannerEndDate => 'Fecha límite (hora local)';

  @override
  String get incomeStartDate =>
      'Inicio del primer periodo / fecha de pago (hora local)';

  @override
  String get incomeEndDate => 'Fin del ingreso (hora local)';

  @override
  String get plannerValidationName => 'Introduce un nombre.';

  @override
  String get plannerValidationCopies =>
      'Elige una meta superior a lo que posees. Un intento solo puede aspirar a una copia adicional.';

  @override
  String get plannerValidationDates =>
      'El fin no puede ser anterior al inicio.';

  @override
  String get plannerValidationExpired =>
      'Este objetivo ha vencido. Elige una fecha límite futura.';

  @override
  String get plannerValidationIdentity =>
      'Selecciona un banner conocido y su objeto promocional.';

  @override
  String get plannerValidationAmount => 'Introduce un número entero positivo.';

  @override
  String get plannerSaveFailed =>
      'No se pudo guardar el cambio. Vuelve a intentarlo.';

  @override
  String get plannerExpired => 'Vencido — edita las fechas';

  @override
  String get plannerManualIdentityNotice =>
      'Los objetivos manuales usan tus fechas. La garantía por puntos de destino requiere seleccionar el banner y arma correspondientes.';

  @override
  String get oneShotCycleTitle =>
      'Un intento: coste hasta el próximo 5 estrellas';

  @override
  String get oneShotCycleLimit => 'Coste máximo de un ciclo';

  @override
  String get oneShotCycleExplanation =>
      'Estas probabilidades describen llegar a un 5 estrellas, no obtener el objeto elegido. Un intento perdido termina aquí y transmite su estado al siguiente objetivo.';

  @override
  String get selectedWeapon => 'Arma elegida para el Camino Divino';

  @override
  String get chooseWeapon => 'Elige un arma promocional';

  @override
  String oneShotItemChance(String chance) {
    return 'Probabilidad modelada de obtener una copia si completas el intento: $chance%';
  }

  @override
  String get cycleConfidence => 'Confianza de llegar a un 5 estrellas';

  @override
  String get cycleTail => '5 estrellas tardío en un solo ciclo';

  @override
  String get deleteIncome => 'Eliminar fuente de ingresos';

  @override
  String get zzzExclusiveRescreening => 'Reposición exclusiva';

  @override
  String get zzzWEngineReverberation => 'Reposición de amplificadores';

  @override
  String openGame(String game) {
    return 'Abrir $game';
  }

  @override
  String gameStatusCheckFailedFor(String game) {
    return 'No se pudo comprobar el estado del cliente de $game.';
  }

  @override
  String accountIdentityUnavailableFor(String history) {
    return 'Gachy no pudo identificar una UID en la sesión más reciente de $history. Abre $history en la otra cuenta, comprueba que tenga al menos un registro y vuelve a intentarlo.';
  }

  @override
  String selectedAccountUnavailableFor(String history) {
    return 'La sesión más reciente de $history pertenece a otra cuenta. Usa Agregar cuenta para importarla o vuelve a abrir $history en la cuenta seleccionada.';
  }

  @override
  String gameSessionExpired(String game, String history) {
    return 'La sesión de $game expiró. Abre $history una vez e inténtalo de nuevo.';
  }

  @override
  String gameSessionInvalid(String game, String history) {
    return 'La sesión guardada de $game no es válida. Abre $history una vez e inténtalo de nuevo.';
  }

  @override
  String gameCacheMissing(String game, String history) {
    return 'No se encontró una sesión de $history. Ábrela una vez dentro de $game e inténtalo de nuevo.';
  }

  @override
  String noRecordsInPool(String game) {
    return 'Este canal aún no tiene registros. Importa desde $game o añade uno manualmente.';
  }
}
