import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../domain/games/hoyo_game_profile.dart';
import '../../../platform/windows/filesystem/shared_file_reader.dart';
import '../genshin/genshin_log_parser.dart';

class HoyoInstallInfo {
  const HoyoInstallInfo({
    required this.gameDataDir,
    required this.gameDir,
    required this.isGlobal,
    this.logPath,
  });

  final String gameDataDir;
  final String gameDir;
  final bool isGlobal;
  final String? logPath;
}

class HoyoLogParser {
  HoyoLogParser._();

  static List<String> candidateLogPaths(HoyoGameProfile profile) {
    final roots = <String>{};
    final userProfile = Platform.environment['USERPROFILE'];
    final localAppData = Platform.environment['LOCALAPPDATA'];
    final appData = Platform.environment['APPDATA'];
    if (userProfile != null && userProfile.isNotEmpty) {
      roots.add(p.join(userProfile, 'AppData', 'LocalLow'));
    }
    if (localAppData != null && localAppData.isNotEmpty) {
      roots.add(p.join(p.dirname(localAppData), 'LocalLow'));
    }
    if (appData != null && appData.isNotEmpty) {
      roots.add(p.join(p.dirname(appData), 'LocalLow'));
    }

    return [
      for (final root in roots)
        for (final relative in profile.localLowPaths)
          for (final logName in profile.logFileNames)
            p.joinAll([root, ...relative, logName]),
    ];
  }

  static Future<HoyoInstallInfo?> locateAndParse(
    HoyoGameProfile profile,
  ) async {
    if (profile.gameId == HoyoGameProfile.genshin.gameId) {
      final legacy = await GenshinLogParser.locateAndParse();
      return legacy == null
          ? null
          : HoyoInstallInfo(
              gameDataDir: legacy.gameDataDir,
              gameDir: legacy.gameDir,
              isGlobal: legacy.isGlobal,
              logPath: legacy.logPath,
            );
    }
    for (final candidate in candidateLogPaths(profile)) {
      final file = File(candidate);
      if (!await file.exists()) continue;
      try {
        final content = utf8.decode(
          await SharedFileReader.readFile(candidate),
          allowMalformed: true,
        );
        final result = parseLogContent(
          content,
          profile: profile,
          logPath: candidate,
        );
        if (result != null) return result;
      } catch (_) {
        // Player-prev.log may be stale or partially locked. Continue safely.
      }
    }
    return null;
  }

  static HoyoInstallInfo? parseLogContent(
    String content, {
    required HoyoGameProfile profile,
    String? logPath,
    bool checkExists = true,
  }) {
    if (profile.gameId == HoyoGameProfile.genshin.gameId) {
      final regex = RegExp(
        r'([A-Za-z]:[/\\][^:\*\?"<>\|\r\n]+?[/\\](GenshinImpact_Data|YuanShen_Data))',
        caseSensitive: false,
      );
      for (final match in regex.allMatches(content)) {
        final value = match.group(1);
        if (value == null) continue;
        final normalized = p.normalize(value);
        if (checkExists && !Directory(normalized).existsSync()) continue;
        return HoyoInstallInfo(
          gameDataDir: normalized,
          gameDir: p.dirname(normalized),
          isGlobal: normalized.toLowerCase().contains('genshinimpact_data'),
          logPath: logPath,
        );
      }
      return null;
    }

    for (final rawLine in const LineSplitter().convert(content).reversed) {
      final line = rawLine.trim();
      final prefixIndex = line.indexOf(profile.logPathPrefix);
      if (prefixIndex < 0) continue;
      var value = line.substring(prefixIndex + profile.logPathPrefix.length);
      if (profile.logPathSuffix.isNotEmpty) {
        final suffixIndex = value.toLowerCase().lastIndexOf(
          profile.logPathSuffix.toLowerCase(),
        );
        if (suffixIndex < 0) continue;
        value = value.substring(0, suffixIndex);
      }
      final normalized = p.normalize(value.trim().replaceAll('/', p.separator));
      if (!p.isAbsolute(normalized)) continue;
      if (checkExists && !Directory(normalized).existsSync()) continue;
      return HoyoInstallInfo(
        gameDataDir: normalized,
        gameDir: p.dirname(normalized),
        isGlobal: _isGlobalLogPath(logPath),
        logPath: logPath,
      );
    }
    return null;
  }

  static bool _isGlobalLogPath(String? logPath) {
    final lower = logPath?.toLowerCase() ?? '';
    return !lower.contains('mihoyo\\崩坏') &&
        !lower.contains('mihoyo\\绝区零') &&
        !lower.contains('mihoyo/崩坏') &&
        !lower.contains('mihoyo/绝区零');
  }
}
