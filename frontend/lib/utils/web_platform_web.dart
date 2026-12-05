import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'web_platform.dart';

@JS('window.localStorage.getItem')
external JSString? _lsGetItem(JSString key);

@JS('window.localStorage.setItem')
external void _lsSetItem(JSString key, JSString value);

@JS('document.createElement')
external JSObject _createElement(JSString tagName);

@JS('document.body')
external _JSBody? get _docBody;

extension type _JSBody(JSObject _) implements JSObject {
  external void appendChild(JSObject node);
  external void removeChild(JSObject node);
}

extension type _JSAnchor(JSObject _) implements JSObject {
  external set href(String value);
  external set download(String value);
  external void click();
}

extension type _JSFile(JSObject _) implements JSObject {
  external String get name;
  external JSPromise<JSArrayBuffer> arrayBuffer();
}

extension type _JSFileList(JSObject _) implements JSObject {
  external int get length;
  external _JSFile? item(int index);
}

extension type _JSInput(JSObject _) implements JSObject {
  external set type(String value);
  external set accept(String value);
  external set onchange(JSFunction? value);
  external set oncancel(JSFunction? value);
  external _JSFileList? get files;
  external void click();
}

Future<void> initPersistentStorage() async {}

String? loadStoredValue(String key) {
  try {
    return _lsGetItem(key.toJS)?.toDart;
  } catch (_) {
    return null;
  }
}

void saveStoredValue(String key, String value) {
  try {
    _lsSetItem(key.toJS, value.toJS);
  } catch (_) {
    // Ignore storage quota errors.
  }
}

bool downloadTextFile(String fileName, String content) {
  try {
    final anchor = _JSAnchor(_createElement('a'.toJS));
    anchor.href =
        'data:text/markdown;charset=utf-8,${Uri.encodeComponent(content)}';
    anchor.download = fileName;
    final body = _docBody;
    if (body != null) {
      body.appendChild(anchor);
      anchor.click();
      body.removeChild(anchor);
    } else {
      anchor.click();
    }
    return true;
  } catch (_) {
    return false;
  }
}

Future<PickedResumeFile?> _pickWebFile(String accept) async {
  final completer = Completer<PickedResumeFile?>();
  try {
    final input = _JSInput(_createElement('input'.toJS));
    input.type = 'file';
    input.accept = accept;

    input.onchange = ((JSObject _) async {
      try {
        final files = input.files;
        if (files == null || files.length == 0) {
          if (!completer.isCompleted) completer.complete(null);
          return;
        }
        final file = files.item(0);
        if (file == null) {
          if (!completer.isCompleted) completer.complete(null);
          return;
        }
        final buffer = await file.arrayBuffer().toDart;
        final bytes = Uint8List.view(buffer.toDart);
        if (!completer.isCompleted) {
          completer.complete(PickedResumeFile(name: file.name, bytes: bytes));
        }
      } catch (_) {
        if (!completer.isCompleted) completer.complete(null);
      }
    }).toJS;

    input.oncancel = ((JSObject _) {
      if (!completer.isCompleted) completer.complete(null);
    }).toJS;

    input.click();
  } catch (_) {
    if (!completer.isCompleted) completer.complete(null);
  }
  return completer.future;
}

Future<PickedResumeFile?> pickResumeFile() =>
    _pickWebFile('.pdf,.docx,.doc,.txt,.md,.csv,.json');

Future<PickedResumeFile?> pickProfileImageFile() =>
    _pickWebFile('image/png,image/jpeg,image/webp');
