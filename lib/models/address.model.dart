class Endereco {
  final String cep;
  final String cidade;
  final String bairro;
  final String estado;

  const Endereco({
    required this.cep,
    required this.cidade,
    required this.bairro,
    required this.estado,
  });

  factory Endereco.empty() {
    return const Endereco(cep: '', cidade: '', bairro: '', estado: '');
  }

  bool get isEmpty {
    return cep.isEmpty && cidade.isEmpty && bairro.isEmpty && estado.isEmpty;
  }
}
