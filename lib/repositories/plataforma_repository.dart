import '../config/paged_response.dart';
import '../models/plataforma.dart';
import '../services/plataforma_service.dart';
import 'repository_helpers.dart';

class PlataformaRepository {
  final PlataformaService _service;

  PlataformaRepository({PlataformaService? service})
      : _service = service ?? PlataformaService();

  Future<PagedResponse<Plataforma>> listar({
    String? nome,
    int page = 0,
    int size = 10,
    String sort = 'nome',
  }) async {
    try {
      return await _service.buscarTodos(
        nome: nome,
        page: page,
        size: size,
        sort: sort,
      );
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao carregar plataformas.'));
    }
  }

  Future<Plataforma> buscarPorId(int id) async {
    try {
      return await _service.buscarPorId(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao buscar plataforma.'));
    }
  }

  Future<Plataforma> criar(Plataforma plataforma) async {
    try {
      return await _service.criar(plataforma);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao cadastrar plataforma.'));
    }
  }

  Future<Plataforma> atualizar(int id, Plataforma plataforma) async {
    try {
      return await _service.atualizar(id, plataforma);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao atualizar plataforma.'));
    }
  }

  Future<void> deletar(int id) async {
    try {
      await _service.deletar(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao excluir plataforma.'));
    }
  }
}