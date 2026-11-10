import 'package:web/web.dart' as web;

import 'locale_store.dart';

class LocaleStoreImpl implements LocaleStore {
  @override
  Future<String?> readLocaleCode() async {
    try {
      return web.window.localStorage.getItem(kLocaleStorageKey);
    } on Object catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeLocaleCode(String code) async {
    try {
      web.window.localStorage.setItem(kLocaleStorageKey, code);
    } on Object catch (_) {
      // Ignore storage errors.
    }
  }
}
