import 'package:app_loja/utils/shared_keys.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  Future<void> salvarUsuario({
    required String nome,
    required String email,
    required String telefone,
    required String senhaCriptografada,
  }) async {
    await _storage.write(key: SharedKeys.nameKey, value: nome);
    await _storage.write(key: SharedKeys.emailKey, value: email);
    await _storage.write(key: SharedKeys.phoneKey, value: telefone);
    await _storage.write(
      key: SharedKeys.passwordKey,
      value: senhaCriptografada,
    );
  }

  Future<String?> ler(String key) async {
    return _storage.read(key: key);
  }
}
