import 'package:flutter/material.dart';

import '../../models/animal.dart';
import '../../services/animal_service.dart';
import '../../widgets/animal_card.dart';

import '../../theme/app_theme.dart';
import 'animal_detalhe_screen.dart';

class AdocaoScreen extends StatefulWidget {
  const AdocaoScreen({super.key});

  @override
  State<AdocaoScreen> createState() => _AdocaoScreenState();
}

class _AdocaoScreenState extends State<AdocaoScreen> {
  final _service = AnimalService();
  late final Stream<List<Animal>> _animais$;
  String? _filtro; // null = todos
  String _busca = '';

  @override
  void initState() {
    super.initState();
    _animais$ = _service.observar();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Buscar novos amigos...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (texto) {
              setState(() {
                _busca = texto;
              });
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Wrap(
            spacing: 8,
            children: [
              for (final opcao in const [
                (valor: null, rotulo: 'Todos'),
                (valor: 'Cachorro', rotulo: 'Cães'),
                (valor: 'Gato', rotulo: 'Gatos'),
              ])
                ChoiceChip(
                  label: Text(opcao.rotulo),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: _filtro == opcao.valor
                        ? Colors.white
                        : AppColors.verdeEscuro,
                  ),
                  selected: _filtro == opcao.valor,
                  onSelected: (_) => setState(() => _filtro = opcao.valor),
                ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<List<Animal>>(
            stream: _animais$,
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
                  .where((a) {
                    final termo = _busca.trim().toLowerCase();
                    return a.nome.toLowerCase().contains(termo) ||
                        a.cidade.toLowerCase().contains(termo);
                  })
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
                itemBuilder: (_, i) => AnimalCard(
                  animal: animais[i],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AnimalDetalheScreen(animal: animais[i]),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
