import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Painel do administrador'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            onPressed: () => AuthService().sair(),
          ),
        ],
      ),
      body: const Center(
        child: Text('Aqui entrarão o gerenciamento de animais e notícias.'),
      ),
    );
  }
}