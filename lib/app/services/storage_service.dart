import 'package:flutter_secure_storage_plus/flutter_secure_storage_plus.dart';
import 'package:get/get.dart';

class StorageService extends GetxService {
  final _secureStorage = FlutterSecureStoragePlus();

  static const String _urlKey = 'target_url';
  static const String _loginTimestampKey = 'login_timestamp';
  static const String _inbuiltPrinterAddressKey = 'inbuilt_printer_address';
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

  Future<void> saveInbuiltPrinterAddress(String address) async {
    await _secureStorage.write(key: _inbuiltPrinterAddressKey, value: address);
  }

  Future<String?> getInbuiltPrinterAddress() async {
    return await _secureStorage.read(key: _inbuiltPrinterAddressKey);
  }

  /// Single saved Bluetooth printer used for every `type: bluetooth` print
  /// job. Written by the manual Bluetooth setup screen, or by the picker
  /// dialog the first time a print job needs it.
  static const String _defaultBluetoothPrinterKey = 'bt_printer_default';

  Future<void> saveDefaultBluetoothPrinterAddress(String address) async {
    await _secureStorage.write(
      key: _defaultBluetoothPrinterKey,
      value: address,
    );
  }

  Future<String?> getDefaultBluetoothPrinterAddress() async {
    return await _secureStorage.read(key: _defaultBluetoothPrinterKey);
  }
}
