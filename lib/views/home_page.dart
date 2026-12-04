import 'package:flutter/material.dart';

import 'avaliacoes_page.dart';
import 'comentarios_page.dart';
import 'conquistas_page.dart';
import 'dlcs_page.dart';
import 'estudios_page.dart';
import 'favoritos_page.dart';
import 'jogos_page.dart';
import 'plataformas_page.dart';
import 'publishers_page.dart';
import 'usuarios_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final modulos = <_ModuloItem>[
      _ModuloItem('Jogos', 'Catálogo completo de jogos', Icons.sports_esports, const JogosPage()),
      _ModuloItem('Plataformas', 'Consoles e sistemas', Icons.gamepad, const PlataformasPage()),
      _ModuloItem('Estúdios', 'Desenvolvedoras de jogos', Icons.business, const EstudiosPage()),
      _ModuloItem('Publishers', 'Publicadoras e distribuidoras', Icons.public, const PublishersPage()),
      _ModuloItem('Avaliações', 'Notas e críticas dos usuários', Icons.star, const AvaliacoesPage()),
      _ModuloItem('Comentários', 'Discussões da comunidade', Icons.comment, const ComentariosPage()),
      _ModuloItem('Conquistas', 'Troféus e conquistas por jogo', Icons.emoji_events, const ConquistasPage()),
      _ModuloItem('DLCs', 'Expansões e conteúdos extras', Icons.extension, const DlcsPage()),
      _ModuloItem('Favoritos', 'Jogos salvos pelos usuários', Icons.favorite, const FavoritosPage()),
      _ModuloItem('Usuários', 'Gerenciamento de contas', Icons.people, const UsuariosPage()),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('GamerCatalog'),
        centerTitle: true,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount = constraints.maxWidth >= 900
              ? 3
              : constraints.maxWidth >= 600
                  ? 2
                  : 1;

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: crossAxisCount == 1 ? 4.2 : 2.8,
            ),
            itemCount: modulos.length,
            itemBuilder: (context, index) {
              final item = modulos[index];
              return Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => item.page),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        CircleAvatar(
                          child: Icon(item.icon),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.titulo,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.subtitulo,
                                style: Theme.of(context).textTheme.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ModuloItem {
  final String titulo;
  final String subtitulo;
  final IconData icon;
  final Widget page;

  _ModuloItem(this.titulo, this.subtitulo, this.icon, this.page);
}