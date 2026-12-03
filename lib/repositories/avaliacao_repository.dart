import '../config/paged_response.dart';
import '../models/avaliacao.dart';
import '../services/avaliacao_service.dart';
import 'repository_helpers.dart';

class AvaliacaoRepository {
  final AvaliacaoService _service;

  AvaliacaoRepository({AvaliacaoService? service})
      : _service = service ?? AvaliacaoService();

  Future<PagedResponse<Avaliacao>> listar({
    int? jogoId,
    int page = 0,
    int size = 10,
    String sort = 'dataPostagem,desc',
  }) async {
    try {
      return await _service.buscarTodos(
        jogoId: jogoId,
        page: page,
        size: size,
        sort: sort,
      );
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao carregar avaliações.'));
    }
  }

  Future<Avaliacao> buscarPorId(int id) async {
    try {
      return await _service.buscarPorId(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao buscar avaliação.'));
    }
  }

  Future<Avaliacao> criar(
    Avaliacao avaliacao, {
    required int usuarioId,
    required int jogoId,
  }) async {
    try {
      return await _service.criar(
        avaliacao,
        usuarioId: usuarioId,
        jogoId: jogoId,
      );
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao cadastrar avaliação.'));
    }
  }

  Future<Avaliacao> atualizar(
    int id,
    Avaliacao avaliacao, {
    required int usuarioId,
    required int jogoId,
  }) async {
    try {
      return await _service.atualizar(
        id,
        avaliacao,
        usuarioId: usuarioId,
        jogoId: jogoId,
      );
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao atualizar avaliação.'));
    }
  }

  Future<void> deletar(int id) async {
    try {
      await _service.deletar(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao excluir avaliação.'));
    }
  }
}