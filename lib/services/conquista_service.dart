import '../config/api_config.dart';
import '../config/paged_response.dart';
import '../models/conquista.dart';
import 'api_service_base.dart';

class ConquistaService extends ApiServiceBase {
  ConquistaService({super.client});

  Future<PagedResponse<Conquista>> buscarPorJogo(
    int jogoId, {
    int page = 0,
    int size = 10,
    String sort = 'titulo',
  }) async {
    final data = await getJson('${ApiConfig.conquistas}/jogo/$jogoId', {
      'page': '$page',
      'size': '$size',
      'sort': sort,
    });
    return PagedResponse.fromHateoasJson(
      data as Map<String, dynamic>,
      Conquista.fromJson,
    );
  }

  Future<Conquista> buscarPorId(int id) async {
    final data = await getJson('${ApiConfig.conquistas}/$id');
    return Conquista.fromJson(data as Map<String, dynamic>);
  }

  Future<Conquista> criar(Conquista conquista) async {
    final data = await postJson(ApiConfig.conquistas, conquista.toRequestJson());
    return Conquista.fromJson(data as Map<String, dynamic>);
  }

  Future<Conquista> atualizar(int id, Conquista conquista) async {
    final data = await putJson('${ApiConfig.conquistas}/$id', conquista.toRequestJson());
    return Conquista.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deletar(int id) async {
    await deleteVoid('${ApiConfig.conquistas}/$id');
  }
}