import 'package:app_loja/pages/edit_address.page.dart';
import 'package:app_loja/pages/edit_profile.page.dart';
import 'package:app_loja/utils/secure_storage_service.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final SecureStorageService _storage = SecureStorageService();

  Map<String, String> _dados = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    final dados = await _storage.lerDadosDoUsuario();

    if (!mounted) {
      return;
    }

    setState(() {
      _dados = dados;
      _loading = false;
    });
  }

  Future<void> _abrirEditarPerfil() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EditProfilePage()),
    );
    await _carregarDados();
  }

  Future<void> _abrirEditarEndereco() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EditAddressPage()),
    );
    await _carregarDados();
  }

  Widget _infoTile({required IconData icon, required String titulo, required String valor}) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(titulo),
        subtitle: Text(valor.isEmpty ? 'Não informado' : valor),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil do usuário'),
        backgroundColor: Colors.amber,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const CircleAvatar(
                  radius: 42,
                  child: Icon(Icons.person, size: 42),
                ),
                const SizedBox(height: 16),
                _infoTile(
                  icon: Icons.person_outline,
                  titulo: 'Nome',
                  valor: _dados['nome'] ?? '',
                ),
                _infoTile(
                  icon: Icons.email_outlined,
                  titulo: 'E-mail',
                  valor: _dados['email'] ?? '',
                ),
                _infoTile(
                  icon: Icons.phone_outlined,
                  titulo: 'Telefone',
                  valor: _dados['telefone'] ?? '',
                ),
                _infoTile(
                  icon: Icons.location_on_outlined,
                  titulo: 'CEP',
                  valor: _dados['cep'] ?? '',
                ),
                _infoTile(
                  icon: Icons.location_city_outlined,
                  titulo: 'Cidade',
                  valor: _dados['cidade'] ?? '',
                ),
                _infoTile(
                  icon: Icons.map_outlined,
                  titulo: 'Bairro',
                  valor: _dados['bairro'] ?? '',
                ),
                _infoTile(
                  icon: Icons.flag_outlined,
                  titulo: 'Estado',
                  valor: _dados['estado'] ?? '',
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _abrirEditarPerfil,
                  icon: const Icon(Icons.edit),
                  label: const Text('Editar perfil'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _abrirEditarEndereco,
                  icon: const Icon(Icons.home_outlined),
                  label: const Text('Editar endereço'),
                ),
              ],
            ),
    );
  }
}
