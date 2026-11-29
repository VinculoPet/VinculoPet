import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/noticia.dart';

class NoticiaService {
  final _col = FirebaseFirestore.instance.collection('noticias');

  Stream<List<Noticia>> observar() => _col
      .orderBy('data', descending: true)
      .snapshots()
      .map(
        (snap) =>
            snap.docs.map((d) => Noticia.fromMap(d.id, d.data())).toList(),
      );

  Future<List<Noticia>> listar() async {
    final snap = await _col.orderBy('data', descending: true).get();
    return snap.docs.map((d) => Noticia.fromMap(d.id, d.data())).toList();
  }

  Future<void> adicionar(Noticia n) => _col.add(n.toMap());
  Future<void> atualizar(Noticia n) => _col.doc(n.id).update(n.toMap());
  Future<void> remover(String id) => _col.doc(id).delete();
}
