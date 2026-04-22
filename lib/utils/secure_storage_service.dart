import 'package:app_loja/utils/shared_keys.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  Future<void> salvarUsuario({
    required String nome,
    required String email,
    required String telefone,
    required String senhaCriptografada,
    String cep = '',
    String cidade = '',
    String bairro = '',
    String estado = '',
  }) async {
    await _storage.write(key: SharedKeys.nameKey, value: nome);
    await _storage.write(key: SharedKeys.emailKey, value: email);
    await _storage.write(key: SharedKeys.phoneKey, value: telefone);
    await _storage.write(
      key: SharedKeys.passwordKey,
      value: senhaCriptografada,
    );

    await salvarEndereco(
      cep: cep,
      cidade: cidade,
      bairro: bairro,
      estado: estado,
    );
  }

  Future<void> salvarEndereco({
    required String cep,
    required String cidade,
    required String bairro,
    required String estado,
  }) async {
    await _storage.write(key: SharedKeys.cepKey, value: cep);
    await _storage.write(key: SharedKeys.cityKey, value: cidade);
    await _storage.write(key: SharedKeys.districtKey, value: bairro);
    await _storage.write(key: SharedKeys.stateKey, value: estado);
  }

  Future<Map<String, String>> lerDadosDoUsuario() async {
    return {
      'nome': await ler(SharedKeys.nameKey) ?? '',
      'email': await ler(SharedKeys.emailKey) ?? '',
      'telefone': await ler(SharedKeys.phoneKey) ?? '',
      'cep': await ler(SharedKeys.cepKey) ?? '',
      'cidade': await ler(SharedKeys.cityKey) ?? '',
      'bairro': await ler(SharedKeys.districtKey) ?? '',
      'estado': await ler(SharedKeys.stateKey) ?? '',
    };
  }

  Future<String?> ler(String key) async {
    return _storage.read(key: key);
  }
}
