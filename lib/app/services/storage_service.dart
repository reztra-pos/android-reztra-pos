import 'package:flutter_secure_storage_plus/flutter_secure_storage_plus.dart';
import 'package:get/get.dart';

class StorageService extends GetxService {
  final _secureStorage = FlutterSecureStoragePlus();

  static const String _urlKey = 'target_url';
  static const String _loginTimestampKey = 'login_timestamp';
  static const String _defaultUrl = "https://reztra.signsolsa.com";

  Future<StorageService> init() async {
    return this;
  }

  Future<void> saveUrl(String url) async {
    await _secureStorage.write(key: _urlKey, value: url);
  }

  Future<String> getUrl() async {
    return await _secureStorage.read(key: _urlKey) ?? _defaultUrl;
  }

  Future<void> saveLoginTimestamp(DateTime timestamp) async {
    final existing = await getLoginTimestamp();
    if (existing != null) return;

    await _secureStorage.write(
      key: _loginTimestampKey,
      value: timestamp.toIso8601String(),
    );
  }

  Future<DateTime?> getLoginTimestamp() async {
    final ts = await _secureStorage.read(key: _loginTimestampKey);
    if (ts == null) return null;
    return DateTime.tryParse(ts);
  }

  String getDefaultUrl() => _defaultUrl;

  Future<void> clearUrl() async {
    await _secureStorage.delete(key: _urlKey);
  }

  Future<void> clearLoginTimestamp() async {
    await _secureStorage.delete(key: _loginTimestampKey);
  }
}
