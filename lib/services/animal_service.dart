import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/animal.dart';

class AnimalService {
  final _col = FirebaseFirestore.instance.collection('animais');

  Stream<List<Animal>> observar() => _col.snapshots().map(
      (snap) =>
          snap.docs.map((d) => Animal.fromMap(d.id, d.data())).toList(),
    );

  Future<List<Animal>> listar() async {
    final snap = await _col.get();
    return snap.docs.map((d) => Animal.fromMap(d.id, d.data())).toList();
  }

  Future<void> adicionar(Animal a) => _col.add(a.toMap());
  Future<void> atualizar(Animal a) => _col.doc(a.id).update(a.toMap());
  Future<void> remover(String id) => _col.doc(id).delete();
}