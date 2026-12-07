
import 'package:flutter/material.dart';

class GlobalLoader extends ChangeNotifier {
  bool _isLoading = false;

  String _message = 'Please wait...';

  bool get isLoading => _isLoading;

  String get message => _message;

  //===============================================================
  // SHOW GLOBAL LOADER
  //===============================================================

  void show({
    String message = 'Please wait...',
  }) {
    _message = message;
    _isLoading = true;
    notifyListeners();
  }

  //===============================================================
  // HIDE GLOBAL LOADER
  //===============================================================

  void hide() {
    if (!_isLoading) return;

    _isLoading = false;
    _message = 'Please wait...';

    notifyListeners();
  }

  //===============================================================
  // EXECUTE OPERATION WITH GLOBAL LOADER
  //===============================================================

  Future<T> run<T>(
    Future<T> Function() operation, {
    String message = 'Please wait...',
  }) async {
    show(message: message);

    try {
      // Allow the overlay to render before starting the operation.
      await WidgetsBinding.instance.endOfFrame;

      return await operation();

    } finally {
      // Always hide the loader, including when an exception occurs.
      hide();
    }
  }
}
