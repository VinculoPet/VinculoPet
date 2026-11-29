import '../models/inscricao_lar.dart';

class InscricaoService {
  // Por enquanto só simula o envio. No firebase-setup,
  // isto vira: FirebaseFirestore.instance.collection('inscricoes').add(i.toMap())
  Future<void> enviar(InscricaoLar inscricao) async {
    await Future.delayed(const Duration(seconds: 1));
  }
}