import '../config/api_config.dart';
import '../config/paged_response.dart';
import '../models/avaliacao.dart';
import 'api_service_base.dart';

class AvaliacaoService extends ApiServiceBase {
  AvaliacaoService({super.client});

  Future<PagedResponse<Avaliacao>> buscarTodos({
    int? jogoId,
    int page = 0,
    int size = 10,
    String sort = 'dataPostagem,desc',
  }) async {
    final data = await getJson(ApiConfig.avaliacoes, {
      if (jogoId != null) 'jogoId': '$jogoId',
      'page': '$page',
      'size': '$size',
      'sort': sort,
    });
    return PagedResponse.fromHateoasJson(
      data as Map<String, dynamic>,
      Avaliacao.fromJson,
    );
  }

  Future<Avaliacao> buscarPorId(int id) async {
    final data = await getJson('${ApiConfig.avaliacoes}/$id');
    return Avaliacao.fromJson(data as Map<String, dynamic>);
  }

  Future<Avaliacao> criar(
    Avaliacao avaliacao, {
    required int usuarioId,
    required int jogoId,
  }) async {
    final data = await postJson(
      ApiConfig.avaliacoes,
      avaliacao.toRequestJson(usuarioId: usuarioId, jogoId: jogoId),
    );
    return Avaliacao.fromJson(data as Map<String, dynamic>);
  }

  Future<Avaliacao> atualizar(
    int id,
    Avaliacao avaliacao, {
    required int usuarioId,
    required int jogoId,
  }) async {
    final data = await putJson(
      '${ApiConfig.avaliacoes}/$id',
      avaliacao.toRequestJson(usuarioId: usuarioId, jogoId: jogoId),
    );
    return Avaliacao.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deletar(int id) async {
    await deleteVoid('${ApiConfig.avaliacoes}/$id');
  }
}