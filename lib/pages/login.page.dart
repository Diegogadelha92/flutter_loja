import 'package:app_loja/pages/create_account.dart';
import 'package:app_loja/pages/home.page.dart';
import 'package:app_loja/utils/password_hasher.dart';
import 'package:app_loja/utils/secure_storage_service.dart';
import 'package:app_loja/utils/shared_keys.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _login = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool _hidePassword = true;
  bool _doLogin = false;

  Future<void> _mostrarErro() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('As credenciais estão inválidas'),
        content: const Text('Verifique e-mail e senha para continuar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }

  Future<void> _entrar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final storage = SecureStorageService();
    final storeEmail = await storage.ler(SharedKeys.emailKey);
    final storePassword = await storage.ler(SharedKeys.passwordKey);
    final senhaDigitadaCriptografada = PasswordHasher.hash(_password.text);

    if (_login.text == storeEmail && senhaDigitadaCriptografada == storePassword) {
      setState(() {
        _doLogin = true;
      });

      if (!mounted) {
        return;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
      return;
    }

    await _mostrarErro();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const FlutterLogo(size: 100),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _login,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'O login é obrigatório';
                      }
                      if (!value.contains('@')) {
                        return 'Insira um e-mail válido';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Login',
                      hintText: 'Digite seu e-mail',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _password,
                    obscureText: _hidePassword,
                    validator: (value) {
                      if (value == null || value.length < 8) {
                        return 'A senha deve ter pelo menos 8 caracteres';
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
                  ElevatedButton(
                    onPressed: _entrar,
                    style: const ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(Colors.blue),
                      fixedSize: WidgetStatePropertyAll(Size(double.maxFinite, 52)),
                    ),
                    child: _doLogin
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'ENTRAR',
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CreateAccount(),
                        ),
                      );
                    },
                    style: const ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(Colors.orange),
                      fixedSize: WidgetStatePropertyAll(Size(double.maxFinite, 52)),
                    ),
                    child: const Text(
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
