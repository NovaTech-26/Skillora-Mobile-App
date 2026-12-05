import 'dart:typed_data';

import 'web_platform_stub.dart'
    if (dart.library.js_interop) 'web_platform_web.dart' as impl;

class PickedResumeFile {
  final String name;
  final Uint8List bytes;

  const PickedResumeFile({required this.name, required this.bytes});
}

Future<void> initPersistentStorage() => impl.initPersistentStorage();

String? loadStoredValue(String key) => impl.loadStoredValue(key);

void saveStoredValue(String key, String value) => impl.saveStoredValue(key, value);

bool downloadTextFile(String fileName, String content) =>
    impl.downloadTextFile(fileName, content);

Future<PickedResumeFile?> pickResumeFile() => impl.pickResumeFile();

Future<PickedResumeFile?> pickProfileImageFile() => impl.pickProfileImageFile();
