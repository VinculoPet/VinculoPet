import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/animal.dart';
import '../../services/animal_service.dart';

class AnimalFormScreen extends StatefulWidget {
  final Animal? animal; // null = novo animal

  const AnimalFormScreen({super.key, this.animal});

  @override
  State<AnimalFormScreen> createState() => _AnimalFormScreenState();
}

class _AnimalFormScreenState extends State<AnimalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = AnimalService();

  late final TextEditingController _nomeCtrl;
  late final TextEditingController _idadeCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _fotoCtrl;
  late final TextEditingController _cidadeCtrl;
  late String _especie;
  late bool _adotado;
  bool _salvando = false;

  bool get _editando => widget.animal != null;

  @override
  void initState() {
    super.initState();
    final a = widget.animal;
    _nomeCtrl = TextEditingController(text: a?.nome ?? '');
    _idadeCtrl = TextEditingController(text: a?.idadeAnos.toString() ?? '');
    _descCtrl = TextEditingController(text: a?.descricao ?? '');
    _fotoCtrl = TextEditingController(text: a?.fotoUrl ?? '');
    _cidadeCtrl = TextEditingController(text: a?.cidade ?? '');
    _especie = a?.especie ?? 'Cachorro';
    _adotado = a?.adotado ?? false;
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _idadeCtrl.dispose();
    _descCtrl.dispose();
    _fotoCtrl.dispose();
    _cidadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _salvando = true);

    final animal = Animal(
      id: widget.animal?.id ?? '',
      nome: _nomeCtrl.text.trim(),
      especie: _especie,
      idadeAnos: int.parse(_idadeCtrl.text.trim()),
      descricao: _descCtrl.text.trim(),
      fotoUrl: _fotoCtrl.text.trim(),
      cidade: _cidadeCtrl.text.trim(),
      adotado: _adotado,
    );

    try {
      if (_editando) {
        await _service.atualizar(animal);
      } else {
        await _service.adicionar(animal);
      }
      if (!mounted) return;
      Navigator.pop(context, true); // true = houve alteração
    } catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erro ao salvar: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar animal' : 'Novo animal')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nomeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nome',
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Informe o nome'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _especie,
                      decoration: const InputDecoration(
                        labelText: 'Espécie',
                        border: OutlineInputBorder(),
                      ),
                      items: const ['Cachorro', 'Gato']
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _especie = v!),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _idadeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Idade (anos)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textInputAction: TextInputAction.next,
                      validator: (v) {
                        final n = int.tryParse(v?.trim() ?? '');
                        if (n == null) return 'Informe a idade';
                        if (n > 30) return 'Idade inválida';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _cidadeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Localização',
                        helperText: 'Ex.: São Paulo, SP',
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Informe a localização'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Descrição',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                      validator: (v) => (v == null || v.trim().length < 5)
                          ? 'Descreva o animal (mínimo 5 caracteres)'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _fotoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'URL da foto',
                        helperText: 'Link direto para a imagem (https://...)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.url,
                      validator: (v) {
                        final url = v?.trim() ?? '';
                        final valida =
                            Uri.tryParse(url)?.hasAbsolutePath == true &&
                            url.startsWith('http');
                        return valida ? null : 'Informe uma URL válida';
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Já foi adotado'),
                      subtitle: const Text(
                        'Animais adotados somem da lista pública',
                      ),
                      value: _adotado,
                      onChanged: (v) => setState(() => _adotado = v),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _salvando ? null : _salvar,
                        child: _salvando
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                _editando ? 'Salvar alterações' : 'Cadastrar',
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
