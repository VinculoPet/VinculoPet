import 'package:cloud_firestore/cloud_firestore.dart';

class Noticia {
  final String id;
  final String titulo;
  final String resumo;
  final String conteudo;
  final String tipo; // 'Adoção', 'Castração', 'Evento' ou 'Aviso'
  final DateTime data;

  const Noticia({
    required this.id,
    required this.titulo,
    required this.resumo,
    required this.conteudo,
    required this.tipo,
    required this.data,
  });

  factory Noticia.fromMap(String id, Map<String, dynamic> map) => Noticia(
    id: id,
    titulo: map['titulo'] ?? '',
    resumo: map['resumo'] ?? '',
    conteudo: map['conteudo'] ?? '',
    tipo: map['tipo'] ?? 'Aviso',
    data: (map['data'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'titulo': titulo,
    'resumo': resumo,
    'conteudo': conteudo,
    'tipo': tipo,
    'data': Timestamp.fromDate(data),
  };
}
