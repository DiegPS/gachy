import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wish_tracker/platform/windows/filesystem/shared_file_reader.dart';
import 'package:wish_tracker/platform/windows/process/process_detector.dart';

void main() {
  group('Windows Platform Helpers', () {
    test('ProcessDetector runs without throwing and returns status', () {
      final status = ProcessDetector.checkGameRunning();
      // On Windows or in test, it should be a valid GameProcessStatus
      expect(status, isNotNull);
      expect(status.isRunning, isA<bool>());
    });

    test('SharedFileReader reads normal files correctly', () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'shared_reader_test_',
      );
      try {
        final testFile = File('${tempDir.path}/test.txt');
        await testFile.writeAsString('Hello Genshin Wish Importer!');

        final bytes = await SharedFileReader.readFile(testFile.path);
        expect(String.fromCharCodes(bytes), 'Hello Genshin Wish Importer!');
      } finally {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'SharedFileReader throws SharedFileReadException on missing file',
      () async {
        expect(
          () => SharedFileReader.readFile(
            'C:/definitely/non_existent_file_xyz_123.dat',
          ),
          throwsA(isA<SharedFileReadException>()),
        );
      },
    );

    if (Platform.isWindows) {
      test(
        'SharedFileReader.readWithWin32 reads file via Win32 FFI handle',
        () async {
          final tempDir = await Directory.systemTemp.createTemp(
            'win32_reader_test_',
          );
          try {
            final testFile = File('${tempDir.path}/test_win32.txt');
            await testFile.writeAsString('Win32 FFI Direct Read Success');

            final bytes = SharedFileReader.readWithWin32(testFile.path);
            expect(
              String.fromCharCodes(bytes),
              'Win32 FFI Direct Read Success',
            );
          } finally {
            await tempDir.delete(recursive: true);
          }
        },
      );
    }
  });
}
