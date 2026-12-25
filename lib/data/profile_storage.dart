import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:snapnshop/models/shopping_profile.dart';

const _key = 'shopping_profile';

/// Keeps [profile] on this device. Throws when it could not be written.
Future<void> saveShoppingProfile(ShoppingProfile profile) =>
    SharedPreferencesAsync().setString(_key, jsonEncode(profile.toJson()));

/// The profile saved on this device, or null without a readable one.
Future<ShoppingProfile?> loadShoppingProfile() async {
  try {
    final text = await SharedPreferencesAsync().getString(_key);
    if (text == null) return null;
    return ShoppingProfile.fromJson(jsonDecode(text) as Map<String, dynamic>);
  } catch (error) {
    // The app must start even when the saved profile is damaged.
    debugPrint('Loading the shopping profile failed: $error');
    return null;
  }
}
