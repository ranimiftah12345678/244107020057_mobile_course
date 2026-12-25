import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class AiKeyStore {
  Future<String?> readKey();
  Future<void> saveKey(String key);
  Future<void> deleteKey();
}

class SecureAiKeyStore implements AiKeyStore {
  const SecureAiKeyStore(this.storage);

  static const keyName = 'clean_notes_ai_api_key';
  final FlutterSecureStorage storage;

  @override
  Future<String?> readKey() => storage.read(key: keyName);

  @override
  Future<void> saveKey(String key) => storage.write(key: keyName, value: key);

  @override
  Future<void> deleteKey() => storage.delete(key: keyName);
}
