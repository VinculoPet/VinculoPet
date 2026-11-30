import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/mensagem.dart';

class MensagemService {
  final _col = FirebaseFirestore.instance.collection('mensagens');

  Future<void> enviar(Mensagem m) => _col.add({
        ...m.toMap(),
        'criadoEm': FieldValue.serverTimestamp(),
      });

  Stream<List<Mensagem>> observar() =>
      _col.orderBy('criadoEm', descending: true).snapshots().map(
            (snap) =>
                snap.docs.map((d) => Mensagem.fromMap(d.id, d.data())).toList(),
          );

  Future<void> remover(String id) => _col.doc(id).delete();
}