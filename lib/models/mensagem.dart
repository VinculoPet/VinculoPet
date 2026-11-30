import 'package:cloud_firestore/cloud_firestore.dart';

class Mensagem {
  final String id;
  final String nome;
  final String email;
  final String texto;
  final DateTime? criadoEm;

  const Mensagem({
    this.id = '',
    required this.nome,
    required this.email,
    required this.texto,
    this.criadoEm,
  });

  factory Mensagem.fromMap(String id, Map<String, dynamic> map) => Mensagem(
        id: id,
        nome: map['nome'] ?? '',
        email: map['email'] ?? '',
        texto: map['texto'] ?? '',
        criadoEm: (map['criadoEm'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toMap() => {
        'nome': nome,
        'email': email,
        'texto': texto,
      };
}