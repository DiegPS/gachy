class ResourceState {
  final int primogems;
  final int intertwinedFates;
  final int acquaintFates;
  final int starglitter;
  final int genesisCrystals;

  const ResourceState({
    this.primogems = 0,
    this.intertwinedFates = 0,
    this.acquaintFates = 0,
    this.starglitter = 0,
    this.genesisCrystals = 0,
  });

  /// 160 primogems = 1 wish
  double get primogemsAsWishes => primogems / 160.0;

  /// Starglitter can buy 1 fate for 5 starglitter
  int get starglitterAsFates => starglitter ~/ 5;

  /// Remainder primogems after converting to full wishes
  int get primogemRemainder => primogems % 160;

  /// Remainder starglitter after converting to fates
  int get starglitterRemainder => starglitter % 5;

  /// Remainder genesis crystals after converting to fates
  int get genesisCrystalRemainder => genesisCrystals % 160;

  /// Genesis crystals convertible to wishes
  int get genesisCrystalsAsWishes => genesisCrystals ~/ 160;

  /// Total wishes immediately executable for character/weapon event banners
  /// 12,840 primogems (80) + 14 fates = 94 executable wishes
  int get totalEventWishes => (primogems ~/ 160) + intertwinedFates;

  /// Total available if starglitter is converted
  int get totalEventWishesWithStarglitter =>
      totalEventWishes + starglitterAsFates;

  /// Total available if genesis crystals are converted
  int get totalEventWishesWithGenesisCrystals =>
      totalEventWishes + genesisCrystalsAsWishes;

  /// Total potential wishes if all convertible currencies (starglitter + crystals) are spent
  int get totalPotentialWishes =>
      totalEventWishes + starglitterAsFates + genesisCrystalsAsWishes;

  ResourceState copyWith({
    int? primogems,
    int? intertwinedFates,
    int? acquaintFates,
    int? starglitter,
    int? genesisCrystals,
  }) {
    return ResourceState(
      primogems: primogems ?? this.primogems,
      intertwinedFates: intertwinedFates ?? this.intertwinedFates,
      acquaintFates: acquaintFates ?? this.acquaintFates,
      starglitter: starglitter ?? this.starglitter,
      genesisCrystals: genesisCrystals ?? this.genesisCrystals,
    );
  }

  Map<String, dynamic> toJson() => {
    'primogems': primogems,
    'intertwinedFates': intertwinedFates,
    'acquaintFates': acquaintFates,
    'starglitter': starglitter,
    'genesisCrystals': genesisCrystals,
  };

  factory ResourceState.fromJson(Map<String, dynamic> json) => ResourceState(
    primogems: json['primogems'] as int? ?? 0,
    intertwinedFates: json['intertwinedFates'] as int? ?? 0,
    acquaintFates: json['acquaintFates'] as int? ?? 0,
    starglitter: json['starglitter'] as int? ?? 0,
    genesisCrystals: json['genesisCrystals'] as int? ?? 0,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResourceState &&
          runtimeType == other.runtimeType &&
          primogems == other.primogems &&
          intertwinedFates == other.intertwinedFates &&
          acquaintFates == other.acquaintFates &&
          starglitter == other.starglitter &&
          genesisCrystals == other.genesisCrystals;

  @override
  int get hashCode => Object.hash(
    primogems,
    intertwinedFates,
    acquaintFates,
    starglitter,
    genesisCrystals,
  );
}
