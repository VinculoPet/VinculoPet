import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/candidatura.dart';
import '../../services/candidatura_service.dart';

class AdminCandidaturasScreen extends StatefulWidget {
  const AdminCandidaturasScreen({super.key});

  @override
  State<AdminCandidaturasScreen> createState() =>
      _AdminCandidaturasScreenState();
}

class _AdminCandidaturasScreenState extends State<AdminCandidaturasScreen> {
  final _service = CandidaturaService();
  late final Stream<List<Candidatura>> _candidaturas$;

  @override
  void initState() {
    super.initState();
    _candidaturas$ = _service.observar();
  }

  String _formatarData(DateTime? d) {
    if (d == null) return 'Data não informada';
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  Future<void> _copiar(String texto, String mensagem) async {
    await Clipboard.setData(ClipboardData(text: texto));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  Future<void> _confirmarRemocao(Candidatura c) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remover candidatura?'),
        content: Text(
            'A candidatura de ${c.nome} para ${c.animalNome} será removida permanentemente.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;

    try {
      await _service.remover(c.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Candidatura removida.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao remover: $e')),
      );
    }
  }

  Widget _linha(IconData icone, String texto, {VoidCallback? onCopiar}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icone, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(texto)),
          if (onCopiar != null)
            IconButton(
              icon: const Icon(Icons.copy, size: 18),
              tooltip: 'Copiar',
              visualDensity: VisualDensity.compact,
              onPressed: onCopiar,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Candidaturas de adoção')),
      body: StreamBuilder<List<Candidatura>>(
        stream: _candidaturas$,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Erro ao carregar candidaturas.'));
          }

          final candidaturas = snapshot.data ?? [];
          if (candidaturas.isEmpty) {
            return const Center(child: Text('Nenhuma candidatura recebida.'));
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: candidaturas.length,
                itemBuilder: (_, index) {
                  final c = candidaturas[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ExpansionTile(
                        leading: const Icon(Icons.favorite),
                        title: Text('${c.nome} → ${c.animalNome}'),
                        subtitle: Text(_formatarData(c.criadoEm)),
                        childrenPadding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _linha(Icons.pets, 'Animal: ${c.animalNome}'),
                          _linha(Icons.phone, c.telefone,
                              onCopiar: () =>
                                  _copiar(c.telefone, 'Telefone copiado!')),
                          _linha(Icons.email, c.email,
                              onCopiar: () =>
                                  _copiar(c.email, 'E-mail copiado!')),
                          if (c.mensagem.isNotEmpty)
                            _linha(Icons.notes, c.mensagem),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              icon: const Icon(Icons.delete),
                              label: const Text('Remover'),
                              onPressed: () => _confirmarRemocao(c),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}