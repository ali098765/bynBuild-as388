import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
class SettingsService {
  static const _secure = FlutterSecureStorage();
  static const _keyName = 'gemini_api_key';
  Future<String> getApiKey() async => (await _secure.read(key: _keyName)) ?? '';
  Future<void> saveApiKey(String key) => _secure.write(key: _keyName, value: key.trim());
  Future<void> deleteApiKey() => _secure.delete(key: _keyName);
  Future<String> getModel() async { final p=await SharedPreferences.getInstance(); return p.getString('gemini_model') ?? 'gemini-3.8-flash'; }
  Future<void> saveModel(String model) async { final p=await SharedPreferences.getInstance(); await p.setString('gemini_model',model); }
}
