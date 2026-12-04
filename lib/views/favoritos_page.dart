import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/favorito.dart';
import '../viewmodels/favorito_viewmodel.dart';
import '../viewmodels/jogo_viewmodel.dart';
import '../viewmodels/usuario_viewmodel.dart';

class FavoritosPage extends StatefulWidget {
  const FavoritosPage({super.key});

  @override
  State<FavoritosPage> createState() => _FavoritosPageState();
}

class _FavoritosPageState extends State<FavoritosPage> {
  int? _filtroUsuarioId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FavoritoViewModel>().carregar(limparFiltroUsuario: true);
      context.read<JogoViewModel>().carregar(size: 100);
      context.read<UsuarioViewModel>().carregar(size: 100);
    });
  }

  Future<void> _abrirFormulario() async {
    final jogos = context.read<JogoViewModel>().items;
    final usuarios = context.read<UsuarioViewModel>().items;

    if (jogos.isEmpty || usuarios.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cadastre ao menos um Jogo e um Usuário para favoritar.'),
        ),
      );
      return;
    }

    int? usuarioId = _filtroUsuarioId ?? usuarios.first.id;
    int? jogoId = jogos.first.id;

    final salvou = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: const Text('Adicionar Favorito'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                value: usuarioId,
                decoration: const InputDecoration(labelText: 'Usuário *'),
                items: usuarios
                    .map((u) => DropdownMenuItem(value: u.id, child: Text(u.nome)))
                    .toList(),
                onChanged: (v) => setStateDialog(() => usuarioId = v),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: jogoId,
                decoration: const InputDecoration(labelText: 'Jogo *'),
                items: jogos
                    .map((j) => DropdownMenuItem(value: j.id, child: Text(j.nome)))
                    .toList(),
                onChanged: (v) => setStateDialog(() => jogoId = v),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () async {
                if (usuarioId == null || jogoId == null) return;
                final ok = await context.read<FavoritoViewModel>().criar(
                      usuarioId: usuarioId!,
                      jogoId: jogoId!,
                    );
                if (ctx.mounted) Navigator.pop(ctx, ok);
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );

    if (!mounted) return;
    if (salvou == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jogo adicionado aos favoritos!')),
      );
    }
  }

  Future<void> _confirmarExclusao(Favorito item) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remover Favorito'),
        content: Text('Remover "${item.nomeJogo ?? 'este jogo'}" dos favoritos?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Não')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sim')),
        ],
      ),
    );

    if (confirmar == true && mounted && item.idFavorito != null) {
      final ok = await context.read<FavoritoViewModel>().deletar(item.idFavorito!);
      if (mounted && ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Favorito removido.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FavoritoViewModel>();
    final usuarios = context.watch<UsuarioViewModel>().items;

    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormulario,
        icon: const Icon(Icons.favorite),
        label: const Text('Favoritar'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<int?>(
              value: _filtroUsuarioId,
              decoration: const InputDecoration(
                labelText: 'Filtrar por usuário',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<int?>(value: null, child: Text('Todos os usuários')),
                ...usuarios.map(
                  (u) => DropdownMenuItem<int?>(value: u.id, child: Text(u.nome)),
                ),
              ],
              onChanged: (value) {
                setState(() => _filtroUsuarioId = value);
                if (value == null) {
                  vm.carregar(limparFiltroUsuario: true, page: 0);
                } else {
                  vm.carregar(usuarioId: value, page: 0);
                }
              },
            ),
            const SizedBox(height: 12),
            if (vm.errorMessage != null)
              MaterialBanner(
                content: Text(vm.errorMessage!),
                actions: [TextButton(onPressed: vm.limparErro, child: const Text('Fechar'))],
              ),
            Expanded(
              child: vm.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : vm.items.isEmpty
                      ? const Center(child: Text('Nenhum favorito encontrado.'))
                      : ListView.separated(
                          itemCount: vm.items.length,
                          separatorBuilder: (_, __) => const Divider(),
                          itemBuilder: (context, index) {
                            final item = vm.items[index];
                            return ListTile(
                              leading: const Icon(Icons.favorite, color: Colors.red),
                              title: Text(item.nomeJogo ?? 'Jogo #${item.jogoId ?? ''}'),
                              subtitle: Text('Usuário: ${item.nomeUsuario ?? '-'}'),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _confirmarExclusao(item),
                              ),
                            );
                          },
                        ),
            ),
            if (vm.totalPages > 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: vm.currentPage > 0
                        ? () => vm.carregar(page: vm.currentPage - 1)
                        : null,
                  ),
                  Text('Página ${vm.currentPage + 1} de ${vm.totalPages}'),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: vm.currentPage + 1 < vm.totalPages
                        ? () => vm.carregar(page: vm.currentPage + 1)
                        : null,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}