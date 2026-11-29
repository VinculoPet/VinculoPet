import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/inscricao_lar.dart';
import '../../services/inscricao_service.dart';

class AdminInscricoesScreen extends StatefulWidget {
  const AdminInscricoesScreen({super.key});

  @override
  State<AdminInscricoesScreen> createState() => _AdminInscricoesScreenState();
}

class _AdminInscricoesScreenState extends State<AdminInscricoesScreen> {
  final _service = InscricaoService();
  late final Stream<List<InscricaoLar>> _inscricoes$;

  @override
  void initState() {
    super.initState();
    _inscricoes$ = _service.observar();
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

  Future<void> _confirmarRemocao(InscricaoLar i) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remover inscrição?'),
        content: Text('A inscrição de ${i.nome} será removida permanentemente.'),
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
      await _service.remover(i.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inscrição removida.')),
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
      appBar: AppBar(title: const Text('Inscrições de lar temporário')),
      body: StreamBuilder<List<InscricaoLar>>(
        stream: _inscricoes$,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Erro ao carregar inscrições.'));
          }

          final inscricoes = snapshot.data ?? [];
          if (inscricoes.isEmpty) {
            return const Center(child: Text('Nenhuma inscrição recebida.'));
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: inscricoes.length,
                itemBuilder: (_, index) {
                  final i = inscricoes[index];
                  return Card(
                    child: ExpansionTile(
                      leading: const Icon(Icons.home),
                      title: Text(i.nome),
                      subtitle: Text(
                        '${i.cidade} • ${i.tipoAnimal} • ${_formatarData(i.criadoEm)}',
                      ),
                      childrenPadding:
                          const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _linha(Icons.phone, i.telefone,
                            onCopiar: () =>
                                _copiar(i.telefone, 'Telefone copiado!')),
                        _linha(Icons.email, i.email,
                            onCopiar: () =>
                                _copiar(i.email, 'E-mail copiado!')),
                        _linha(Icons.location_city, i.cidade),
                        _linha(Icons.pets, 'Pode acolher: ${i.tipoAnimal}'),
                        if (i.observacoes.isNotEmpty)
                          _linha(Icons.notes, i.observacoes),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            icon: const Icon(Icons.delete),
                            label: const Text('Remover'),
                            onPressed: () => _confirmarRemocao(i),
                          ),
                        ),
                      ],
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