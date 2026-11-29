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
}