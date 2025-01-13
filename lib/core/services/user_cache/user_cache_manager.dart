import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../View/auth/data/model/auth_user_model.dart';
import '../../../View/auth/domain/entites/auth_user_entites.dart';

class UserCacheManager {
  final SharedPreferences _prefs;
  UserCacheManager(this._prefs);

  Future<void> cacheUsers(List<AuthUserEntites> users) async {
    final userJsonList = users.map((user) => user.toJson()).toList();
    await _prefs.setString('cached_users', jsonEncode(userJsonList));
    await _prefs.setInt(
        'cached_users_timestamp', DateTime.now().millisecondsSinceEpoch);
  }

  Future<List<AuthUserEntites>> getCachedUsers() async {
    final cachedUsers = _prefs.getString('cached_users');
    final cachedTimestamp = _prefs.getInt('cached_users_timestamp');

    if (cachedUsers != null && cachedTimestamp != null) {
      final now = DateTime.now().millisecondsSinceEpoch;
      final cacheDuration = now - cachedTimestamp;

      if (cacheDuration < 3600000) {
        final userJsonList = jsonDecode(cachedUsers) as List<dynamic>;
        return userJsonList
            .map((json) => AuthUserModel.fromJson(json))
            .toList();
      }
    }
    return [];
  }
}
