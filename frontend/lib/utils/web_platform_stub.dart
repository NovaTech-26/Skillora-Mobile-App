import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'web_platform.dart';

final Map<String, String> _memoryStore = {};
SharedPreferences? _prefs;

Future<void> initPersistentStorage() async {
  try {
    _prefs ??= await SharedPreferences.getInstance();
    for (final key in _prefs!.getKeys()) {
      final val = _prefs!.getString(key);
      if (val != null) {
        _memoryStore[key] = val;
      }
    }
  } catch (_) {
    // Ignore plugin availability errors in headless unit tests.
  }
}

String? loadStoredValue(String key) => _memoryStore[key] ?? _prefs?.getString(key);

void saveStoredValue(String key, String value) {
  _memoryStore[key] = value;
  final prefs = _prefs;
  if (prefs != null) {
    unawaited(prefs.setString(key, value));
  }
}

bool downloadTextFile(String fileName, String content) => false;

Future<PickedResumeFile?> _extractPickedFile(FilePickerResult? result) async {
  if (result == null || result.files.isEmpty) return null;
  final file = result.files.single;
  var bytes = file.bytes;
  if (bytes == null && file.path != null && file.path!.isNotEmpty) {
    bytes = await File(file.path!).readAsBytes();
  }
  if (bytes == null) return null;
  return PickedResumeFile(name: file.name, bytes: bytes);
}

Future<PickedResumeFile?> pickResumeFile() async {
  FilePickerResult? result;
  try {
    result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx'],
      withData: true,
    );
  } on PlatformException {
    // Some Android file providers fail to filter custom extensions like docx.
    result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      withData: true,
    );
  }
  return _extractPickedFile(result);
}

Future<PickedResumeFile?> pickProfileImageFile() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.image,
    withData: true,
  );
  return _extractPickedFile(result);
}

