import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

final class _PROCESSENTRY32W extends Struct {
  @Uint32()
  external int dwSize;
  @Uint32()
  external int cntUsage;
  @Uint32()
  external int th32ProcessID;
  @IntPtr()
  external int th32DefaultHeapID;
  @Uint32()
  external int th32ModuleID;
  @Uint32()
  external int cntThreads;
  @Uint32()
  external int th32ParentProcessID;
  @Int32()
  external int pcPriClassBase;
  @Uint32()
  external int dwFlags;
  @Array(260)
  external Array<Uint16> szExeFile;
}

class GameProcessStatus {
  final bool isRunning;
  final String? processName;
  final int? pid;

  const GameProcessStatus({
    required this.isRunning,
    this.processName,
    this.pid,
  });

  @override
  String toString() =>
      'GameProcessStatus(isRunning: $isRunning, processName: $processName, pid: $pid)';
}

/// Lightweight, read-only Windows process detector for Genshin Impact.
/// Does NOT open process handles with PROCESS_ALL_ACCESS, NEVER inspects memory.
class ProcessDetector {
  ProcessDetector._();

  static const List<String> targetProcesses = [
    'genshinimpact.exe',
    'yuanshen.exe',
  ];

  static GameProcessStatus checkGameRunning({
    Iterable<String> processNames = targetProcesses,
  }) {
    if (!Platform.isWindows) {
      return const GameProcessStatus(isRunning: false);
    }

    try {
      final kernel32 = DynamicLibrary.open('kernel32.dll');
      final createSnapshot = kernel32
          .lookupFunction<
            IntPtr Function(Uint32, Uint32),
            int Function(int, int)
          >('CreateToolhelp32Snapshot');

      final processFirst = kernel32
          .lookupFunction<
            Int32 Function(IntPtr, Pointer<_PROCESSENTRY32W>),
            int Function(int, Pointer<_PROCESSENTRY32W>)
          >('Process32FirstW');

      final processNext = kernel32
          .lookupFunction<
            Int32 Function(IntPtr, Pointer<_PROCESSENTRY32W>),
            int Function(int, Pointer<_PROCESSENTRY32W>)
          >('Process32NextW');

      final closeHandle = kernel32
          .lookupFunction<Int32 Function(IntPtr), int Function(int)>(
            'CloseHandle',
          );

      // TH32CS_SNAPPROCESS = 0x00000002
      final snapshot = createSnapshot(0x00000002, 0);
      if (snapshot == -1 || snapshot == 0) {
        return const GameProcessStatus(isRunning: false);
      }

      final entryPtr = calloc<_PROCESSENTRY32W>();
      entryPtr.ref.dwSize = sizeOf<_PROCESSENTRY32W>();

      try {
        if (processFirst(snapshot, entryPtr) != 0) {
          do {
            final exeName = _extractExeName(entryPtr.ref.szExeFile);
            for (final target in processNames) {
              if (exeName.toLowerCase() == target) {
                final pid = entryPtr.ref.th32ProcessID;
                return GameProcessStatus(
                  isRunning: true,
                  processName: exeName,
                  pid: pid,
                );
              }
            }
          } while (processNext(snapshot, entryPtr) != 0);
        }
      } finally {
        calloc.free(entryPtr);
        closeHandle(snapshot);
      }
    } catch (_) {
      // Fall back safely if Win32 enumeration fails
      return const GameProcessStatus(isRunning: false);
    }

    return const GameProcessStatus(isRunning: false);
  }

  static String _extractExeName(Array<Uint16> buffer) {
    final codeUnits = <int>[];
    for (int i = 0; i < 260; i++) {
      final charCode = buffer[i];
      if (charCode == 0) break;
      codeUnits.add(charCode);
    }
    return String.fromCharCodes(codeUnits);
  }
}
