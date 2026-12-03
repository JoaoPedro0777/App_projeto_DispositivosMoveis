import '../config/paged_response.dart';
import '../models/comentario.dart';
import '../services/comentario_service.dart';
import 'repository_helpers.dart';

class ComentarioRepository {
  final ComentarioService _service;

  ComentarioRepository({ComentarioService? service})
      : _service = service ?? ComentarioService();

  Future<PagedResponse<Comentario>> listar({
    String? texto,
    int? jogoId,
    int page = 0,
    int size = 10,
    String sort = 'dataHora,desc',
  }) async {
    try {
      return await _service.buscarTodos(
        texto: texto,
        jogoId: jogoId,
        page: page,
        size: size,
        sort: sort,
      );
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao carregar comentários.'));
    }
  }

  Future<Comentario> buscarPorId(int id) async {
    try {
      return await _service.buscarPorId(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao buscar comentário.'));
    }
  }

  Future<Comentario> criar(
    Comentario comentario, {
    required int usuarioId,
    required int jogoId,
  }) async {
    try {
      return await _service.criar(
        comentario,
        usuarioId: usuarioId,
        jogoId: jogoId,
      );
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao cadastrar comentário.'));
    }
  }

  Future<Comentario> atualizar(
    int id,
    Comentario comentario, {
    required int usuarioId,
    required int jogoId,
  }) async {
    try {
      return await _service.atualizar(
        id,
        comentario,
        usuarioId: usuarioId,
        jogoId: jogoId,
      );
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao atualizar comentário.'));
    }
  }

  Future<void> deletar(int id) async {
    try {
      await _service.deletar(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao excluir comentário.'));
    }
  }
}