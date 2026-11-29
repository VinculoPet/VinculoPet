import 'package:flutter/material.dart';
import '../../models/noticia.dart';
import '../../services/noticia_service.dart';
import 'noticia_form_screen.dart';

class AdminNoticiasScreen extends StatefulWidget {
  const AdminNoticiasScreen({super.key});

  @override
  State<AdminNoticiasScreen> createState() => _AdminNoticiasScreenState();
}

class _AdminNoticiasScreenState extends State<AdminNoticiasScreen> {
  final _service = NoticiaService();
  late final Stream<List<Noticia>> _noticias$;

  @override
  void initState() {
    super.initState();
    _noticias$ = _service.observar();
  }

  String _formatarData(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _abrirFormulario([Noticia? noticia]) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => NoticiaFormScreen(noticia: noticia)),
    );
  }

  Future<void> _confirmarRemocao(Noticia noticia) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remover notícia?'),
        content: Text('"${noticia.titulo}" será removida permanentemente.'),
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
      await _service.remover(noticia.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notícia removida.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao remover: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gerenciar notícias')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nova notícia'),
      ),
      body: StreamBuilder<List<Noticia>>(
        stream: _noticias$,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Erro ao carregar notícias.'));
          }

          final noticias = snapshot.data ?? [];
          if (noticias.isEmpty) {
            return const Center(child: Text('Nenhuma notícia cadastrada.'));
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: noticias.length,
                itemBuilder: (_, i) {
                  final n = noticias[i];
                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      title: Text(n.titulo),
                      subtitle: Text('${n.tipo} • ${_formatarData(n.data)}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            tooltip: 'Editar',
                            onPressed: () => _abrirFormulario(n),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            tooltip: 'Remover',
                            onPressed: () => _confirmarRemocao(n),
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