import 'package:app_loja/models/product.model.dart';
import 'package:app_loja/pages/product_detail.page.dart';
import 'package:app_loja/pages/product_form.page.dart';
import 'package:app_loja/pages/profile.page.dart';
import 'package:app_loja/utils/database_helper.dart';
import 'package:app_loja/utils/secure_storage_service.dart';
import 'package:app_loja/utils/shared_keys.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;
  final SecureStorageService _storage = SecureStorageService();

  List<Produto> listaProdutos = [];
  String nomeUsuario = '';

  @override
  void initState() {
    super.initState();
    recuperarUsuario();
    carregarProdutos();
  }

  Future<void> recuperarUsuario() async {
    final storeName = await _storage.ler(SharedKeys.nameKey);
    setState(() {
      nomeUsuario = storeName ?? '';
    });
  }

  Future<void> carregarProdutos() async {
    final produtos = await _databaseHelper.getProdutos();
    setState(() {
      listaProdutos = produtos;
    });
  }

  Future<void> removerProduto(int id) async {
    await _databaseHelper.deleteProduto(id);
    await carregarProdutos();
  }

  Future<void> abrirFormulario({Produto? produto}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductFormPage(produto: produto),
      ),
    );
    await carregarProdutos();
  }

  Future<void> _abrirPerfil() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfilePage()),
    );
    await recuperarUsuario();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bem-vinde, $nomeUsuario'),
        backgroundColor: Colors.amber,
        elevation: 6,
        shadowColor: Colors.black,
        actions: [
          IconButton(
            onPressed: _abrirPerfil,
            icon: const Icon(Icons.person),
            tooltip: 'Perfil',
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Expanded(
                child: listaProdutos.isEmpty
                    ? const Center(child: Text('Nenhum produto cadastrado.'))
                    : ListView.builder(
                        itemCount: listaProdutos.length,
                        itemBuilder: (context, index) {
                          final produto = listaProdutos[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ListTile(
                              leading: Image.network(
                                produto.imagemUrl,
                                width: 50,
                                errorBuilder: (_, _, _) =>
                                    const Icon(Icons.image_not_supported),
                              ),
                              title: Text(produto.nome),
                              subtitle: Text(
                                'R\$ ${produto.preco.toStringAsFixed(2)}',
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ProdutoDetalhesPage(produto: produto),
                                  ),
                                );
                              },
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) async {
                                  if (value == 'editar') {
                                    await abrirFormulario(produto: produto);
                                  }
                                  if (value == 'remover' &&
                                      produto.id != null) {
                                    await removerProduto(produto.id!);
                                  }
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: 'editar',
                                    child: Text('Atualizar'),
                                  ),
                                  PopupMenuItem(
                                    value: 'remover',
                                    child: Text('Remover'),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => abrirFormulario(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
