import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/mensagem.dart';
import '../../services/mensagem_service.dart';
import '../../theme/app_theme.dart';

class ContatoScreen extends StatefulWidget {
  const ContatoScreen({super.key});

  @override
  State<ContatoScreen> createState() => _ContatoScreenState();
}

class _ContatoScreenState extends State<ContatoScreen> {
  static const _contatos = [
    (icone: Icons.phone, rotulo: 'Telefone', valor: '(11) 95884 - 7824'),
    (icone: Icons.email, rotulo: 'E-mail', valor: 'vinculoPet@gmail.com'),
    (icone: Icons.camera_alt, rotulo: 'Instagram', valor: '@VinculoPet'),
    (
      icone: Icons.location_on,
      rotulo: 'Endereço',
      valor: 'Av. da Liberdade, 899 - Liberdade, São Paulo - SP, 01503-001'
    ),
  ];

  final _formKey = GlobalKey<FormState>();
  final _service = MensagemService();
  final _nomeCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _textoCtrl = TextEditingController();
  bool _enviando = false;

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _emailCtrl.dispose();
    _textoCtrl.dispose();
    super.dispose();
  }

  Future<void> _copiar(String texto) async {
    await Clipboard.setData(ClipboardData(text: texto));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copiado!')),
    );
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _enviando = true;
    });

    try {
      await _service.enviar(Mensagem(
        nome: _nomeCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        texto: _textoCtrl.text.trim(),
      ));
      if (!mounted) return;
      _formKey.currentState!.reset();
      _nomeCtrl.clear();
      _emailCtrl.clear();
      _textoCtrl.clear();
      setState(() {
        _enviando = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mensagem enviada! Obrigado.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _enviando = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao enviar: $e')),
      );
    }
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
            Text(
              'Fale Conosco',
              style: tema.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text('Estamos aqui para tirar dúvidas e ajudar.'),
            const SizedBox(height: 16),

            for (final c in _contatos) ...[
              Card(
                child: ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.verdeClaro,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(c.icone, color: AppColors.verde),
                  ),
                  title: Text(c.rotulo, style: tema.textTheme.bodySmall),
                  subtitle: Text(
                    c.valor,
                    style: tema.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy, size: 20),
                    tooltip: 'Copiar',
                    onPressed: () => _copiar(c.valor),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.verdeClaro,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.access_time, color: AppColors.verde),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Seg-Sex: 9h-18h | Sáb: 9h-13h',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'Envie uma Mensagem',
              style: tema.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nomeCtrl,
                    decoration: const InputDecoration(labelText: 'Nome'),
                    textInputAction: TextInputAction.next,
                    validator: (v) => (v == null || v.trim().length < 3)
                        ? 'Informe seu nome'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailCtrl,
                    decoration: const InputDecoration(labelText: 'E-mail'),
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      final email = v?.trim() ?? '';
                      final valido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(email);
                      return valido ? null : 'E-mail inválido';
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _textoCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Mensagem',
                      alignLabelWithHint: true,
                    ),
                    maxLines: 4,
                    validator: (v) => (v == null || v.trim().length < 5)
                        ? 'Escreva sua mensagem (mínimo 5 caracteres)'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _enviando ? null : _enviar,
                    child: _enviando
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Enviar'),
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