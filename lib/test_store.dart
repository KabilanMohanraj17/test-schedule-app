import 'package:flutter/material.dart';
import 'test_model.dart';

class TestStore extends ChangeNotifier {
  final List<TestModel> _tests = [];

  List<TestModel> get tests => List.unmodifiable(_tests);

  void addTest(TestModel test) {
    _tests.add(test);
    notifyListeners();
  }

  void updateTest(int index, TestModel test) {
    if (index >= 0 && index < _tests.length) {
      _tests[index] = test;
      notifyListeners();
    }
  }

  void deleteTest(int index) {
    if (index >= 0 && index < _tests.length) {
      _tests.removeAt(index);
      notifyListeners();
    }
  }
}
