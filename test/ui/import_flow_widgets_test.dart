import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/features/backup/presentation/widgets/import_preview_dialog.dart';
import 'package:wish_tracker/features/import/presentation/import_source_dialog.dart';
import 'package:wish_tracker/l10n/generated/app_localizations.dart';
import 'package:wish_tracker/ui/theme/app_theme.dart';

void main() {
  testWidgets('import source dialog exposes all three distinct sources', (
    tester,
  ) async {
    ImportSource? selected;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                selected = await ImportSourceDialog.show(context);
              },
              child: const Text('Open import'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open import'));
    await tester.pumpAndSettle();

    expect(find.text('Sync from Genshin'), findsOneWidget);
    expect(find.text('Import UIGF File'), findsOneWidget);
    expect(find.text('Restore Full Archive'), findsOneWidget);
    expect(find.text('Recommended'), findsOneWidget);

    await tester.tap(find.text('Import UIGF File'));
    await tester.pumpAndSettle();

    expect(selected, ImportSource.uigfFile);
    expect(find.text('Import Data'), findsNothing);
  });

  testWidgets('UIGF preview selects accounts and blocks repeat submission', (
    tester,
  ) async {
    final completer = Completer<bool>();
    var calls = 0;
    Set<String>? submittedUids;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () {
                ImportPreviewDialog.show(
                  context: context,
                  filename: 'wishes.json',
                  accountUids: const ['600000001', '700000002'],
                  totalRecords: 20,
                  newRecords: 8,
                  duplicateRecords: 12,
                  conflictRecords: 0,
                  onConfirmImport: (uids) {
                    calls++;
                    submittedUids = uids;
                    return completer.future;
                  },
                );
              },
              child: const Text('Preview'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('UID 700000002'));
    await tester.pump();
    await tester.tap(find.text('Merge Selected Accounts'));
    await tester.pump();
    await tester.tap(find.text('Merge Selected Accounts'));
    await tester.pump();

    expect(calls, 1);
    expect(submittedUids, {'600000001'});
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(true);
    await tester.pumpAndSettle();
    expect(find.text('Import Preview (UIGF 4.2)'), findsNothing);
  });
}
