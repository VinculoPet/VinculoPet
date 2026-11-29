import 'package:flutter/material.dart';
import '../../models/animal.dart';
import '../../services/animal_service.dart';
import '../../widgets/animal_card.dart';

class AdocaoScreen extends StatefulWidget {
  const AdocaoScreen({super.key});

  @override
  State<AdocaoScreen> createState() => _AdocaoScreenState();
}

class _AdocaoScreenState extends State<AdocaoScreen> {
  final _service = AnimalService();
  late Future<List<Animal>> _futuroAnimais;
  String? _filtro; // null = todos

  @override
  void initState() {
    super.initState();
    _futuroAnimais = _service.listar();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 8,
            children: [
              for (final opcao in [null, 'Cachorro', 'Gato'])
                ChoiceChip(
                  label: Text(opcao ?? 'Todos'),
                  selected: _filtro == opcao,
                  onSelected: (_) => setState(() => _filtro = opcao),
                ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Animal>>(
            future: _futuroAnimais,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const Center(child: Text('Erro ao carregar animais.'));
              }

              final animais = (snapshot.data ?? [])
                  .where((a) => !a.adotado)
                  .where((a) => _filtro == null || a.especie == _filtro)
                  .toList();

              if (animais.isEmpty) {
                return const Center(child: Text('Nenhum animal encontrado.'));
              }

              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.8,
                ),
                itemCount: animais.length,
                itemBuilder: (_, i) => AnimalCard(animal: animais[i]),
              );
            },
          ),
        ),
      ],
    );
  }
}