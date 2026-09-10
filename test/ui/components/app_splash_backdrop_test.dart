import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/data/metadata/visual_metadata_service.dart';
import 'package:wish_tracker/domain/models/wish.dart';
import 'package:wish_tracker/ui/components/app_splash_backdrop.dart';

class _FakeVisualMetadataService extends VisualMetadataService {
  final File imageFile;

  _FakeVisualMetadataService(this.imageFile);

  @override
  Future<File?> resolveSplashFile({
    String? canonicalItemId,
    String? fallbackName,
    WishItemType? itemType,
    int? rarity,
  }) async => imageFile;
}

void main() {
  testWidgets('builds two image layers and the diagonal divider', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync(
      'wish_tracker_dual_splash_test_',
    );
    final imageFile =
        File('${directory.path}${Platform.pathSeparator}image.png')
          ..writeAsBytesSync(
            base64Decode(
              'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAAAdSURBVDhPY/jPwPCfEsyALkAqHjVg1IBRAwaLAQAwxP4Q7zYsrwAAAABJRU5ErkJggg==',
            ),
          );
    addTearDown(() {
      PaintingBinding.instance.imageCache
        ..clear()
        ..clearLiveImages();
      try {
        directory.deleteSync(recursive: true);
      } catch (_) {}
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          visualMetadataServiceProvider.overrideWithValue(
            _FakeVisualMetadataService(imageFile),
          ),
        ],
        child: const MaterialApp(
          home: SizedBox(
            width: 400,
            height: 200,
            child: AppSplashBackdrop(
              canonicalItemId: '10000120',
              itemName: 'Flins',
              secondaryCanonicalItemId: '10000116',
              secondaryItemName: 'Ineffa',
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey('dual-splash-primary')), findsOneWidget);
    expect(find.byKey(const ValueKey('dual-splash-secondary')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('dual-splash-diagonal-divider')),
      findsOneWidget,
    );
  });

  testWidgets('frames tall weapon assets completely in a horizontal card', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync(
      'wish_tracker_weapon_splash_test_',
    );
    final imageFile =
        File('${directory.path}${Platform.pathSeparator}weapon.png')
          ..writeAsBytesSync(
            base64Decode(
              'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAAAdSURBVDhPY/jPwPCfEsyALkAqHjVg1IBRAwaLAQAwxP4Q7zYsrwAAAABJRU5ErkJggg==',
            ),
          );
    addTearDown(() {
      PaintingBinding.instance.imageCache
        ..clear()
        ..clearLiveImages();
      try {
        directory.deleteSync(recursive: true);
      } catch (_) {}
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          visualMetadataServiceProvider.overrideWithValue(
            _FakeVisualMetadataService(imageFile),
          ),
        ],
        child: const MaterialApp(
          home: SizedBox(
            width: 600,
            height: 200,
            child: AppSplashBackdrop(
              canonicalItemId: '13516',
              itemName: 'Bloodsoaked Ruins',
              secondaryCanonicalItemId: '13515',
              secondaryItemName: 'Fractured Halo',
              itemType: WishItemType.weapon,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(RotatedBox), findsNWidgets(2));
    final artwork = tester.widgetList<Image>(find.byType(Image));
    expect(artwork, hasLength(2));
    expect(artwork.every((image) => image.fit == BoxFit.contain), isTrue);
    expect(tester.takeException(), isNull);
  });
}
