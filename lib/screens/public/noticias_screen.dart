import 'package:flutter/material.dart';

import '../../models/noticia.dart';
import '../../services/noticia_service.dart';

import '../../theme/app_theme.dart';

class NoticiasScreen extends StatefulWidget {
  const NoticiasScreen({super.key});

  @override
  State<NoticiasScreen> createState() => _NoticiasScreenState();
}

class _NoticiasScreenState extends State<NoticiasScreen> {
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

  void _abrirDetalhe(Noticia n) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (context, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(20),
          children: [
            Text(n.titulo, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              '${n.tipo} • ${_formatarData(n.data)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Text(n.conteudo),
          ],
        ),
      ),
    );
  }

  Widget _imagem(String url, {double? altura}) {
    final placeholder = Container(
      height: altura,
      width: double.infinity,
      color: AppColors.verdeClaro,
      child: const Center(
        child: Icon(Icons.newspaper, size: 40, color: AppColors.verde),
      ),
    );

    if (url.isEmpty) return placeholder;

    return Image.network(
      url,
      height: altura,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => placeholder,
    );
  }

  Widget _cardDestaque(Noticia n) {
    final tema = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _abrirDetalhe(n),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _imagem(n.imagemUrl, altura: 180),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.laranja,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'DESTAQUE • ${n.tipo.toUpperCase()}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    n.titulo,
                    style: tema.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(n.resumo),
                  const SizedBox(height: 8),
                  Text(
                    'Ler mais >',
                    style: tema.textTheme.labelLarge?.copyWith(
                      color: AppColors.verde,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardItem(Noticia n) {
    final tema = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _abrirDetalhe(n),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: _imagem(n.imagemUrl, altura: 80),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${n.tipo} • ${_formatarData(n.data)}',
                      style: tema.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      n.titulo,
                      style: tema.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      n.resumo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tema.textTheme.bodySmall,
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

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Noticia>>(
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
          return const Center(child: Text('Nenhuma notícia por enquanto.'));
        }

        final tema = Theme.of(context);

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Notícias & Eventos',
                  style: tema.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Fique por dentro das novidades da nossa comunidade.',
                ),
                const SizedBox(height: 16),
                _cardDestaque(noticias.first),
                for (final n in noticias.skip(1)) ...[
                  const SizedBox(height: 12),
                  _cardItem(n),
                ],
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }
}
