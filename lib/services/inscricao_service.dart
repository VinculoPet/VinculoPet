import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/inscricao_lar.dart';

class InscricaoService {
  final _col = FirebaseFirestore.instance.collection('inscricoes');

  Future<void> enviar(InscricaoLar i) => _col.add({
        ...i.toMap(),
        'criadoEm': FieldValue.serverTimestamp(),
      });
}