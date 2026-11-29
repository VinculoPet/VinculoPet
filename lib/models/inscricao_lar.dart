class InscricaoLar {
  final String nome;
  final String telefone;
  final String email;
  final String cidade;
  final String tipoAnimal; // 'Cachorro', 'Gato' ou 'Qualquer'
  final String observacoes;

  const InscricaoLar({
    required this.nome,
    required this.telefone,
    required this.email,
    required this.cidade,
    required this.tipoAnimal,
    this.observacoes = '',
  });

  Map<String, dynamic> toMap() => {
        'nome': nome,
        'telefone': telefone,
        'email': email,
        'cidade': cidade,
        'tipoAnimal': tipoAnimal,
        'observacoes': observacoes,
      };
}