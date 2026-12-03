import '../config/paged_response.dart';
import '../models/publisher.dart';
import '../services/publisher_service.dart';
import 'repository_helpers.dart';

class PublisherRepository {
  final PublisherService _service;

  PublisherRepository({PublisherService? service})
      : _service = service ?? PublisherService();

  Future<PagedResponse<Publisher>> listar({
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
      throw Exception(mapRepositoryError(e, 'Erro ao carregar publishers.'));
    }
  }

  Future<Publisher> buscarPorId(int id) async {
    try {
      return await _service.buscarPorId(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao buscar publisher.'));
    }
  }

  Future<Publisher> criar(Publisher publisher) async {
    try {
      return await _service.criar(publisher);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao cadastrar publisher.'));
    }
  }

  Future<Publisher> atualizar(int id, Publisher publisher) async {
    try {
      return await _service.atualizar(id, publisher);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao atualizar publisher.'));
    }
  }

  Future<void> deletar(int id) async {
    try {
      await _service.deletar(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao excluir publisher.'));
    }
  }
}