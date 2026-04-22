import 'package:app_loja/models/address.model.dart';
import 'package:app_loja/utils/secure_storage_service.dart';
import 'package:app_loja/utils/via_cep_service.dart';
import 'package:flutter/material.dart';

class EditAddressPage extends StatefulWidget {
  const EditAddressPage({super.key});

  @override
  State<EditAddressPage> createState() => _EditAddressPageState();
}

class _EditAddressPageState extends State<EditAddressPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final SecureStorageService _storage = SecureStorageService();
  final ViaCepService _viaCepService = ViaCepService();

  final TextEditingController _cep = TextEditingController();
  final TextEditingController _cidade = TextEditingController();
  final TextEditingController _bairro = TextEditingController();
  final TextEditingController _estado = TextEditingController();

  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _carregarEndereco();
  }

  Future<void> _carregarEndereco() async {
    final dados = await _storage.lerDadosDoUsuario();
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

    await _storage.salvarEndereco(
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
      const SnackBar(content: Text('Endereço atualizado com sucesso.')),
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
        title: const Text('Editar endereço'),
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
                      controller: _cep,
                      keyboardType: TextInputType.number,
                      validator: (value) => value == null || value.isEmpty ? 'Informe o CEP' : null,
                      decoration: _decoracao(
                        'CEP',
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
                          : const Text('SALVAR ENDEREÇO'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
