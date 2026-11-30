import 'package:flutter/material.dart';

import 'screens/public/adocao_screen.dart';
import 'screens/public/lar_temporario_screen.dart';
import 'screens/public/doacao_screen.dart';
import 'screens/public/noticias_screen.dart';
import 'screens/public/contato_screen.dart';

import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'screens/admin/admin_gate.dart';

import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Vínculo Pet',
      theme: AppTheme.light,
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _indice = 0;

  final _telas = const [
    AdocaoScreen(),
    LarTemporarioScreen(),
    DoacaoScreen(),
    NoticiasScreen(),
    ContatoScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.laranja,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.pets, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            const Text('Vinculo Pet'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            tooltip: 'Área do administrador',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminGate()),
              );
            },
          ),
        ],
      ),
      body: _telas[_indice],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (i) => setState(() => _indice = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.pets), label: 'Adotar'),
          NavigationDestination(icon: Icon(Icons.home), label: 'Lar Temp.'),
          NavigationDestination(icon: Icon(Icons.favorite), label: 'Doações'),
          NavigationDestination(icon: Icon(Icons.newspaper), label: 'Notícias'),
          NavigationDestination(icon: Icon(Icons.phone), label: 'Contato'),
        ],
      ),
    );
  }
}
