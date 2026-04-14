import 'package:app_loja/models/product.model.dart';
import 'package:app_loja/utils/database_helper.dart';
import 'package:flutter/material.dart';

class ProductFormPage extends StatefulWidget {
  final Produto? produto;

  const ProductFormPage({super.key, this.produto});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _precoController = TextEditingController();
  final TextEditingController _descricaoController = TextEditingController();
  final TextEditingController _imagemController = TextEditingController();

  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  bool get isEdicao => widget.produto != null;

  @override
  void initState() {
    super.initState();
    if (widget.produto != null) {
      _nomeController.text = widget.produto!.nome;
      _precoController.text = widget.produto!.preco.toString();
      _descricaoController.text = widget.produto!.descricao;
      _imagemController.text = widget.produto!.imagemUrl;
    }
  }

  Future<void> salvarProduto() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final produto = Produto(
      id: widget.produto?.id,
      nome: _nomeController.text,
      preco: double.parse(_precoController.text.replaceAll(',', '.')),
      descricao: _descricaoController.text,
      imagemUrl: _imagemController.text,
    );

    if (isEdicao) {
      await _databaseHelper.updateProduto(produto);
    } else {
      await _databaseHelper.insertProduto(produto);
    }

    if (!mounted) {
      return;
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdicao ? 'Atualizar Produto' : 'Cadastrar Produto'),
        backgroundColor: Colors.amber,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nomeController,
                decoration: const InputDecoration(
                  labelText: 'Nome do produto',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Informe o nome do produto';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _precoController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Preço',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Informe o preço';
                  }
                  if (double.tryParse(value.replaceAll(',', '.')) == null) {
                    return 'Preço inválido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descricaoController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Informe a descrição';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _imagemController,
                decoration: const InputDecoration(
                  labelText: 'URL da imagem',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Informe a URL da imagem';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: salvarProduto,
                child: Text(isEdicao ? 'ATUALIZAR' : 'CADASTRAR'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
