import 'dart:convert';
import 'dart:io';

import 'package:app_loja/models/address.model.dart';

class ViaCepService {
  Future<Endereco> buscarCep(String cep) async {
    final cepLimpo = cep.replaceAll(RegExp(r'[^0-9]'), '');

    if (cepLimpo.length != 8) {
      throw Exception('CEP inválido');
    }

    final client = HttpClient();

    try {
      final request = await client.getUrl(
        Uri.parse('https://viacep.com.br/ws/$cepLimpo/json/'),
      );
      final response = await request.close();

      if (response.statusCode != 200) {
        throw Exception('Não foi possível consultar o CEP');
      }

      final body = await response.transform(utf8.decoder).join();
      final data = jsonDecode(body) as Map<String, dynamic>;

      if (data['erro'] == true) {
        throw Exception('CEP não encontrado');
      }

      return Endereco(
        cep: (data['cep'] ?? '').toString(),
        cidade: (data['localidade'] ?? '').toString(),
        bairro: (data['bairro'] ?? '').toString(),
        estado: (data['uf'] ?? '').toString(),
      );
    } finally {
      client.close(force: true);
    }
  }
}
