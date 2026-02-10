import 'dart:typed_data';

/// Stub for File when dart:io is not available (Web platform)
class File {
  File(String path);

  Future<bool> exists() async => false;
  Future<Uint8List> readAsBytes() async => Uint8List(0);
}
