import '../models/noticia.dart';

class NoticiaService {
  final List<Noticia> _noticias = [
    Noticia(
      id: '1',
      titulo: 'Feira de adoção neste sábado',
      resumo: 'Venha conhecer os animais que procuram uma família.',
      conteudo: 'Teremos cães e gatos de todas as idades na praça central, '
          'das 9h às 16h. Leve um documento com foto. A equipe da ONG '
          'vai orientar todo o processo de adoção responsável.',
      tipo: 'Adoção',
      data: DateTime(2026, 11, 28),
    ),
    Noticia(
      id: '2',
      titulo: 'Mutirão de castração gratuita',
      resumo: 'Vagas limitadas para cães e gatos. Inscreva-se.',
      conteudo: 'A castração ajuda a controlar a população de animais de rua '
          'e traz benefícios à saúde dos pets. As vagas são limitadas e '
          'preenchidas por ordem de inscrição.',
      tipo: 'Castração',
      data: DateTime(2026, 11, 20),
    ),
    Noticia(
      id: '3',
      titulo: 'Bazar beneficente da ONG',
      resumo: 'Roupas, livros e utensílios com renda revertida aos animais.',
      conteudo: 'Toda a renda do bazar será usada na compra de ração e '
          'medicamentos. Aceitamos doações de itens em bom estado.',
      tipo: 'Evento',
      data: DateTime(2026, 11, 10),
    ),
  ];

  Future<List<Noticia>> listar() async {
    final copia = List<Noticia>.from(_noticias);
    copia.sort((a, b) => b.data.compareTo(a.data)); // mais recentes primeiro
    return copia;
  }
}