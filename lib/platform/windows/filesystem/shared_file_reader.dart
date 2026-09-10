import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

class SharedFileReadException implements Exception {
  final String message;
  final String path;
  final Object? cause;

  const SharedFileReadException(this.message, {required this.path, this.cause});

  @override
  String toString() => 'SharedFileReadException: $message ($path)';
}

/// Utility for safely reading files that may be locked or held open with shared
/// permissions by other processes (such as ZFGameBrowser.exe or GenshinImpact.exe).
class SharedFileReader {
  SharedFileReader._();

  /// Reads all bytes from [filePath], first trying standard Dart I/O and falling
  /// back to Windows Win32 FFI with full sharing flags (read, write, delete).
  static Future<Uint8List> readFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw SharedFileReadException('File does not exist', path: filePath);
    }

    try {
      return await file.readAsBytes();
    } on FileSystemException catch (ioEx) {
      if (Platform.isWindows) {
        try {
          return _readWithWin32Ffi(filePath);
        } catch (ffiEx) {
          // Last resort fallback: Attempt non-destructive temporary copy if shared reading fails
          try {
            final tempDir = Directory.systemTemp;
            final tempPath =
                '${tempDir.path}${Platform.pathSeparator}wt_temp_${DateTime.now().microsecondsSinceEpoch}.tmp';
            final tempFile = await file.copy(tempPath);
            try {
              final bytes = await tempFile.readAsBytes();
              return bytes;
            } finally {
              if (await tempFile.exists()) {
                await tempFile.delete();
              }
            }
          } catch (_) {
            throw SharedFileReadException(
              'Failed to read locked file with standard I/O, Win32 shared handle, and copy fallback: $ffiEx',
              path: filePath,
              cause: ffiEx,
            );
          }
        }
      }
      throw SharedFileReadException(
        'FileSystemException reading file: ${ioEx.message}',
        path: filePath,
        cause: ioEx,
      );
    }
  }

  /// Synchronous fallback using Win32 API directly
  static Uint8List readWithWin32(String filePath) {
    return _readWithWin32Ffi(filePath);
  }

  static Uint8List _readWithWin32Ffi(String filePath) {
    final kernel32 = DynamicLibrary.open('kernel32.dll');
    final createFile = kernel32
        .lookupFunction<
          IntPtr Function(
            Pointer<Utf16>,
            Uint32,
            Uint32,
            Pointer<Void>,
            Uint32,
            Uint32,
            IntPtr,
          ),
          int Function(Pointer<Utf16>, int, int, Pointer<Void>, int, int, int)
        >('CreateFileW');

    final getFileSizeEx = kernel32
        .lookupFunction<
          Int32 Function(IntPtr, Pointer<Int64>),
          int Function(int, Pointer<Int64>)
        >('GetFileSizeEx');

    final readFile = kernel32
        .lookupFunction<
          Int32 Function(
            IntPtr,
            Pointer<Uint8>,
            Uint32,
            Pointer<Uint32>,
            Pointer<Void>,
          ),
          int Function(int, Pointer<Uint8>, int, Pointer<Uint32>, Pointer<Void>)
        >('ReadFile');

    final closeHandle = kernel32
        .lookupFunction<Int32 Function(IntPtr), int Function(int)>(
          'CloseHandle',
        );

    final getLastError = kernel32
        .lookupFunction<Uint32 Function(), int Function()>('GetLastError');

    final pathPtr = filePath.toNativeUtf16();
    // dwDesiredAccess = GENERIC_READ (0x80000000)
    // dwShareMode = FILE_SHARE_READ (1) | FILE_SHARE_WRITE (2) | FILE_SHARE_DELETE (4) = 7
    // dwCreationDisposition = OPEN_EXISTING (3)
    // dwFlagsAndAttributes = FILE_ATTRIBUTE_NORMAL (0x80)
    final handle = createFile(
      pathPtr,
      0x80000000,
      0x00000007,
      nullptr,
      3,
      0x00000080,
      0,
    );
    calloc.free(pathPtr);

    if (handle == -1 || handle == 0) {
      final err = getLastError();
      throw SharedFileReadException(
        'Failed to open file with shared Win32 handle (error: $err)',
        path: filePath,
      );
    }

    try {
      final sizePtr = calloc<Int64>();
      try {
        if (getFileSizeEx(handle, sizePtr) == 0) {
          final err = getLastError();
          throw SharedFileReadException(
            'Failed to query file size via Win32 (error: $err)',
            path: filePath,
          );
        }
        final fileSize = sizePtr.value;
        if (fileSize < 0 || fileSize > 500 * 1024 * 1024) {
          throw SharedFileReadException(
            'Invalid file size: $fileSize bytes',
            path: filePath,
          );
        }

        if (fileSize == 0) {
          return Uint8List(0);
        }

        final buffer = calloc<Uint8>(fileSize);
        final bytesReadPtr = calloc<Uint32>();
        try {
          int totalRead = 0;
          while (totalRead < fileSize) {
            final toRead = (fileSize - totalRead) > 65536
                ? 65536
                : (fileSize - totalRead);
            final success = readFile(
              handle,
              buffer.elementAt(totalRead),
              toRead,
              bytesReadPtr,
              nullptr,
            );
            if (success == 0) {
              final err = getLastError();
              throw SharedFileReadException(
                'Win32 ReadFile failed after $totalRead bytes (error: $err)',
                path: filePath,
              );
            }
            final readNow = bytesReadPtr.value;
            if (readNow == 0) break;
            totalRead += readNow;
          }

          final result = Uint8List(totalRead);
          result.setAll(0, buffer.asTypedList(totalRead));
          return result;
        } finally {
          calloc.free(buffer);
          calloc.free(bytesReadPtr);
        }
      } finally {
        calloc.free(sizePtr);
      }
    } finally {
      closeHandle(handle);
    }
  }
}
