import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/mensagem.dart';
import '../../services/mensagem_service.dart';

class AdminMensagensScreen extends StatefulWidget {
  const AdminMensagensScreen({super.key});

  @override
  State<AdminMensagensScreen> createState() => _AdminMensagensScreenState();
}

class _AdminMensagensScreenState extends State<AdminMensagensScreen> {
  final _service = MensagemService();
  late final Stream<List<Mensagem>> _mensagens$;

  @override
  void initState() {
    super.initState();
    _mensagens$ = _service.observar();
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

  Future<void> _confirmarRemocao(Mensagem m) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remover mensagem?'),
        content: Text('A mensagem de ${m.nome} será removida permanentemente.'),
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
      await _service.remover(m.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mensagem removida.')),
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
      appBar: AppBar(title: const Text('Mensagens recebidas')),
      body: StreamBuilder<List<Mensagem>>(
        stream: _mensagens$,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Erro ao carregar mensagens.'));
          }

          final mensagens = snapshot.data ?? [];
          if (mensagens.isEmpty) {
            return const Center(child: Text('Nenhuma mensagem recebida.'));
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: mensagens.length,
                itemBuilder: (_, index) {
                  final m = mensagens[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ExpansionTile(
                        leading: const Icon(Icons.mail),
                        title: Text(m.nome),
                        subtitle: Text(_formatarData(m.criadoEm)),
                        childrenPadding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _linha(Icons.email, m.email,
                              onCopiar: () =>
                                  _copiar(m.email, 'E-mail copiado!')),
                          _linha(Icons.notes, m.texto),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              icon: const Icon(Icons.delete),
                              label: const Text('Remover'),
                              onPressed: () => _confirmarRemocao(m),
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