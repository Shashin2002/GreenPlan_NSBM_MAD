import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Web implementation using Navigator.onLine and online/offline events.

Future<bool> checkConnectivity() async {
  try {
    return web.window.navigator.onLine;
  } on Object catch (_) {
    return true; // Assume online if check fails
  }
}

Stream<bool> onConnectivityChanged() {
  return Stream<bool>.multi(
    (controller) {
      final online = ((web.Event event) => controller.add(true)).toJS;
      final offline = ((web.Event event) => controller.add(false)).toJS;
      web.window.addEventListener('online', online);
      web.window.addEventListener('offline', offline);
      controller.onCancel = () {
        web.window.removeEventListener('online', online);
        web.window.removeEventListener('offline', offline);
      };
    },
    isBroadcast: true,
  );
}
