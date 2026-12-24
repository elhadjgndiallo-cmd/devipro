import 'dart:js_interop';

@JS('canInstallDeviPro')
external JSBoolean _canInstallDeviPro();

@JS('isDeviProStandalone')
external JSBoolean _isDeviProStandalone();

@JS('isIosDeviPro')
external JSBoolean _isIosDeviPro();

@JS('installDeviPro')
external JSPromise<JSBoolean> _installDeviPro();

bool get pwaCanInstall {
  try {
    return _canInstallDeviPro().toDart;
  } catch (_) {
    return false;
  }
}

bool get pwaIsStandalone {
  try {
    return _isDeviProStandalone().toDart;
  } catch (_) {
    return false;
  }
}

bool get pwaIsIos {
  try {
    return _isIosDeviPro().toDart;
  } catch (_) {
    return false;
  }
}

Future<bool> promptPwaInstall() async {
  try {
    final result = await _installDeviPro().toDart;
    return result.toDart;
  } catch (_) {
    return false;
  }
}
