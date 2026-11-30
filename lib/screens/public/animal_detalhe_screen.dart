import 'package:flutter/material.dart';
import '../../models/animal.dart';
import '../../theme/app_theme.dart';

class AnimalDetalheScreen extends StatelessWidget {
  final Animal animal;

  const AnimalDetalheScreen({super.key, required this.animal});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(animal.nome)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Image.network(
                    animal.fotoUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.verdeClaro,
                      child: const Center(
                        child: Icon(Icons.pets,
                            size: 64, color: AppColors.verde),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                animal.nome,
                style: tema.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  Chip(label: Text(animal.especie)),
                  Chip(
                    label: Text(
                      '${animal.idadeAnos} '
                      '${animal.idadeAnos == 1 ? 'ano' : 'anos'}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Sobre ${animal.nome}',
                style: tema.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(animal.descricao, style: tema.textTheme.bodyLarge),
              const SizedBox(height: 24),
              FilledButton.icon(
                icon: const Icon(Icons.favorite),
                label: const Text('Quero adotar'),
                onPressed: () => _querAdotar(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _querAdotar(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Adotar ${animal.nome}'),
        content: const Text(
          'Que bom que você se interessou! Entre em contato com a ONG '
          'para conversar sobre o processo de adoção responsável.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }
}