import '../config/api_config.dart';
import '../config/paged_response.dart';
import '../models/publisher.dart';
import 'api_service_base.dart';

class PublisherService extends ApiServiceBase {
  PublisherService({super.client});

  Future<PagedResponse<Publisher>> buscarTodos({
    String? nome,
    int page = 0,
    int size = 10,
    String sort = 'nome',
  }) async {
    final data = await getJson(ApiConfig.publishers, {
      if (nome != null && nome.isNotEmpty) 'nome': nome,
      'page': '$page',
      'size': '$size',
      'sort': sort,
    });
    return PagedResponse.fromHateoasJson(
      data as Map<String, dynamic>,
      Publisher.fromJson,
    );
  }

  Future<Publisher> buscarPorId(int id) async {
    final data = await getJson('${ApiConfig.publishers}/$id');
    return Publisher.fromJson(data as Map<String, dynamic>);
  }

  Future<Publisher> criar(Publisher publisher) async {
    final data = await postJson(ApiConfig.publishers, publisher.toJson());
    return Publisher.fromJson(data as Map<String, dynamic>);
  }

  Future<Publisher> atualizar(int id, Publisher publisher) async {
    final data = await putJson('${ApiConfig.publishers}/$id', publisher.toJson());
    return Publisher.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deletar(int id) async {
    await deleteVoid('${ApiConfig.publishers}/$id');
  }
}