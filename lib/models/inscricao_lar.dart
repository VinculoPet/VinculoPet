import 'package:cloud_firestore/cloud_firestore.dart';

class InscricaoLar {
  final String id;
  final String nome;
  final String telefone;
  final String email;
  final String cidade;
  final String tipoAnimal; // 'Cachorro', 'Gato' ou 'Qualquer'
  final String observacoes;
  final DateTime? criadoEm;

  const InscricaoLar({
    this.id = '',
    required this.nome,
    required this.telefone,
    required this.email,
    required this.cidade,
    required this.tipoAnimal,
    this.observacoes = '',
    this.criadoEm,
  });

  factory InscricaoLar.fromMap(String id, Map<String, dynamic> map) =>
      InscricaoLar(
        id: id,
        nome: map['nome'] ?? '',
        telefone: map['telefone'] ?? '',
        email: map['email'] ?? '',
        cidade: map['cidade'] ?? '',
        tipoAnimal: map['tipoAnimal'] ?? 'Qualquer',
        observacoes: map['observacoes'] ?? '',
        criadoEm: (map['criadoEm'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toMap() => {
        'nome': nome,
        'telefone': telefone,
        'email': email,
        'cidade': cidade,
        'tipoAnimal': tipoAnimal,
        'observacoes': observacoes,
      };
}