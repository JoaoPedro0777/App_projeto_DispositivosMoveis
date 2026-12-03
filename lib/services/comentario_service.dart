import '../config/api_config.dart';
import '../config/paged_response.dart';
import '../models/comentario.dart';
import 'api_service_base.dart';

class ComentarioService extends ApiServiceBase {
  ComentarioService({super.client});

  Future<PagedResponse<Comentario>> buscarTodos({
    String? texto,
    int? jogoId,
    int page = 0,
    int size = 10,
    String sort = 'dataHora,desc',
  }) async {
    final data = await getJson(ApiConfig.comentarios, {
      if (texto != null && texto.isNotEmpty) 'texto': texto,
      if (jogoId != null) 'jogoId': '$jogoId',
      'page': '$page',
      'size': '$size',
      'sort': sort,
    });
    return PagedResponse.fromHateoasJson(
      data as Map<String, dynamic>,
      Comentario.fromJson,
    );
  }

  Future<Comentario> buscarPorId(int id) async {
    final data = await getJson('${ApiConfig.comentarios}/$id');
    return Comentario.fromJson(data as Map<String, dynamic>);
  }

  Future<Comentario> criar(
    Comentario comentario, {
    required int usuarioId,
    required int jogoId,
  }) async {
    final data = await postJson(
      ApiConfig.comentarios,
      comentario.toRequestJson(usuarioId: usuarioId, jogoId: jogoId),
    );
    return Comentario.fromJson(data as Map<String, dynamic>);
  }

  Future<Comentario> atualizar(
    int id,
    Comentario comentario, {
    required int usuarioId,
    required int jogoId,
  }) async {
    final data = await putJson(
      '${ApiConfig.comentarios}/$id',
      comentario.toRequestJson(usuarioId: usuarioId, jogoId: jogoId),
    );
    return Comentario.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deletar(int id) async {
    await deleteVoid('${ApiConfig.comentarios}/$id');
  }
}