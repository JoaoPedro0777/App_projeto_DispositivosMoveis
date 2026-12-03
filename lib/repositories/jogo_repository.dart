import '../config/paged_response.dart';
import '../models/jogo.dart';
import '../services/jogo_service.dart';
import 'repository_helpers.dart';

class JogoRepository {
  final JogoService _service;

  JogoRepository({JogoService? service}) : _service = service ?? JogoService();

  Future<PagedResponse<Jogo>> listar({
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
      throw Exception(mapRepositoryError(e, 'Erro ao carregar jogos.'));
    }
  }

  Future<Jogo> buscarPorId(int id) async {
    try {
      return await _service.buscarPorId(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao buscar jogo.'));
    }
  }

  Future<Jogo> criar(
    Jogo jogo, {
    required int plataformaId,
    required int estudioId,
    required int publisherId,
  }) async {
    try {
      return await _service.criar(
        jogo,
        plataformaId: plataformaId,
        estudioId: estudioId,
        publisherId: publisherId,
      );
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao cadastrar jogo.'));
    }
  }

  Future<Jogo> atualizar(
    int id,
    Jogo jogo, {
    required int plataformaId,
    required int estudioId,
    required int publisherId,
  }) async {
    try {
      return await _service.atualizar(
        id,
        jogo,
        plataformaId: plataformaId,
        estudioId: estudioId,
        publisherId: publisherId,
      );
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao atualizar jogo.'));
    }
  }

  Future<void> deletar(int id) async {
    try {
      await _service.deletar(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao excluir jogo.'));
    }
  }
}