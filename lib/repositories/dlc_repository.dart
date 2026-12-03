import '../config/paged_response.dart';
import '../models/dlc.dart';
import '../services/dlc_service.dart';
import 'repository_helpers.dart';

class DlcRepository {
  final DlcService _service;

  DlcRepository({DlcService? service}) : _service = service ?? DlcService();

  Future<PagedResponse<Dlc>> listar({
    String? nome,
    int? jogoId,
    int page = 0,
    int size = 10,
    String sort = 'nome',
  }) async {
    try {
      return await _service.buscarTodos(
        nome: nome,
        jogoId: jogoId,
        page: page,
        size: size,
        sort: sort,
      );
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao carregar DLCs.'));
    }
  }

  Future<Dlc> buscarPorId(int id) async {
    try {
      return await _service.buscarPorId(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao buscar DLC.'));
    }
  }

  Future<Dlc> criar(Dlc dlc, {required int jogoId}) async {
    try {
      return await _service.criar(dlc, jogoId: jogoId);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao cadastrar DLC.'));
    }
  }

  Future<Dlc> atualizar(int id, Dlc dlc, {required int jogoId}) async {
    try {
      return await _service.atualizar(id, dlc, jogoId: jogoId);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao atualizar DLC.'));
    }
  }

  Future<void> deletar(int id) async {
    try {
      await _service.deletar(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao excluir DLC.'));
    }
  }
}