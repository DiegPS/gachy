import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../platform/windows/filesystem/shared_file_reader.dart';

class GenshinInstallInfo {
  final String gameDataDir;
  final String gameDir;
  final bool isGlobal;
  final String? logPath;

  const GenshinInstallInfo({
    required this.gameDataDir,
    required this.gameDir,
    required this.isGlobal,
    this.logPath,
  });

  @override
  String toString() =>
      'GenshinInstallInfo(gameDataDir: $gameDataDir, gameDir: $gameDir, isGlobal: $isGlobal, logPath: $logPath)';
}

class GenshinLogParserException implements Exception {
  final String message;
  const GenshinLogParserException(this.message);

  @override
  String toString() => 'GenshinLogParserException: $message';
}

class GenshinLogParser {
  static final RegExp _dataDirRegex = RegExp(
    r'([A-Za-z]:[/\\][^:\*\?"<>\|\r\n]+?[/\\](GenshinImpact_Data|YuanShen_Data))',
    caseSensitive: false,
  );

  /// Standard log file paths on Windows
  static List<String> getCandidateLogPaths() {
    final paths = <String>[];
    final userProfile = Platform.environment['USERPROFILE'];
    final localAppData = Platform.environment['LOCALAPPDATA'];
    final appData = Platform.environment['APPDATA'];

    final localLowCandidates = <String>{};
    if (userProfile != null && userProfile.isNotEmpty) {
      localLowCandidates.add(p.join(userProfile, 'AppData', 'LocalLow'));
    }
    if (localAppData != null && localAppData.isNotEmpty) {
      localLowCandidates.add(p.join(p.dirname(localAppData), 'LocalLow'));
    }
    if (appData != null && appData.isNotEmpty) {
      localLowCandidates.add(p.join(p.dirname(appData), 'LocalLow'));
    }

    for (final localLow in localLowCandidates) {
      paths.add(p.join(localLow, 'miHoYo', 'Genshin Impact', 'output_log.txt'));
      paths.add(p.join(localLow, 'miHoYo', '原神', 'output_log.txt'));
    }

    return paths;
  }

  /// Common installation paths to check as fallback if log file is unavailable
  static List<String> getCommonInstallPaths() {
    return [
      r'C:\Program Files\Epic Games\GenshinImpact\games\Genshin Impact game\GenshinImpact_Data',
      r'C:\Program Files\Genshin Impact\Genshin Impact game\GenshinImpact_Data',
      r'D:\Genshin Impact\Genshin Impact game\GenshinImpact_Data',
      r'E:\Genshin Impact\Genshin Impact game\GenshinImpact_Data',
      r'C:\Genshin Impact\Genshin Impact game\GenshinImpact_Data',
      r'D:\Games\Genshin Impact\Genshin Impact game\GenshinImpact_Data',
      r'C:\Games\Genshin Impact\Genshin Impact game\GenshinImpact_Data',
      r'C:\Program Files\Genshin Impact\Genshin Impact Game\YuanShen_Data',
      r'C:\Program Files\miHoYo\原神\YuanShen_Data',
      r'C:\Program Files\原神\原神 game\YuanShen_Data',
      r'C:\原神\原神 game\YuanShen_Data',
      r'D:\原神\原神 game\YuanShen_Data',
      r'C:\Games\原神\YuanShen_Data',
      r'D:\Games\原神\YuanShen_Data',
    ];
  }

  /// Finds and parses output_log.txt, returning the detected game install info
  static Future<GenshinInstallInfo?> locateAndParse({
    bool checkExists = true,
  }) async {
    for (final candidate in getCandidateLogPaths()) {
      final file = File(candidate);
      if (await file.exists()) {
        try {
          final bytes = await SharedFileReader.readFile(candidate);
          // Unity output_log.txt on Windows may contain non-UTF8 characters or BOM
          final content = utf8.decode(bytes, allowMalformed: true);
          final info = parseLogContent(
            content,
            logPath: candidate,
            checkExists: checkExists,
          );
          if (info != null) return info;
        } catch (_) {
          // Continue checking other candidates
        }
      }
    }

    // Fallback: check if common install directories exist on disk
    if (checkExists) {
      for (final commonPath in getCommonInstallPaths()) {
        final dir = Directory(commonPath);
        if (await dir.exists()) {
          final normalized = p.normalize(commonPath);
          final isGlobal = normalized.toLowerCase().contains(
            'genshinimpact_data',
          );
          return GenshinInstallInfo(
            gameDataDir: normalized,
            gameDir: p.dirname(normalized),
            isGlobal: isGlobal,
          );
        }
      }
    }

    return null;
  }

  /// Parses raw text content of output_log.txt to find GenshinImpact_Data or YuanShen_Data
  static GenshinInstallInfo? parseLogContent(
    String logContent, {
    String? logPath,
    bool checkExists = true,
  }) {
    final matches = _dataDirRegex.allMatches(logContent);
    for (final match in matches) {
      final rawPath = match.group(1);
      if (rawPath != null && rawPath.isNotEmpty) {
        final normalized = p.normalize(rawPath);
        if (checkExists) {
          final dir = Directory(normalized);
          if (!dir.existsSync()) {
            continue;
          }
        }

        final isGlobal = normalized.toLowerCase().contains(
          'genshinimpact_data',
        );
        return GenshinInstallInfo(
          gameDataDir: normalized,
          gameDir: p.dirname(normalized),
          isGlobal: isGlobal,
          logPath: logPath,
        );
      }
    }

    return null;
  }
}
