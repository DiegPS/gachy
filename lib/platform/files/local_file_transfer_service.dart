import 'dart:io';

import 'package:file_selector/file_selector.dart';

class SelectedTextFile {
  final String name;
  final String path;
  final String contents;

  const SelectedTextFile({
    required this.name,
    required this.path,
    required this.contents,
  });
}

/// Thin platform boundary for user-selected import and export files.
class LocalFileTransferService {
  const LocalFileTransferService();

  static const XTypeGroup _jsonFiles = XTypeGroup(
    label: 'JSON documents',
    extensions: <String>['json'],
  );

  Future<SelectedTextFile?> pickJsonFile() async {
    final selected = await openFile(
      acceptedTypeGroups: const <XTypeGroup>[_jsonFiles],
    );
    if (selected == null) return null;
    return SelectedTextFile(
      name: selected.name,
      path: selected.path,
      contents: await selected.readAsString(),
    );
  }

  Future<String?> saveJson({
    required String suggestedName,
    required String contents,
  }) async {
    final location = await getSaveLocation(
      suggestedName: suggestedName,
      acceptedTypeGroups: const <XTypeGroup>[_jsonFiles],
    );
    if (location == null) return null;

    final file = File(location.path);
    await file.writeAsString(contents, flush: true);
    if (!await file.exists() || await file.length() == 0) {
      throw FileSystemException(
        'The exported file could not be verified.',
        file.path,
      );
    }
    return file.path;
  }
}
