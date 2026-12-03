import '../config/api_config.dart';
import '../config/paged_response.dart';
import '../models/favorito.dart';
import 'api_service_base.dart';

class FavoritoService extends ApiServiceBase {
  FavoritoService({super.client});

  Future<PagedResponse<Favorito>> buscarTodos({
    int? usuarioId,
    int page = 0,
    int size = 10,
    String sort = 'dataAdicionado,desc',
  }) async {
    final data = await getJson(ApiConfig.favoritos, {
      if (usuarioId != null) 'usuarioId': '$usuarioId',
      'page': '$page',
      'size': '$size',
      'sort': sort,
    });
    return PagedResponse.fromHateoasJson(
      data as Map<String, dynamic>,
      Favorito.fromJson,
    );
  }

  Future<Favorito> buscarPorId(int id) async {
    final data = await getJson('${ApiConfig.favoritos}/$id');
    return Favorito.fromJson(data as Map<String, dynamic>);
  }

  Future<Favorito> criar({
    required int usuarioId,
    required int jogoId,
  }) async {
    final data = await postJson(ApiConfig.favoritos, {
      'usuarioId': usuarioId,
      'jogoId': jogoId,
    });
    return Favorito.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deletar(int id) async {
    await deleteVoid('${ApiConfig.favoritos}/$id');
  }
}