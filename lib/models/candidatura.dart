import 'package:cloud_firestore/cloud_firestore.dart';

class Candidatura {
  final String id;
  final String animalId;
  final String animalNome;
  final String nome;
  final String telefone;
  final String email;
  final String mensagem;
  final DateTime? criadoEm;

  const Candidatura({
    this.id = '',
    required this.animalId,
    required this.animalNome,
    required this.nome,
    required this.telefone,
    required this.email,
    this.mensagem = '',
    this.criadoEm,
  });

  factory Candidatura.fromMap(String id, Map<String, dynamic> map) =>
      Candidatura(
        id: id,
        animalId: map['animalId'] ?? '',
        animalNome: map['animalNome'] ?? '',
        nome: map['nome'] ?? '',
        telefone: map['telefone'] ?? '',
        email: map['email'] ?? '',
        mensagem: map['mensagem'] ?? '',
        criadoEm: (map['criadoEm'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toMap() => {
        'animalId': animalId,
        'animalNome': animalNome,
        'nome': nome,
        'telefone': telefone,
        'email': email,
        'mensagem': mensagem,
      };
}