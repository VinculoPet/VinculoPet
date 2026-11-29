import '../models/animal.dart';

class AnimalService {
  final List<Animal> _animais = [
    const Animal(
      id: '1',
      nome: 'Rex',
      especie: 'Cachorro',
      idadeAnos: 2,
      descricao: 'Dócil e brincalhão.',
      fotoUrl: 'https://placedog.net/400/300?id=1',
    ),
    const Animal(
      id: '2',
      nome: 'Mia',
      especie: 'Gato',
      idadeAnos: 1,
      descricao: 'Calma e carinhosa.',
      fotoUrl: 'https://placekitten.com/400/300',
    ),
  ];

  Future<List<Animal>> listar() async => List.unmodifiable(_animais);
}