import 'game_id.dart';

class GameVocabulary {
  const GameVocabulary({
    required this.pullSingular,
    required this.pullPlural,
    required this.historyLabel,
    required this.poolLabel,
  });

  final String pullSingular;
  final String pullPlural;
  final String historyLabel;
  final String poolLabel;
}

class GameCapabilitySet {
  const GameCapabilitySet({
    required this.localImport,
    required this.automaticSync,
    required this.manualEntry,
    required this.planner,
    required this.resources,
  });

  final bool localImport;
  final bool automaticSync;
  final bool manualEntry;
  final bool planner;
  final bool resources;
}

class GamePoolDefinition {
  const GamePoolDefinition({
    required this.code,
    required this.kind,
    required this.hardPity,
    required this.softPity,
  });

  final String code;
  final String kind;
  final int hardPity;
  final int softPity;
}

class GameResourceDefinition {
  const GameResourceDefinition({
    required this.id,
    required this.displayName,
    this.unitsPerPull,
  });

  final String id;
  final String displayName;
  final int? unitsPerPull;
}

class GameDescriptor {
  const GameDescriptor({
    required this.id,
    required this.displayName,
    required this.vocabulary,
    required this.capabilities,
    required this.pools,
    required this.resources,
    required this.transferFormats,
  });

  final GameId id;
  final String displayName;
  final GameVocabulary vocabulary;
  final GameCapabilitySet capabilities;
  final List<GamePoolDefinition> pools;
  final List<GameResourceDefinition> resources;
  final Set<String> transferFormats;
}
