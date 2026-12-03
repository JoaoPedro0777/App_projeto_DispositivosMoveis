import '../config/paged_response.dart';
import '../models/favorito.dart';
import '../services/favorito_service.dart';
import 'repository_helpers.dart';

class FavoritoRepository {
  final FavoritoService _service;

  FavoritoRepository({FavoritoService? service})
      : _service = service ?? FavoritoService();

  Future<PagedResponse<Favorito>> listar({
    int? usuarioId,
    int page = 0,
    int size = 10,
    String sort = 'dataAdicionado,desc',
  }) async {
    try {
      return await _service.buscarTodos(
        usuarioId: usuarioId,
        page: page,
        size: size,
        sort: sort,
      );
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao carregar favoritos.'));
    }
  }

  Future<Favorito> buscarPorId(int id) async {
    try {
      return await _service.buscarPorId(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao buscar favorito.'));
    }
  }

  Future<Favorito> criar({
    required int usuarioId,
    required int jogoId,
  }) async {
    try {
      return await _service.criar(usuarioId: usuarioId, jogoId: jogoId);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao adicionar favorito.'));
    }
  }

  Future<void> deletar(int id) async {
    try {
      await _service.deletar(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao remover favorito.'));
    }
  }
}