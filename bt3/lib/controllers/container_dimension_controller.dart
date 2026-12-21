import 'package:flutter/material.dart';

class ContainerDimensionController extends ChangeNotifier {
  double _radius = 50.0;
  String? _errorMessage;

  double get radius => _radius;
  String? get errorMessage => _errorMessage;

  bool updateRadius(String inputText) {
    final trimmed = inputText.trim();
    if (trimmed.isEmpty) {
      _errorMessage = 'Vui lòng nhập bán kính (10 - 200)';
      notifyListeners();
      return false;
    }

    final parsedValue = double.tryParse(trimmed);
    if (parsedValue == null || parsedValue < 10 || parsedValue > 200) {
      _errorMessage = 'Bán kính phải nằm trong khoảng từ 10 đến 200 pixel';
      notifyListeners();
      return false;
    }

    _radius = parsedValue;
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }
}