import 'package:app_loja/models/address.model.dart';
import 'package:app_loja/pages/login.page.dart';
import 'package:app_loja/utils/password_hasher.dart';
import 'package:app_loja/utils/secure_storage_service.dart';
import 'package:app_loja/utils/via_cep_service.dart';
import 'package:flutter/material.dart';

class CreateAccount extends StatefulWidget {
  const CreateAccount({super.key});

  @override
  State<CreateAccount> createState() => _CreateAccountState();
}

class _CreateAccountState extends State<CreateAccount> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();
  final TextEditingController _cep = TextEditingController();
  final TextEditingController _cidade = TextEditingController();
  final TextEditingController _bairro = TextEditingController();
  final TextEditingController _estado = TextEditingController();

  final ViaCepService _viaCepService = ViaCepService();

  bool _hidePassword = true;
  bool _isSaving = false;
  bool _searchingCep = false;

  bool _validaEmail(String email) {
    return email.contains('@') && email.split('@').length == 2;
  }

  bool _validarTelefone(String telefone) {
    return telefone.replaceAll(RegExp(r'[^0-9]'), '').length >= 10;
  }

  bool _validarNome(String nome) {
    return nome.trim().split(' ').first.length >= 3;
  }

  bool _validarSenha(String senha) {
    return senha.trim().length >= 8;
  }

  bool _validarSenhasIguais(String senha, String confirmacao) {
    return senha == confirmacao;
  }

  Future<void> _buscarCep() async {
    try {
      setState(() {
        _searchingCep = true;
      });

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
    } finally {
      if (mounted) {
        setState(() {
          _searchingCep = false;
        });
      }
    }
  }

  Future<void> _criarConta() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final storage = SecureStorageService();
    final senhaCriptografada = PasswordHasher.hash(_password.text);

    await storage.salvarUsuario(
      nome: _name.text,
      email: _email.text,
      telefone: _phone.text,
      senhaCriptografada: senhaCriptografada,
      cep: _cep.text,
      cidade: _cidade.text,
      bairro: _bairro.text,
      estado: _estado.text,
    );

    if (!mounted) {
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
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
      appBar: AppBar(title: const Text('Criar conta')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const FlutterLogo(size: 100),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _name,
                    validator: (value) {
                      if (!_validarNome(value ?? '')) {
                        return 'Nome inválido';
                      }
                      return null;
                    },
                    decoration: _decoracao('Nome'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _email,
                    validator: (value) {
                      if (!_validaEmail(value ?? '')) {
                        return 'Email inválido';
                      }
                      return null;
                    },
                    keyboardType: TextInputType.emailAddress,
                    decoration: _decoracao('E-mail'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phone,
                    validator: (value) {
                      if (!_validarTelefone(value ?? '')) {
                        return 'Telefone inválido';
                      }
                      return null;
                    },
                    keyboardType: TextInputType.phone,
                    decoration: _decoracao('Telefone'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _password,
                    obscureText: _hidePassword,
                    validator: (value) {
                      if (!_validarSenha(value ?? '')) {
                        return 'Senha deve ter no mínimo 8 caracteres';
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
                    controller: _confirmPassword,
                    obscureText: _hidePassword,
                    validator: (value) {
                      String errors = '';
                      if (!_validarSenha(value ?? '')) {
                        errors += 'Senha deve ter no mínimo 8 caracteres. ';
                      }
                      if (!_validarSenhasIguais(_password.text, value ?? '')) {
                        errors += 'As senhas devem ser iguais';
                      }
                      return errors.isEmpty ? null : errors;
                    },
                    decoration: _decoracao(
                      'Confirmação de Senha',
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
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Informe o CEP';
                      }
                      return null;
                    },
                    decoration: _decoracao(
                      'CEP',
                      suffixIcon: _searchingCep
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : IconButton(
                              onPressed: _buscarCep,
                              icon: const Icon(Icons.search),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _cidade,
                    readOnly: true,
                    validator: (value) => (value ?? '').isEmpty ? 'Busque um CEP válido' : null,
                    decoration: _decoracao('Cidade'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _bairro,
                    readOnly: true,
                    validator: (value) => (value ?? '').isEmpty ? 'Busque um CEP válido' : null,
                    decoration: _decoracao('Bairro'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _estado,
                    readOnly: true,
                    validator: (value) => (value ?? '').isEmpty ? 'Busque um CEP válido' : null,
                    decoration: _decoracao('Estado'),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _criarConta,
                    style: const ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(Colors.orange),
                      fixedSize: WidgetStatePropertyAll(Size(double.maxFinite, 52)),
                    ),
                    child: _isSaving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'CRIAR CONTA',
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
