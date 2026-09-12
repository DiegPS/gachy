import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gachy/data/importers/genshin/genshin_log_parser.dart';

void main() {
  group('GenshinLogParser Unit Tests', () {
    test('Parses Global Genshin log line format correctly', () {
      const logSample = '''
Initialize engine version: 2017.4.30f1 (0)
GfxDevice: creating device client; threaded=1
DeserializeBinary (C:/Program Files/Epic Games/GenshinImpact/games/Genshin Impact game/GenshinImpact_Data/Persistent/AssetBundles/blocks/00/31049740.blk) onlyStreamingFalse appendFalse
LoadDataIndex succeed! file C:/Program Files/Epic Games/GenshinImpact/games/Genshin Impact game/GenshinImpact_Data/StreamingAssets/AssetBundles/blocks/00/31049741.blk
''';

      final info = GenshinLogParser.parseLogContent(
        logSample,
        checkExists: false,
      );

      expect(info, isNotNull);
      expect(info!.isGlobal, isTrue);
      expect(info.gameDataDir.contains('GenshinImpact_Data'), isTrue);
      expect(info.gameDir.contains('Genshin Impact game'), isTrue);
    });

    test('Parses China (YuanShen) log line format correctly', () {
      const logSample = '''
Warmup file D:/Games/Genshin/原神/YuanShen_Data/StreamingAssets/AssetBundles/blocks/00/123.blk
''';

      final info = GenshinLogParser.parseLogContent(
        logSample,
        checkExists: false,
      );

      expect(info, isNotNull);
      expect(info!.isGlobal, isFalse);
      expect(info.gameDataDir.contains('YuanShen_Data'), isTrue);
    });

    test('Parses Windows backslash format correctly', () {
      const logSample = '''
TelemetryInterface path:C:\\Games\\Genshin Impact\\Genshin Impact game\\GenshinImpact_Data\\SDKCaches, level:2, dest:0
''';

      final info = GenshinLogParser.parseLogContent(
        logSample,
        checkExists: false,
      );

      expect(info, isNotNull);
      expect(info!.isGlobal, isTrue);
      expect(info.gameDataDir.contains('GenshinImpact_Data'), isTrue);
    });

    test('Includes YuanShen installation fallbacks for Mainland China', () {
      final paths = GenshinLogParser.getCommonInstallPaths();

      expect(paths.where((path) => path.endsWith('YuanShen_Data')), isNotEmpty);
      expect(paths.any((path) => path.contains('原神')), isTrue);
    });

    test('Returns null when log content has no game directory path', () {
      const logSample =
          'Just some random logs without paths\nError: something broke';
      final info = GenshinLogParser.parseLogContent(
        logSample,
        checkExists: false,
      );
      expect(info, isNull);
    });

    test(
      'Locates real output_log.txt if present on this machine',
      tags: ['local-machine'],
      () async {
        final info = await GenshinLogParser.locateAndParse(checkExists: true);
        if (Platform.isWindows) {
          expect(info, isNotNull);
          expect(info!.gameDataDir.contains('GenshinImpact_Data'), isTrue);
          expect(Directory(info.gameDataDir).existsSync(), isTrue);
        }
      },
    );
  });
}
