class Produto {
  int? id;
  final String nome;
  final double preco;
  final String descricao;
  final String imagemUrl;

  Produto({
    this.id,
    required this.nome,
    required this.preco,
    required this.descricao,
    required this.imagemUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'preco': preco,
      'descricao': descricao,
      'imagemUrl': imagemUrl,
    };
  }

  factory Produto.fromMap(Map<String, dynamic> map) {
    return Produto(
      id: map['id'] as int?,
      nome: map['nome'] as String,
      preco: (map['preco'] as num).toDouble(),
      descricao: map['descricao'] as String,
      imagemUrl: map['imagemUrl'] as String,
    );
  }
}
