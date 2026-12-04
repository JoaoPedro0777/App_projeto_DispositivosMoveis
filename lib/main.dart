import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'viewmodels/avaliacao_viewmodel.dart';
import 'viewmodels/comentario_viewmodel.dart';
import 'viewmodels/conquista_viewmodel.dart';
import 'viewmodels/dlc_viewmodel.dart';
import 'viewmodels/estudio_viewmodel.dart';
import 'viewmodels/favorito_viewmodel.dart';
import 'viewmodels/jogo_viewmodel.dart';
import 'viewmodels/plataforma_viewmodel.dart';
import 'viewmodels/publisher_viewmodel.dart';
import 'viewmodels/usuario_viewmodel.dart';
import 'views/home_page.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => JogoViewModel()),
        ChangeNotifierProvider(create: (_) => PlataformaViewModel()),
        ChangeNotifierProvider(create: (_) => EstudioViewModel()),
        ChangeNotifierProvider(create: (_) => PublisherViewModel()),
        ChangeNotifierProvider(create: (_) => AvaliacaoViewModel()),
        ChangeNotifierProvider(create: (_) => ComentarioViewModel()),
        ChangeNotifierProvider(create: (_) => ConquistaViewModel()),
        ChangeNotifierProvider(create: (_) => DlcViewModel()),
        ChangeNotifierProvider(create: (_) => FavoritoViewModel()),
        ChangeNotifierProvider(create: (_) => UsuarioViewModel()),
      ],
      child: const GamerCatalogApp(),
    ),
  );
}

class GamerCatalogApp extends StatelessWidget {
  const GamerCatalogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GamerCatalog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}