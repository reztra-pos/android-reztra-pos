import 'package:flutter_secure_storage_plus/flutter_secure_storage_plus.dart';
import 'package:get/get.dart';

class StorageService extends GetxService {
  final _secureStorage = FlutterSecureStoragePlus();

  static const String _urlKey = 'target_url';

  Future<StorageService> init() async {
    return this;
  }

  Future<void> saveUrl(String url) async {
    await _secureStorage.write(key: _urlKey, value: url);
  }

  Future<String> getUrl() async {
    return await _secureStorage.read(key: _urlKey) ??
        "https://reztra.signsolsa.com";
  }

  Future<void> clearUrl() async {
    await _secureStorage.delete(key: _urlKey);
  }
}
