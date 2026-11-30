import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/animal.dart';
import '../../models/candidatura.dart';
import '../../services/candidatura_service.dart';

class CandidaturaFormScreen extends StatefulWidget {
  final Animal animal;

  const CandidaturaFormScreen({super.key, required this.animal});

  @override
  State<CandidaturaFormScreen> createState() => _CandidaturaFormScreenState();
}

class _CandidaturaFormScreenState extends State<CandidaturaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = CandidaturaService();

  final _nomeCtrl = TextEditingController();
  final _telefoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _mensagemCtrl = TextEditingController();

  bool _enviando = false;

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _telefoneCtrl.dispose();
    _emailCtrl.dispose();
    _mensagemCtrl.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _enviando = true;
    });

    try {
      await _service.enviar(Candidatura(
        animalId: widget.animal.id,
        animalNome: widget.animal.nome,
        nome: _nomeCtrl.text.trim(),
        telefone: _telefoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        mensagem: _mensagemCtrl.text.trim(),
      ));
      if (!mounted) return;
      Navigator.pop(context, true); // true = enviado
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

    return Scaffold(
      appBar: AppBar(title: Text('Adotar ${widget.animal.nome}')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Conte um pouco sobre você',
                style: tema.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'A ONG vai entrar em contato para conversar sobre a adoção '
                'de ${widget.animal.nome}.',
              ),
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nomeCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Nome completo'),
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().length < 3)
                          ? 'Informe seu nome'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _telefoneCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Telefone / WhatsApp'),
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
                      controller: _mensagemCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Mensagem (opcional)',
                        helperText: 'Ex.: moro em casa, já tenho outros pets...',
                        alignLabelWithHint: true,
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _enviando ? null : _enviar,
                      child: _enviando
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Enviar candidatura'),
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