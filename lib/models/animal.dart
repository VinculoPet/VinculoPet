class Animal {
  final String id;
  final String nome;
  final String especie;
  final int idadeAnos;
  final String descricao;
  final String fotoUrl;
  final bool adotado;

  const Animal({
    required this.id,
    required this.nome,
    required this.especie,
    required this.idadeAnos,
    required this.descricao,
    required this.fotoUrl,
    this.adotado = false,
  });
}