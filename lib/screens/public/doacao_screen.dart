import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/inscricao_lar.dart';
import '../../services/inscricao_service.dart';

class DoacaoScreen extends StatefulWidget {
  const DoacaoScreen({super.key});

  @override
  State<DoacaoScreen> createState() => _DoacaoScreenState();
}

class _DoacaoScreenState extends State<DoacaoScreen> {
  static const _chavePix = 'contato@suaong.org.br'; // troque pela chave real

  final _formKey = GlobalKey<FormState>();
  final _service = InscricaoService();

  final _nomeCtrl = TextEditingController();
  final _telefoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _cidadeCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();

  String _tipoAnimal = 'Qualquer';
  bool _enviando = false;

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _telefoneCtrl.dispose();
    _emailCtrl.dispose();
    _cidadeCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  Future<void> _copiarPix() async {
    await Clipboard.setData(const ClipboardData(text: _chavePix));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Chave PIX copiada!')),
    );
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _enviando = true);
    await _service.enviar(InscricaoLar(
      nome: _nomeCtrl.text.trim(),
      telefone: _telefoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      cidade: _cidadeCtrl.text.trim(),
      tipoAnimal: _tipoAnimal,
      observacoes: _obsCtrl.text.trim(),
    ));
    if (!mounted) return;

    setState(() => _enviando = false);
    _formKey.currentState!.reset();
    _nomeCtrl.clear();
    _telefoneCtrl.clear();
    _emailCtrl.clear();
    _cidadeCtrl.clear();
    _obsCtrl.clear();
    setState(() => _tipoAnimal = 'Qualquer');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Inscrição enviada! Entraremos em contato.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ---- Doações ----
            Text('Faça uma doação', style: tema.textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text(
              'Sua ajuda custeia ração, vacinas, castrações e tratamentos '
              'dos animais resgatados.',
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.pix),
                title: const Text('Chave PIX'),
                subtitle: const Text(_chavePix),
                trailing: IconButton(
                  icon: const Icon(Icons.copy),
                  tooltip: 'Copiar',
                  onPressed: _copiarPix,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // ---- Lar temporário ----
            Text('Seja um lar temporário', style: tema.textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text(
              'Acolha um animal por um período até ele encontrar uma família. '
              'A ONG ajuda com ração e cuidados veterinários.',
            ),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nomeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nome completo',
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.next,
                    validator: (v) => (v == null || v.trim().length < 3)
                        ? 'Informe seu nome'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _telefoneCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Telefone / WhatsApp',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      final digitos = v?.trim() ?? '';
                      return (digitos.length < 10 || digitos.length > 11)
                          ? 'Informe DDD + número'
                          : null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailCtrl,
                    decoration: const InputDecoration(
                      labelText: 'E-mail',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      final email = v?.trim() ?? '';
                      final valido =
                          RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
                      return valido ? null : 'E-mail inválido';
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _cidadeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Cidade',
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.next,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Informe sua cidade'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _tipoAnimal,
                    decoration: const InputDecoration(
                      labelText: 'Qual animal pode acolher?',
                      border: OutlineInputBorder(),
                    ),
                    items: const ['Qualquer', 'Cachorro', 'Gato']
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (v) => setState(() => _tipoAnimal = v!),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _obsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Observações (opcional)',
                      helperText: 'Ex.: tenho quintal, já tenho outros pets...',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _enviando ? null : _enviar,
                      child: _enviando
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Enviar inscrição'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}