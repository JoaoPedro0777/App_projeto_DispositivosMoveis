import '../config/paged_response.dart';
import '../models/estudio.dart';
import '../services/estudio_service.dart';
import 'repository_helpers.dart';

class EstudioRepository {
  final EstudioService _service;

  EstudioRepository({EstudioService? service})
      : _service = service ?? EstudioService();

  Future<PagedResponse<Estudio>> listar({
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
      throw Exception(mapRepositoryError(e, 'Erro ao carregar estúdios.'));
    }
  }

  Future<Estudio> buscarPorId(int id) async {
    try {
      return await _service.buscarPorId(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao buscar estúdio.'));
    }
  }

  Future<Estudio> criar(Estudio estudio) async {
    try {
      return await _service.criar(estudio);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao cadastrar estúdio.'));
    }
  }

  Future<Estudio> atualizar(int id, Estudio estudio) async {
    try {
      return await _service.atualizar(id, estudio);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao atualizar estúdio.'));
    }
  }

  Future<void> deletar(int id) async {
    try {
      await _service.deletar(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao excluir estúdio.'));
    }
  }
}