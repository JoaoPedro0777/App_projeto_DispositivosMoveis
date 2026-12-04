import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/usuario.dart';
import '../viewmodels/usuario_viewmodel.dart';

class UsuariosPage extends StatefulWidget {
  const UsuariosPage({super.key});

  @override
  State<UsuariosPage> createState() => _UsuariosPageState();
}

class _UsuariosPageState extends State<UsuariosPage> {
  final _buscaCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UsuarioViewModel>().carregar();
    });
  }

  @override
  void dispose() {
    _buscaCtrl.dispose();
    super.dispose();
  }

  Future<void> _abrirFormulario([Usuario? existente]) async {
    final formKey = GlobalKey<FormState>();
    final nomeCtrl = TextEditingController(text: existente?.nome ?? '');
    final emailCtrl = TextEditingController(text: existente?.email ?? '');
    final senhaCtrl = TextEditingController();

    final salvou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existente == null ? 'Novo Usuário' : 'Editar Usuário'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nomeCtrl,
                  decoration: const InputDecoration(labelText: 'Nome (3 a 100 caracteres) *'),
                  validator: (v) {
                    final n = v?.trim() ?? '';
                    if (n.length < 3 || n.length > 100) {
                      return 'Informe um nome entre 3 e 100 caracteres';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'E-mail *'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    final e = v?.trim() ?? '';
                    if (e.isEmpty || !e.contains('@')) {
                      return 'Informe um e-mail válido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: senhaCtrl,
                  decoration: const InputDecoration(labelText: 'Senha (mín. 6 caracteres) *'),
                  obscureText: true,
                  validator: (v) {
                    if ((v ?? '').length < 6) {
                      return 'A senha deve ter no mínimo 6 caracteres';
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
              final vm = context.read<UsuarioViewModel>();
              final dto = Usuario(
                nome: nomeCtrl.text.trim(),
                email: emailCtrl.text.trim(),
              );

              final ok = existente == null
                  ? await vm.criar(dto, senha: senhaCtrl.text)
                  : await vm.atualizar(existente.id!, dto, senha: senhaCtrl.text);
              if (ctx.mounted) Navigator.pop(ctx, ok);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    nomeCtrl.dispose();
    emailCtrl.dispose();
    senhaCtrl.dispose();

    if (!mounted) return;
    if (salvou == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Usuário salvo com sucesso!')),
      );
    }
  }

  Future<void> _confirmarExclusao(Usuario item) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir Usuário'),
        content: Text('Deseja excluir "${item.nome}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Não')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sim')),
        ],
      ),
    );

    if (confirmar == true && mounted && item.id != null) {
      final ok = await context.read<UsuarioViewModel>().deletar(item.id!);
      if (mounted && ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usuário excluído.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UsuarioViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Usuários')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Novo Usuário'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _buscaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Filtrar por nome',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (v) => vm.carregar(nome: v.trim(), page: 0),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => vm.carregar(nome: _buscaCtrl.text.trim(), page: 0),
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
                      ? const Center(child: Text('Nenhum usuário encontrado.'))
                      : ListView.separated(
                          itemCount: vm.items.length,
                          separatorBuilder: (_, __) => const Divider(),
                          itemBuilder: (context, index) {
                            final item = vm.items[index];
                            return ListTile(
                              leading: const Icon(Icons.person),
                              title: Text(item.nome),
                              subtitle: Text(item.email),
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