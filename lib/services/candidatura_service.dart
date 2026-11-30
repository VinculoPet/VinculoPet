import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/candidatura.dart';

class CandidaturaService {
  final _col = FirebaseFirestore.instance.collection('candidaturas');

  Future<void> enviar(Candidatura c) => _col.add({
        ...c.toMap(),
        'criadoEm': FieldValue.serverTimestamp(),
      });

  Stream<List<Candidatura>> observar() =>
      _col.orderBy('criadoEm', descending: true).snapshots().map(
            (snap) => snap.docs
                .map((d) => Candidatura.fromMap(d.id, d.data()))
                .toList(),
          );

  Future<void> remover(String id) => _col.doc(id).delete();
}