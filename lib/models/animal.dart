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

  factory Animal.fromMap(String id, Map<String, dynamic> map) => Animal(
    id: id,
    nome: map['nome'] ?? '',
    especie: map['especie'] ?? '',
    idadeAnos: (map['idadeAnos'] as num?)?.toInt() ?? 0,
    descricao: map['descricao'] ?? '',
    fotoUrl: map['fotoUrl'] ?? '',
    adotado: map['adotado'] ?? false,
  );

  Map<String, dynamic> toMap() => {
    'nome': nome,
    'especie': especie,
    'idadeAnos': idadeAnos,
    'descricao': descricao,
    'fotoUrl': fotoUrl,
    'adotado': adotado,
  };
}
