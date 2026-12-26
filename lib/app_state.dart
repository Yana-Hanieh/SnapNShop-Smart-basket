import 'package:flutter/foundation.dart';

/// Very small global state: which basket is connected to the customer's account.
/// null = no basket connected yet.
class AppState {
  static final ValueNotifier<String?> basketId = ValueNotifier<String?>(null);

  /// FR-03: verify the Basket ID. For the prototype a valid ID looks like
  /// SNS-BASKET-07. Later this check should call the backend instead.
  static bool isValidBasketId(String code) {
    return RegExp(r'^SNS-BASKET-\d{2}$').hasMatch(code.trim());
  }

  /// "SNS-BASKET-07" -> "#07"
  static String basketLabel(String code) {
    final digits = code.split('-').last;
    return '#$digits';
  }
}
