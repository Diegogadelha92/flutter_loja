import 'package:flutter/material.dart';

import '../models/product.model.dart';

class ProdutoDetalhesPage extends StatelessWidget {
  final Produto produto;

  const ProdutoDetalhesPage({super.key, required this.produto});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(produto.nome), backgroundColor: Colors.amber),
      body: Column(
        children: [
          Image.network(
            produto.imagemUrl,
            height: 250,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox(
              height: 250,
              child: Center(child: Icon(Icons.image_not_supported, size: 56)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  produto.nome,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'R\$ ${produto.preco.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 20, color: Colors.green),
                ),
                const SizedBox(height: 10),
                Text(produto.descricao),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
