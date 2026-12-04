import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/estudio.dart';
import '../viewmodels/estudio_viewmodel.dart';

class EstudiosPage extends StatefulWidget {
  const EstudiosPage({super.key});

  @override
  State<EstudiosPage> createState() => _EstudiosPageState();
}

class _EstudiosPageState extends State<EstudiosPage> {
  final _buscaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EstudioViewModel>().carregar();
    });
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  Future<void> _abrirFormulario([Estudio? existente]) async {
    final formKey = GlobalKey<FormState>();
    final nomeCtrl = TextEditingController(text: existente?.nome ?? '');
    final paisCtrl = TextEditingController(text: existente?.paisOrigem ?? '');

    final salvou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existente == null ? 'Novo Estúdio' : 'Editar Estúdio'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nomeCtrl,
                decoration: const InputDecoration(labelText: 'Nome *'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: paisCtrl,
                decoration: const InputDecoration(labelText: 'País de Origem *'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Informe o país de origem' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final vm = context.read<EstudioViewModel>();
              final dto = Estudio(
                nome: nomeCtrl.text.trim(),
                paisOrigem: paisCtrl.text.trim(),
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

    nomeCtrl.dispose();
    paisCtrl.dispose();

    if (!mounted) return;
    if (salvou == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Estúdio salvo com sucesso!')),
      );
    }
  }

  Future<void> _confirmarExclusao(Estudio item) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir Estúdio'),
        content: Text('Deseja excluir "${item.nome}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Não')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sim')),
        ],
      ),
    );

    if (confirmar == true && mounted && item.id != null) {
      final ok = await context.read<EstudioViewModel>().deletar(item.id!);
      if (mounted && ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Estúdio excluído.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EstudioViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Estúdios')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Novo'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _buscaController,
                    decoration: const InputDecoration(
                      labelText: 'Filtrar por nome',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (valor) => vm.carregar(nome: valor.trim(), page: 0),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => vm.carregar(nome: _buscaController.text.trim(), page: 0),
                  child: const Text('Buscar'),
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
                      ? const Center(child: Text('Nenhum estúdio encontrado.'))
                      : ListView.separated(
                          itemCount: vm.items.length,
                          separatorBuilder: (_, __) => const Divider(),
                          itemBuilder: (context, index) {
                            final item = vm.items[index];
                            return ListTile(
                              leading: const Icon(Icons.business),
                              title: Text(item.nome),
                              subtitle: Text('País de origem: ${item.paisOrigem}'),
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