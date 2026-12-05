import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

/// Random id created once per install. Sent to the backend as `x-device-id`
/// so each device gets its own watchlist.
class DeviceId {
  static String? _cached;

  static Future<String> get() async {
    if (_cached != null) return _cached!;

    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString('device_id');
    if (id == null) {
      final rnd = Random.secure();
      id = List.generate(16, (_) => rnd.nextInt(16).toRadixString(16)).join();
      await prefs.setString('device_id', id);
    }
    _cached = id;
    return id;
  }
}
