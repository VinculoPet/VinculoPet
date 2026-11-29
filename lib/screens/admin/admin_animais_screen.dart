import 'package:flutter/material.dart';

import '../../models/animal.dart';
import '../../services/animal_service.dart';
import 'animal_form_screen.dart';

class AdminAnimaisScreen extends StatefulWidget {
  const AdminAnimaisScreen({super.key});

  @override
  State<AdminAnimaisScreen> createState() => _AdminAnimaisScreenState();
}

class _AdminAnimaisScreenState extends State<AdminAnimaisScreen> {
  final _service = AnimalService();
  late Future<List<Animal>> _futuroAnimais;

  @override
  void initState() {
    super.initState();
    _futuroAnimais = _service.listar();
  }

  void _recarregar() {
    setState(() {
      _futuroAnimais = _service.listar();
    });
  }

  Future<void> _abrirFormulario([Animal? animal]) async {
    final alterou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AnimalFormScreen(animal: animal)),
    );
    if (alterou == true) _recarregar();
  }

  Future<void> _confirmarRemocao(Animal animal) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remover animal?'),
        content: Text('${animal.nome} será removido permanentemente.'),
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
      await _service.remover(animal.id);
      if (!mounted) return;
      _recarregar();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${animal.nome} removido.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erro ao remover: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gerenciar animais')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Novo animal'),
      ),
      body: FutureBuilder<List<Animal>>(
        future: _futuroAnimais,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Erro ao carregar animais.'));
          }

          final animais = snapshot.data ?? [];
          if (animais.isEmpty) {
            return const Center(child: Text('Nenhum animal cadastrado.'));
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: animais.length,
                itemBuilder: (_, i) {
                  final a = animais[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 56,
                          height: 56,
                          child: Image.network(
                            a.fotoUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.pets),
                          ),
                        ),
                      ),
                      title: Text(a.nome),
                      subtitle: Text(
                        '${a.especie} • ${a.idadeAnos} '
                        '${a.idadeAnos == 1 ? 'ano' : 'anos'}'
                        '${a.adotado ? ' • Adotado' : ''}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            tooltip: 'Editar',
                            onPressed: () => _abrirFormulario(a),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            tooltip: 'Remover',
                            onPressed: () => _confirmarRemocao(a),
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
