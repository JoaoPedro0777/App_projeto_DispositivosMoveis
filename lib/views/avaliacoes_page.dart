import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/avaliacao.dart';
import '../viewmodels/avaliacao_viewmodel.dart';
import '../viewmodels/jogo_viewmodel.dart';
import '../viewmodels/usuario_viewmodel.dart';

class AvaliacoesPage extends StatefulWidget {
  const AvaliacoesPage({super.key});

  @override
  State<AvaliacoesPage> createState() => _AvaliacoesPageState();
}

class _AvaliacoesPageState extends State<AvaliacoesPage> {
  int? _filtroJogoId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AvaliacaoViewModel>().carregar(limparFiltroJogo: true);
      context.read<JogoViewModel>().carregar(size: 100);
      context.read<UsuarioViewModel>().carregar(size: 100);
    });
  }

  Future<void> _abrirFormulario([Avaliacao? existente]) async {
    final jogos = context.read<JogoViewModel>().items;
    final usuarios = context.read<UsuarioViewModel>().items;

    if (jogos.isEmpty || usuarios.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cadastre ao menos um Jogo e um Usuário antes de avaliar.'),
        ),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final notaCtrl = TextEditingController(
      text: existente != null ? '${existente.nota}' : '10',
    );
    final criticaCtrl = TextEditingController(text: existente?.textoCritica ?? '');

    int? usuarioId = usuarios.first.id;
    int? jogoId = _filtroJogoId ?? jogos.first.id;

    final salvou = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: Text(existente == null ? 'Nova Avaliação' : 'Editar Avaliação'),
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
                    controller: notaCtrl,
                    decoration: const InputDecoration(labelText: 'Nota (0 a 10) *'),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final nota = int.tryParse(v ?? '');
                      if (nota == null || nota < 0 || nota > 10) {
                        return 'Informe uma nota entre 0 e 10';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: criticaCtrl,
                    decoration: const InputDecoration(labelText: 'Crítica (até 500 caracteres) *'),
                    maxLines: 3,
                    maxLength: 500,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Informe o texto da crítica' : null,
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

                final vm = context.read<AvaliacaoViewModel>();
                final dto = Avaliacao(
                  nota: int.parse(notaCtrl.text.trim()),
                  textoCritica: criticaCtrl.text.trim(),
                );

                final ok = existente == null
                    ? await vm.criar(dto, usuarioId: usuarioId!, jogoId: jogoId!)
                    : await vm.atualizar(
                        existente.idAvaliacao!,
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

    notaCtrl.dispose();
    criticaCtrl.dispose();

    if (!mounted) return;
    if (salvou == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Avaliação salva com sucesso!')),
      );
    }
  }

  Future<void> _confirmarExclusao(Avaliacao item) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir Avaliação'),
        content: const Text('Deseja excluir esta avaliação?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Não')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sim')),
        ],
      ),
    );

    if (confirmar == true && mounted && item.idAvaliacao != null) {
      final ok = await context.read<AvaliacaoViewModel>().deletar(item.idAvaliacao!);
      if (mounted && ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Avaliação excluída.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AvaliacaoViewModel>();
    final jogos = context.watch<JogoViewModel>().items;

    return Scaffold(
      appBar: AppBar(title: const Text('Avaliações')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nova Avaliação'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int?>(
                    value: _filtroJogoId,
                    decoration: const InputDecoration(
                      labelText: 'Filtrar por jogo',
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
                        vm.carregar(limparFiltroJogo: true, page: 0);
                      } else {
                        vm.carregar(jogoId: value, page: 0);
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
                      ? const Center(child: Text('Nenhuma avaliação encontrada.'))
                      : ListView.separated(
                          itemCount: vm.items.length,
                          separatorBuilder: (_, __) => const Divider(),
                          itemBuilder: (context, index) {
                            final item = vm.items[index];
                            final dataFmt = item.dataPostagem != null
                                ? '${item.dataPostagem!.day.toString().padLeft(2, '0')}/'
                                    '${item.dataPostagem!.month.toString().padLeft(2, '0')}/'
                                    '${item.dataPostagem!.year}'
                                : '-';
                            return ListTile(
                              leading: CircleAvatar(child: Text('${item.nota}')),
                              title: Text('${item.nomeJogo ?? 'Jogo'} • Nota ${item.nota}/10'),
                              subtitle: Text(
                                '${item.textoCritica}\n'
                                'Por ${item.nomeUsuario ?? 'Usuário'} em $dataFmt',
                              ),
                              isThreeLine: true,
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