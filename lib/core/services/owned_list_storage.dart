import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/api_client.dart';

class OwnedListStorage<T> {
  const OwnedListStorage(
    this._preferences, {
    required this.name,
    required this.fromJson,
    required this.toJson,
  });

  final SharedPreferencesAsync _preferences;
  final String name;
  final T Function(JsonMap json) fromJson;
  final JsonMap Function(T item) toJson;

  String _key(String owner) => '$name.$owner';

  /// Skips items that can't be read.
  Future<List<T>> read(String owner) async {
    final items = <T>[];
    try {
      final source = await _preferences.getString(_key(owner));
      if (source == null) return items;
      for (final item in jsonDecode(source) as List) {
        try {
          items.add(fromJson(item as JsonMap));
        } catch (error) {
          debugPrint('Ignoring unreadable item in $name: $error');
        }
      }
    } catch (error) {
      debugPrint('Could not read $name: $error');
    }
    return items;
  }

  Future<void> save(String owner, List<T> items) async {
    try {
      if (items.isEmpty) {
        await _preferences.remove(_key(owner));
      } else {
        await _preferences.setString(
          _key(owner),
          jsonEncode([for (final item in items) toJson(item)]),
        );
      }
    } catch (error) {
      debugPrint('Could not save $name: $error');
    }
  }
}
