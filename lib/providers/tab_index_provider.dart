import 'package:flutter/foundation.dart';

/// Lets any screen (e.g. an empty-cart "Start Shopping" button) switch
/// the active bottom-navigation tab without reaching into HomeShell's
/// private state.
class TabIndexProvider extends ChangeNotifier {
  int _index = 0;
  int get index => _index;

  void setIndex(int value) {
    if (_index == value) return;
    _index = value;
    notifyListeners();
  }
}
