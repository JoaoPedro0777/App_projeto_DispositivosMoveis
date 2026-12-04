import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/conquista.dart';
import '../viewmodels/conquista_viewmodel.dart';
import '../viewmodels/jogo_viewmodel.dart';

class ConquistasPage extends StatefulWidget {
  const ConquistasPage({super.key});

  @override
  State<ConquistasPage> createState() => _ConquistasPageState();
}

class _ConquistasPageState extends State<ConquistasPage> {
  int? _jogoSelecionadoId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<JogoViewModel>().carregar(size: 100);
      if (!mounted) return;
      final jogos = context.read<JogoViewModel>().items;
      if (jogos.isNotEmpty && jogos.first.id != null) {
        setState(() => _jogoSelecionadoId = jogos.first.id);
        context.read<ConquistaViewModel>().carregarPorJogo(jogos.first.id!);
      }
    });
  }

  Future<void> _abrirFormulario([Conquista? existente]) async {
    final formKey = GlobalKey<FormState>();
    final tituloCtrl = TextEditingController(text: existente?.titulo ?? '');
    final raridadeCtrl = TextEditingController(text: existente?.raridade ?? 'Comum');

    final salvou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existente == null ? 'Nova Conquista' : 'Editar Conquista'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: tituloCtrl,
                decoration: const InputDecoration(labelText: 'Título (2 a 100 caracteres) *'),
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.length < 2 || t.length > 100) {
                    return 'Informe um título entre 2 e 100 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: raridadeCtrl,
                decoration: const InputDecoration(labelText: 'Raridade *'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Informe a raridade' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final vm = context.read<ConquistaViewModel>();
              final dto = Conquista(
                titulo: tituloCtrl.text.trim(),
                raridade: raridadeCtrl.text.trim(),
              );

              final ok = existente == null
                  ? await vm.criar(dto)
                  : await vm.atualizar(existente.id!, dto);
              if (ctx.mounted) Navigator.pop(ctx, ok);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    tituloCtrl.dispose();
    raridadeCtrl.dispose();

    if (!mounted) return;
    if (salvou == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Conquista salva com sucesso!')),
      );
    }
  }

  Future<void> _confirmarExclusao(Conquista item) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir Conquista'),
        content: Text('Deseja excluir "${item.titulo}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Não')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sim')),
        ],
      ),
    );

    if (confirmar == true && mounted && item.id != null) {
      final ok = await context.read<ConquistaViewModel>().deletar(item.id!);
      if (mounted && ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Conquista excluída.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ConquistaViewModel>();
    final jogos = context.watch<JogoViewModel>().items;

    return Scaffold(
      appBar: AppBar(title: const Text('Conquistas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nova'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<int>(
              value: _jogoSelecionadoId,
              decoration: const InputDecoration(
                labelText: 'Selecione um jogo',
                border: OutlineInputBorder(),
              ),
              items: jogos
                  .map((j) => DropdownMenuItem<int>(value: j.id, child: Text(j.nome)))
                  .toList(),
              onChanged: (jogoId) {
                if (jogoId == null) return;
                setState(() => _jogoSelecionadoId = jogoId);
                vm.carregarPorJogo(jogoId, page: 0);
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
                  : _jogoSelecionadoId == null
                      ? const Center(child: Text('Cadastre ou selecione um jogo.'))
                      : vm.items.isEmpty
                          ? const Center(child: Text('Nenhuma conquista encontrada para este jogo.'))
                          : ListView.separated(
                              itemCount: vm.items.length,
                              separatorBuilder: (_, __) => const Divider(),
                              itemBuilder: (context, index) {
                                final item = vm.items[index];
                                return ListTile(
                                  leading: const Icon(Icons.emoji_events),
                                  title: Text(item.titulo),
                                  subtitle: Text(
                                    'Raridade: ${item.raridade}'
                                    '${item.nomeJogo != null ? ' • ${item.nomeJogo}' : ''}',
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
            if (vm.totalPages > 1 && _jogoSelecionadoId != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: vm.currentPage > 0
                        ? () => vm.carregarPorJogo(_jogoSelecionadoId!, page: vm.currentPage - 1)
                        : null,
                  ),
                  Text('Página ${vm.currentPage + 1} de ${vm.totalPages}'),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: vm.currentPage + 1 < vm.totalPages
                        ? () => vm.carregarPorJogo(_jogoSelecionadoId!, page: vm.currentPage + 1)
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