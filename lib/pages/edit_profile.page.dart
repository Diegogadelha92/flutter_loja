import 'package:app_loja/models/address.model.dart';
import 'package:app_loja/utils/password_hasher.dart';
import 'package:app_loja/utils/secure_storage_service.dart';
import 'package:app_loja/utils/shared_keys.dart';
import 'package:app_loja/utils/via_cep_service.dart';
import 'package:flutter/material.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final SecureStorageService _storage = SecureStorageService();
  final ViaCepService _viaCepService = ViaCepService();

  final TextEditingController _email = TextEditingController();
  final TextEditingController _nome = TextEditingController();
  final TextEditingController _telefone = TextEditingController();
  final TextEditingController _senha = TextEditingController();
  final TextEditingController _cep = TextEditingController();
  final TextEditingController _cidade = TextEditingController();
  final TextEditingController _bairro = TextEditingController();
  final TextEditingController _estado = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  bool _hidePassword = true;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    final dados = await _storage.lerDadosDoUsuario();

    _nome.text = dados['nome'] ?? '';
    _email.text = dados['email'] ?? '';
    _telefone.text = dados['telefone'] ?? '';
    _cep.text = dados['cep'] ?? '';
    _cidade.text = dados['cidade'] ?? '';
    _bairro.text = dados['bairro'] ?? '';
    _estado.text = dados['estado'] ?? '';

    if (!mounted) {
      return;
    }

    setState(() {
      _loading = false;
    });
  }

  bool _validaEmail(String email) {
    return email.contains('@') && email.split('@').length == 2;
  }

  bool _validarTelefone(String telefone) {
    return telefone.replaceAll(RegExp(r'[^0-9]'), '').length >= 10;
  }

  Future<void> _buscarCep() async {
    try {
      final Endereco endereco = await _viaCepService.buscarCep(_cep.text);
      setState(() {
        _cep.text = endereco.cep;
        _cidade.text = endereco.cidade;
        _bairro.text = endereco.bairro;
        _estado.text = endereco.estado;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _saving = true;
    });

    final senhaAtual = await _storage.ler(SharedKeys.passwordKey);
    final senhaParaSalvar = _senha.text.trim().isEmpty
        ? (senhaAtual ?? '')
        : PasswordHasher.hash(_senha.text);

    await _storage.salvarUsuario(
      nome: _nome.text,
      email: _email.text,
      telefone: _telefone.text,
      senhaCriptografada: senhaParaSalvar,
      cep: _cep.text,
      cidade: _cidade.text,
      bairro: _bairro.text,
      estado: _estado.text,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _saving = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perfil atualizado com sucesso.')),
    );
    Navigator.pop(context);
  }

  InputDecoration _decoracao(String label, {Widget? suffixIcon}) {
    return InputDecoration(
      border: const OutlineInputBorder(),
      labelText: label,
      suffixIcon: suffixIcon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar perfil'),
        backgroundColor: Colors.amber,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) => _validaEmail(value ?? '') ? null : 'E-mail inválido',
                      decoration: _decoracao('E-mail'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nome,
                      validator: (value) => (value ?? '').trim().length >= 3 ? null : 'Nome inválido',
                      decoration: _decoracao('Nome'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _telefone,
                      keyboardType: TextInputType.phone,
                      validator: (value) => _validarTelefone(value ?? '') ? null : 'Telefone inválido',
                      decoration: _decoracao('Telefone'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _senha,
                      obscureText: _hidePassword,
                      validator: (value) {
                        if ((value ?? '').isEmpty) {
                          return null;
                        }
                        if (value!.trim().length < 8) {
                          return 'A senha deve ter no mínimo 8 caracteres';
                        }
                        return null;
                      },
                      decoration: _decoracao(
                        'Senha',
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _hidePassword = !_hidePassword;
                            });
                          },
                          icon: Icon(
                            _hidePassword ? Icons.visibility : Icons.visibility_off,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _cep,
                      keyboardType: TextInputType.number,
                      validator: (value) => value == null || value.isEmpty ? 'Informe o CEP' : null,
                      decoration: _decoracao(
                        'Endereço (CEP)',
                        suffixIcon: IconButton(
                          onPressed: _buscarCep,
                          icon: const Icon(Icons.search),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _cidade,
                      readOnly: true,
                      decoration: _decoracao('Cidade'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _bairro,
                      readOnly: true,
                      decoration: _decoracao('Bairro'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _estado,
                      readOnly: true,
                      decoration: _decoracao('Estado'),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _saving ? null : _salvar,
                      child: _saving
                          ? const CircularProgressIndicator()
                          : const Text('SALVAR ALTERAÇÕES'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
