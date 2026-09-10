class ImportProgress {
  final String stage;
  final String? currentBannerCode;
  final String? currentBannerName;
  final int pagesFetched;
  final int itemsFetched;
  final double? progressFraction;
  final String message;

  const ImportProgress({
    required this.stage,
    this.currentBannerCode,
    this.currentBannerName,
    this.pagesFetched = 0,
    this.itemsFetched = 0,
    this.progressFraction,
    required this.message,
  });

  @override
  String toString() =>
      'ImportProgress(stage: $stage, banner: $currentBannerCode, pages: $pagesFetched, items: $itemsFetched, msg: $message)';
}
