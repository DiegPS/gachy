import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/data/reference/feed/historical_banner_feed_provider.dart';

void main() {
  test('parses character and dual-weapon historical entries defensively', () {
    final raw = json.encode([
      {
        'version': '1.0',
        'start_time': '2020-09-28 06:00:00',
        'end_time': '2020-10-18 17:59:59',
        'uigf_type': 301,
        'order': 1,
        'up_orange1_item': 10000022,
        'up_orange2_item': 0,
      },
      {
        'version': '1.0',
        'start_time': '2020-09-28 06:00:00',
        'end_time': '2020-10-18 17:59:59',
        'uigf_type': 302,
        'order': 1,
        'up_orange1_item': 11501,
        'up_orange2_item': 12402,
      },
      {'version': 'broken'},
    ]);

    final entries = HistoricalBannerFeedProvider.parseFeedJson(raw);

    expect(entries, hasLength(2));
    expect(entries.first.featuredName, 'Venti');
    expect(entries.last.gachaType, '302');
    expect(entries.last.secondaryFeaturedItemId, '12402');
  });

  test('rejects a non-list root', () {
    expect(
      () => HistoricalBannerFeedProvider.parseFeedJson('{}'),
      throwsFormatException,
    );
  });
}
