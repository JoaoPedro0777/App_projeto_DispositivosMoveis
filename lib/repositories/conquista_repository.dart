import '../config/paged_response.dart';
import '../models/conquista.dart';
import '../services/conquista_service.dart';
import 'repository_helpers.dart';

class ConquistaRepository {
  final ConquistaService _service;

  ConquistaRepository({ConquistaService? service})
      : _service = service ?? ConquistaService();

  Future<PagedResponse<Conquista>> listarPorJogo(
    int jogoId, {
    int page = 0,
    int size = 10,
    String sort = 'titulo',
  }) async {
    try {
      return await _service.buscarPorJogo(
        jogoId,
        page: page,
        size: size,
        sort: sort,
      );
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao carregar conquistas.'));
    }
  }

  Future<Conquista> buscarPorId(int id) async {
    try {
      return await _service.buscarPorId(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao buscar conquista.'));
    }
  }

  Future<Conquista> criar(Conquista conquista) async {
    try {
      return await _service.criar(conquista);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao cadastrar conquista.'));
    }
  }

  Future<Conquista> atualizar(int id, Conquista conquista) async {
    try {
      return await _service.atualizar(id, conquista);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao atualizar conquista.'));
    }
  }

  Future<void> deletar(int id) async {
    try {
      await _service.deletar(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao excluir conquista.'));
    }
  }
}