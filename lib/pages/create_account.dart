import 'package:app_loja/pages/login.page.dart';
import 'package:app_loja/utils/password_hasher.dart';
import 'package:app_loja/utils/secure_storage_service.dart';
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

  bool _hidePassword = true;
  bool _isSaving = false;

  bool _validaEmail(String email) {
    if (!email.contains('@')) {
      return false;
    }

    final dominios = ['gmail.com', 'outlook.com', 'bol.com'];
    final pattern = email.split('@');
    if (pattern.length != 2) {
      return false;
    }

    return dominios.contains(pattern[1]);
  }

  bool _validarTelefone(String telefone) {
    return telefone.length == 11;
  }

  bool _validarNome(String nome) {
    return nome.trim().split(' ')[0].length >= 3;
  }

  bool _validarSenha(String senha) {
    return senha.trim().length >= 8;
  }

  bool _validarSenhasIguais(String senha, String confirmacao) {
    return senha == confirmacao;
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
    );

    if (!mounted) {
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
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
                  TextFormField(
                    controller: _name,
                    validator: (value) {
                      if (!_validarNome(value ?? '')) {
                        return 'Nome inválido';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Nome',
                      hintText: 'Digite seu nome',
                    ),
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
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'E-mail',
                      hintText: 'Digite seu e-mail',
                    ),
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
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Telefone',
                      hintText: 'Digite seu telefone',
                    ),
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
                    decoration: InputDecoration(
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _hidePassword = !_hidePassword;
                          });
                        },
                        icon: Icon(
                          _hidePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                      ),
                      border: const OutlineInputBorder(),
                      labelText: 'Senha',
                      hintText: 'Digite sua senha',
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
                    decoration: InputDecoration(
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _hidePassword = !_hidePassword;
                          });
                        },
                        icon: Icon(
                          _hidePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                      ),
                      border: const OutlineInputBorder(),
                      labelText: 'Confirmação de Senha',
                      hintText: 'Confirme sua senha',
                    ),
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
