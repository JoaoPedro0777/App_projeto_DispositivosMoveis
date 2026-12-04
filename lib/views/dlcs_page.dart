import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/dlc.dart';
import '../viewmodels/dlc_viewmodel.dart';
import '../viewmodels/jogo_viewmodel.dart';

class DlcsPage extends StatefulWidget {
  const DlcsPage({super.key});

  @override
  State<DlcsPage> createState() => _DlcsPageState();
}

class _DlcsPageState extends State<DlcsPage> {
  final _buscaNomeCtrl = TextEditingController();
  int? _filtroJogoId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DlcViewModel>().carregar(limparFiltroJogo: true, nome: '');
      context.read<JogoViewModel>().carregar(size: 100);
    });
  }

  @override
  void dispose() {
    _buscaNomeCtrl.dispose();
    super.dispose();
  }

  Future<void> _abrirFormulario([Dlc? existente]) async {
    final jogos = context.read<JogoViewModel>().items;
    if (jogos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cadastre ao menos um Jogo antes de adicionar uma DLC.')),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final nomeCtrl = TextEditingController(text: existente?.nome ?? '');
    final precoCtrl = TextEditingController(
      text: existente != null ? existente.preco.toStringAsFixed(2) : '0.00',
    );
    int? jogoId = _filtroJogoId ?? jogos.first.id;

    final salvou = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: Text(existente == null ? 'Nova DLC' : 'Editar DLC'),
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
                  TextFormField(
                    controller: nomeCtrl,
                    decoration: const InputDecoration(labelText: 'Nome da DLC *'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: precoCtrl,
                    decoration: const InputDecoration(labelText: 'Preço *'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) {
                      final preco = double.tryParse((v ?? '').replaceAll(',', '.'));
                      if (preco == null || preco < 0) {
                        return 'Informe um preço válido (>= 0)';
                      }
                      return null;
                    },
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
                if (jogoId == null) return;

                final vm = context.read<DlcViewModel>();
                final dto = Dlc(
                  nome: nomeCtrl.text.trim(),
                  preco: double.parse(precoCtrl.text.trim().replaceAll(',', '.')),
                );

                final ok = existente == null
                    ? await vm.criar(dto, jogoId: jogoId!)
                    : await vm.atualizar(existente.id!, dto, jogoId: jogoId!);
                if (ctx.mounted) Navigator.pop(ctx, ok);
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );

    nomeCtrl.dispose();
    precoCtrl.dispose();

    if (!mounted) return;
    if (salvou == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('DLC salva com sucesso!')),
      );
    }
  }

  Future<void> _confirmarExclusao(Dlc item) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir DLC'),
        content: Text('Deseja excluir "${item.nome}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Não')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sim')),
        ],
      ),
    );

    if (confirmar == true && mounted && item.id != null) {
      final ok = await context.read<DlcViewModel>().deletar(item.id!);
      if (mounted && ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('DLC excluída.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DlcViewModel>();
    final jogos = context.watch<JogoViewModel>().items;

    return Scaffold(
      appBar: AppBar(title: const Text('DLCs')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nova DLC'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _buscaNomeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Filtrar por nome',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (v) => vm.carregar(nome: v.trim(), page: 0),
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
                          nome: _buscaNomeCtrl.text.trim(),
                          limparFiltroJogo: true,
                          page: 0,
                        );
                      } else {
                        vm.carregar(
                          nome: _buscaNomeCtrl.text.trim(),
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
                      ? const Center(child: Text('Nenhuma DLC encontrada.'))
                      : ListView.separated(
                          itemCount: vm.items.length,
                          separatorBuilder: (_, __) => const Divider(),
                          itemBuilder: (context, index) {
                            final item = vm.items[index];
                            return ListTile(
                              leading: const Icon(Icons.extension),
                              title: Text('${item.nome} • R\$ ${item.preco.toStringAsFixed(2)}'),
                              subtitle: Text('Jogo: ${item.nomeJogo ?? '-'}'),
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