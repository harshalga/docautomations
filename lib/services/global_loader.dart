
import 'package:flutter/material.dart';

class GlobalLoader extends ChangeNotifier {
  bool _isLoading = false;

  String _message = 'Please wait...';

  bool get isLoading => _isLoading;

  String get message => _message;

  void show({
    String message = 'Please wait...',
  }) {
    _message = message;
    _isLoading = true;
    notifyListeners();
  }

  void hide() {
    if (!_isLoading) return;

    _isLoading = false;
    _message = 'Please wait...';

    notifyListeners();
  }

  Future<T> run<T>(
    Future<T> Function() operation, {
    String message = 'Please wait...',
  }) async {
    show(message: message);

    try {
      return await operation();
    } finally {
      hide();
    }
  }
}
