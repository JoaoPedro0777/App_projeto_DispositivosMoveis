import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/jogo.dart';
import '../viewmodels/estudio_viewmodel.dart';
import '../viewmodels/jogo_viewmodel.dart';
import '../viewmodels/plataforma_viewmodel.dart';
import '../viewmodels/publisher_viewmodel.dart';

class JogosPage extends StatefulWidget {
  const JogosPage({super.key});

  @override
  State<JogosPage> createState() => _JogosPageState();
}

class _JogosPageState extends State<JogosPage> {
  final _buscaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<JogoViewModel>().carregar();
      context.read<PlataformaViewModel>().carregar(size: 100);
      context.read<EstudioViewModel>().carregar(size: 100);
      context.read<PublisherViewModel>().carregar(size: 100);
    });
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  Future<void> _abrirFormulario([Jogo? existente]) async {
    final plataformas = context.read<PlataformaViewModel>().items;
    final estudios = context.read<EstudioViewModel>().items;
    final publishers = context.read<PublisherViewModel>().items;

    if (plataformas.isEmpty || estudios.isEmpty || publishers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cadastre ao menos uma Plataforma, um Estúdio e uma Publisher antes.'),
        ),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final nomeCtrl = TextEditingController(text: existente?.nome ?? '');
    final descCtrl = TextEditingController(text: existente?.descricao ?? '');
    final generoCtrl = TextEditingController(text: existente?.genero ?? '');
    final precoCtrl = TextEditingController(
      text: existente != null ? existente.preco.toStringAsFixed(2) : '',
    );
    final classifCtrl = TextEditingController(
      text: existente != null ? '${existente.classificacaoIndicativa}' : '0',
    );

    int? plataformaId = existente?.plataforma?.id ?? plataformas.first.id;
    int? estudioId = existente?.estudio?.id ?? estudios.first.id;
    int? publisherId = existente?.publisher?.id ?? publishers.first.id;

    final salvou = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: Text(existente == null ? 'Novo Jogo' : 'Editar Jogo'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nomeCtrl,
                    decoration: const InputDecoration(labelText: 'Nome *'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: descCtrl,
                    decoration: const InputDecoration(labelText: 'Descrição'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: generoCtrl,
                    decoration: const InputDecoration(labelText: 'Gênero *'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe o gênero' : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: precoCtrl,
                    decoration: const InputDecoration(labelText: 'Preço *'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) {
                      final val = double.tryParse((v ?? '').replaceAll(',', '.'));
                      if (val == null || val < 0) return 'Informe um preço válido (>= 0)';
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: classifCtrl,
                    decoration: const InputDecoration(labelText: 'Classificação Indicativa *'),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final val = int.tryParse(v ?? '');
                      if (val == null || val < 0) return 'Informe uma idade válida';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: plataformaId,
                    decoration: const InputDecoration(labelText: 'Plataforma *'),
                    items: plataformas
                        .map((p) => DropdownMenuItem(value: p.id, child: Text(p.nome)))
                        .toList(),
                    onChanged: (v) => setStateDialog(() => plataformaId = v),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: estudioId,
                    decoration: const InputDecoration(labelText: 'Estúdio *'),
                    items: estudios
                        .map((e) => DropdownMenuItem(value: e.id, child: Text(e.nome)))
                        .toList(),
                    onChanged: (v) => setStateDialog(() => estudioId = v),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: publisherId,
                    decoration: const InputDecoration(labelText: 'Publisher *'),
                    items: publishers
                        .map((p) => DropdownMenuItem(value: p.id, child: Text(p.nome)))
                        .toList(),
                    onChanged: (v) => setStateDialog(() => publisherId = v),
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
                if (plataformaId == null || estudioId == null || publisherId == null) return;

                final vm = context.read<JogoViewModel>();
                final dto = Jogo(
                  nome: nomeCtrl.text.trim(),
                  descricao: descCtrl.text.trim(),
                  genero: generoCtrl.text.trim(),
                  preco: double.parse(precoCtrl.text.trim().replaceAll(',', '.')),
                  classificacaoIndicativa: int.parse(classifCtrl.text.trim()),
                );

                final ok = existente == null
                    ? await vm.criar(
                        dto,
                        plataformaId: plataformaId!,
                        estudioId: estudioId!,
                        publisherId: publisherId!,
                      )
                    : await vm.atualizar(
                        existente.id!,
                        dto,
                        plataformaId: plataformaId!,
                        estudioId: estudioId!,
                        publisherId: publisherId!,
                      );
                if (ctx.mounted) Navigator.pop(ctx, ok);
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );

    nomeCtrl.dispose();
    descCtrl.dispose();
    generoCtrl.dispose();
    precoCtrl.dispose();
    classifCtrl.dispose();

    if (!mounted) return;
    if (salvou == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jogo salvo com sucesso!')),
      );
    }
  }

  Future<void> _confirmarExclusao(Jogo item) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir Jogo'),
        content: Text('Deseja excluir "${item.nome}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Não')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sim')),
        ],
      ),
    );

    if (confirmar == true && mounted && item.id != null) {
      final ok = await context.read<JogoViewModel>().deletar(item.id!);
      if (mounted && ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jogo excluído.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<JogoViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Jogos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Novo Jogo'),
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
                      labelText: 'Filtrar jogo por nome',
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
                      ? const Center(child: Text('Nenhum jogo encontrado.'))
                      : ListView.separated(
                          itemCount: vm.items.length,
                          separatorBuilder: (_, __) => const Divider(),
                          itemBuilder: (context, index) {
                            final item = vm.items[index];
                            final precoExibicao = item.precoFormatado ??
                                'R\$ ${item.preco.toStringAsFixed(2)}';
                            return ListTile(
                              leading: const Icon(Icons.sports_esports),
                              title: Text('${item.nome} • $precoExibicao'),
                              subtitle: Text(
                                'Gênero: ${item.genero} | +${item.classificacaoIndicativa} anos\n'
                                'Plataforma: ${item.plataforma?.nome ?? '-'} | '
                                'Estúdio: ${item.estudio?.nome ?? '-'} | '
                                'Publisher: ${item.publisher?.nome ?? '-'}',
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