import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';

class DoacaoScreen extends StatelessWidget {
  const DoacaoScreen({super.key});

  // Valores de exemplo: troque pelos reais da sua ONG.
  static const _chavesPix = [
    (tipo: 'CNPJ', valor: '12.345.678/0001-90'),
    (tipo: 'E-mail', valor: 'contato@suaong.org.br'),
  ];
  static const _arrecadado = 3200.0;
  static const _meta = 5000.0;

  static const _opcoes = [
    (
      icone: Icons.restaurant,
      titulo: 'Ração',
      valor: 'R\$ 25',
      descricao: 'Alimenta um de nossos cães ou gatos por 15 dias inteiros.',
    ),
    (
      icone: Icons.medical_services,
      titulo: 'Veterinário',
      valor: 'R\$ 50',
      descricao: 'Ajuda no custo de vacinas, consultas e medicamentos vitais.',
    ),
    (
      icone: Icons.shield,
      titulo: 'Resgate',
      valor: 'R\$ 100',
      descricao: 'Financia resgates de animais em situações extremas.',
    ),
  ];

  Future<void> _copiarPix(BuildContext context, String chave) async {
    await Clipboard.setData(ClipboardData(text: chave));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Chave PIX copiada!')));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final progresso = _arrecadado / _meta;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Ajude Nossos Peludos',
              style: tema.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Sua generosidade garante ração, cuidados médicos e carinho '
              'aos resgatados.',
            ),
            const SizedBox(height: 16),

            // Meta da campanha
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.verdeClaro,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Meta da Campanha',
                        style: tema.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${(progresso * 100).round()}% concluído',
                        style: tema.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.verde,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progresso,
                      minHeight: 10,
                      color: AppColors.verde,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Arrecadado: R\$ 3.200'),
                      Text(
                        'Meta: R\$ 5.000',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Opções de doação
            for (final o in _opcoes) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.verdeClaro,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(o.icone, color: AppColors.verde),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  o.titulo,
                                  style: tema.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  o.valor,
                                  style: tema.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.laranja,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(o.descricao, style: tema.textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            const SizedBox(height: 8),
            Text(
              'Outras Formas de Doar',
              style: tema.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),

            // PIX
            // PIX
            for (final c in _chavesPix) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CHAVE ${c.tipo.toUpperCase()} PIX',
                        style: tema.textTheme.labelSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        c.valor,
                        style: tema.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.tonalIcon(
                        onPressed: () => _copiarPix(context, c.valor),
                        icon: const Icon(Icons.copy),
                        label: const Text('Copiar Chave PIX'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.verdeClaro,
                          foregroundColor: AppColors.verde,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 12),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
