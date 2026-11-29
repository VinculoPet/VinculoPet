import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/inscricao_lar.dart';

class InscricaoService {
  final _col = FirebaseFirestore.instance.collection('inscricoes');

  Future<void> enviar(InscricaoLar i) => _col.add({
        ...i.toMap(),
        'criadoEm': FieldValue.serverTimestamp(),
      });

  Stream<List<InscricaoLar>> observar() =>
      _col.orderBy('criadoEm', descending: true).snapshots().map(
            (snap) => snap.docs
                .map((d) => InscricaoLar.fromMap(d.id, d.data()))
                .toList(),
          );

  Future<void> remover(String id) => _col.doc(id).delete();
}