import 'package:flutter/material.dart';

import '../../services/auth_service.dart';

import 'admin_animais_screen.dart';
import 'admin_noticias_screen.dart';
import 'admin_inscricoes_screen.dart';
import 'admin_candidaturas_screen.dart';
import 'admin_mensagens_screen.dart';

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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.pets),
              title: const Text('Gerenciar animais'),
              subtitle: const Text('Cadastrar, editar e remover'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminAnimaisScreen()),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.newspaper),
              title: const Text('Gerenciar notícias'),
              subtitle: const Text('Publicar, editar e remover'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminNoticiasScreen()),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Inscrições de lar temporário'),
              subtitle: const Text('Ver e remover inscrições recebidas'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminInscricoesScreen(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Candidaturas de adoção'),
              subtitle: const Text('Pessoas interessadas em adotar'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminCandidaturasScreen(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.mail),
              title: const Text('Mensagens recebidas'),
              subtitle: const Text('Dúvidas enviadas pela aba Contato'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminMensagensScreen()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
