import 'package:flutter/material.dart';

class BottomNavProvider extends ChangeNotifier {
  int currentIndex = 0;

  void changeTab(int index) {
    if (index == 2) return; // nút +
    currentIndex = index;
    notifyListeners();
  }
}
