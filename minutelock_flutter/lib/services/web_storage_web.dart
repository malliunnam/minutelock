import 'dart:js_interop';

@JS('window.localStorage')
external _LocalStorage get _localStorage;

extension type _LocalStorage(JSObject _) implements JSObject {
  external String? getItem(String key);
  external void setItem(String key, String value);
}

const String _storageKey = 'minutelock_rules_v1';

String? loadWebPersistedRules() {
  try {
    return _localStorage.getItem(_storageKey);
  } catch (_) {
    return null;
  }
}

void saveWebPersistedRules(String payloadJson) {
  try {
    _localStorage.setItem(_storageKey, payloadJson);
  } catch (_) {
    // Ignore storage quota/private-mode errors safely.
  }
}
