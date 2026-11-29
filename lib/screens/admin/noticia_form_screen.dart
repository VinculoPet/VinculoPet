import 'package:flutter/material.dart';

import '../../models/noticia.dart';
import '../../services/noticia_service.dart';

class NoticiaFormScreen extends StatefulWidget {
  final Noticia? noticia; // null = nova notícia

  const NoticiaFormScreen({super.key, this.noticia});

  @override
  State<NoticiaFormScreen> createState() => _NoticiaFormScreenState();
}

class _NoticiaFormScreenState extends State<NoticiaFormScreen> {
  static const _tipos = ['Adoção', 'Castração', 'Evento', 'Aviso'];

  final _formKey = GlobalKey<FormState>();
  final _service = NoticiaService();

  late final TextEditingController _tituloCtrl;
  late final TextEditingController _resumoCtrl;
  late final TextEditingController _conteudoCtrl;
  late final TextEditingController _imagemCtrl;
  late String _tipo;
  late DateTime _data;
  bool _salvando = false;

  bool get _editando => widget.noticia != null;

  @override
  void initState() {
    super.initState();
    final n = widget.noticia;
    _tituloCtrl = TextEditingController(text: n?.titulo ?? '');
    _resumoCtrl = TextEditingController(text: n?.resumo ?? '');
    _conteudoCtrl = TextEditingController(text: n?.conteudo ?? '');
    _imagemCtrl = TextEditingController(text: n?.imagemUrl ?? '');
    _tipo = n?.tipo ?? _tipos.first;
    _data = n?.data ?? DateTime.now();
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _resumoCtrl.dispose();
    _conteudoCtrl.dispose();
    _imagemCtrl.dispose();
    super.dispose();
  }

  String _formatarData(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _escolherData() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (escolhida != null) {
      setState(() {
        _data = escolhida;
      });
    }
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _salvando = true;
    });

    final noticia = Noticia(
      id: widget.noticia?.id ?? '',
      titulo: _tituloCtrl.text.trim(),
      resumo: _resumoCtrl.text.trim(),
      conteudo: _conteudoCtrl.text.trim(),
      tipo: _tipo,
      data: _data,
      imagemUrl: _imagemCtrl.text.trim(),
    );

    try {
      if (_editando) {
        await _service.atualizar(noticia);
      } else {
        await _service.adicionar(noticia);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _salvando = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erro ao salvar: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar notícia' : 'Nova notícia'),
      ),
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
                      controller: _tituloCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Título',
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().length < 3)
                          ? 'Informe o título (mínimo 3 caracteres)'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _tipo,
                      decoration: const InputDecoration(
                        labelText: 'Tipo',
                        border: OutlineInputBorder(),
                      ),
                      items: _tipos
                          .map(
                            (t) => DropdownMenuItem(value: t, child: Text(t)),
                          )
                          .toList(),
                      onChanged: (v) {
                        setState(() {
                          _tipo = v!;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _escolherData,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Data',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(_formatarData(_data)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _resumoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Resumo',
                        helperText: 'Aparece na lista de notícias',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                      validator: (v) => (v == null || v.trim().length < 5)
                          ? 'Informe o resumo (mínimo 5 caracteres)'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _conteudoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Conteúdo completo',
                        helperText: 'Aparece ao abrir a notícia',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 6,
                      validator: (v) => (v == null || v.trim().length < 10)
                          ? 'Informe o conteúdo (mínimo 10 caracteres)'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _imagemCtrl,
                      decoration: const InputDecoration(
                        labelText: 'URL da imagem (opcional)',
                        helperText: 'Link direto para a imagem (https://...)',
                      ),
                      keyboardType: TextInputType.url,
                    ),
                    const SizedBox(height: 16),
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
                                _editando ? 'Salvar alterações' : 'Publicar',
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
