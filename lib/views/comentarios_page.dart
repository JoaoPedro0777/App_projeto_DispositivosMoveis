import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/comentario.dart';
import '../viewmodels/comentario_viewmodel.dart';
import '../viewmodels/jogo_viewmodel.dart';
import '../viewmodels/usuario_viewmodel.dart';

class ComentariosPage extends StatefulWidget {
  const ComentariosPage({super.key});

  @override
  State<ComentariosPage> createState() => _ComentariosPageState();
}

class _ComentariosPageState extends State<ComentariosPage> {
  final _buscaTextoCtrl = TextEditingController();
  int? _filtroJogoId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ComentarioViewModel>().carregar(limparFiltroJogo: true, texto: '');
      context.read<JogoViewModel>().carregar(size: 100);
      context.read<UsuarioViewModel>().carregar(size: 100);
    });
  }

  @override
  void dispose() {
    _buscaTextoCtrl.dispose();
    super.dispose();
  }

  Future<void> _abrirFormulario([Comentario? existente]) async {
    final jogos = context.read<JogoViewModel>().items;
    final usuarios = context.read<UsuarioViewModel>().items;

    if (jogos.isEmpty || usuarios.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cadastre ao menos um Jogo e um Usuário antes de comentar.'),
        ),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final textoCtrl = TextEditingController(text: existente?.texto ?? '');
    int? usuarioId = usuarios.first.id;
    int? jogoId = _filtroJogoId ?? jogos.first.id;

    final salvou = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: Text(existente == null ? 'Novo Comentário' : 'Editar Comentário'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: jogoId,
                    decoration: const InputDecoration(labelText: 'Jogo *'),
                    items: jogos
                        .map((j) => DropdownMenuItem(value: j.id, child: Text(j.nome)))
                        .toList(),
                    onChanged: (v) => setStateDialog(() => jogoId = v),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: usuarioId,
                    decoration: const InputDecoration(labelText: 'Usuário *'),
                    items: usuarios
                        .map((u) => DropdownMenuItem(value: u.id, child: Text(u.nome)))
                        .toList(),
                    onChanged: (v) => setStateDialog(() => usuarioId = v),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: textoCtrl,
                    decoration: const InputDecoration(labelText: 'Comentário (até 255 caracteres) *'),
                    maxLines: 3,
                    maxLength: 255,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Informe o comentário' : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                if (usuarioId == null || jogoId == null) return;

                final vm = context.read<ComentarioViewModel>();
                final dto = Comentario(texto: textoCtrl.text.trim());

                final ok = existente == null
                    ? await vm.criar(dto, usuarioId: usuarioId!, jogoId: jogoId!)
                    : await vm.atualizar(
                        existente.idComentario!,
                        dto,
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

    textoCtrl.dispose();

    if (!mounted) return;
    if (salvou == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Comentário salvo com sucesso!')),
      );
    }
  }

  Future<void> _confirmarExclusao(Comentario item) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir Comentário'),
        content: const Text('Deseja excluir este comentário?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Não')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sim')),
        ],
      ),
    );

    if (confirmar == true && mounted && item.idComentario != null) {
      final ok = await context.read<ComentarioViewModel>().deletar(item.idComentario!);
      if (mounted && ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Comentário excluído.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ComentarioViewModel>();
    final jogos = context.watch<JogoViewModel>().items;

    return Scaffold(
      appBar: AppBar(title: const Text('Comentários')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Comentar'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _buscaTextoCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Filtrar por texto',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (v) => vm.carregar(texto: v.trim(), page: 0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<int?>(
                    value: _filtroJogoId,
                    decoration: const InputDecoration(
                      labelText: 'Jogo',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<int?>(value: null, child: Text('Todos os jogos')),
                      ...jogos.map(
                        (j) => DropdownMenuItem<int?>(value: j.id, child: Text(j.nome)),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() => _filtroJogoId = value);
                      if (value == null) {
                        vm.carregar(
                          texto: _buscaTextoCtrl.text.trim(),
                          limparFiltroJogo: true,
                          page: 0,
                        );
                      } else {
                        vm.carregar(
                          texto: _buscaTextoCtrl.text.trim(),
                          jogoId: value,
                          page: 0,
                        );
                      }
                    },
                  ),
                ),
              ],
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
                      ? const Center(child: Text('Nenhum comentário encontrado.'))
                      : ListView.separated(
                          itemCount: vm.items.length,
                          separatorBuilder: (_, __) => const Divider(),
                          itemBuilder: (context, index) {
                            final item = vm.items[index];
                            return ListTile(
                              leading: const Icon(Icons.comment),
                              title: Text(item.texto),
                              subtitle: Text(
                                'Jogo: ${item.nomeJogo ?? '-'} | Usuário: ${item.nomeUsuario ?? '-'}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () => _abrirFormulario(item),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _confirmarExclusao(item),
                                  ),
                                ],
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