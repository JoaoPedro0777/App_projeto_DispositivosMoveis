import '../config/api_config.dart';
import '../config/paged_response.dart';
import '../models/plataforma.dart';
import 'api_service_base.dart';

class PlataformaService extends ApiServiceBase {
  PlataformaService({super.client});

  Future<PagedResponse<Plataforma>> buscarTodos({
    String? nome,
    int page = 0,
    int size = 10,
    String sort = 'nome',
  }) async {
    final data = await getJson(ApiConfig.plataformas, {
      if (nome != null && nome.isNotEmpty) 'nome': nome,
      'page': '$page',
      'size': '$size',
      'sort': sort,
    });
    return PagedResponse.fromHateoasJson(
      data as Map<String, dynamic>,
      Plataforma.fromJson,
    );
  }

  Future<Plataforma> buscarPorId(int id) async {
    final data = await getJson('${ApiConfig.plataformas}/$id');
    return Plataforma.fromJson(data as Map<String, dynamic>);
  }

  Future<Plataforma> criar(Plataforma plataforma) async {
    final data = await postJson(ApiConfig.plataformas, plataforma.toJson());
    return Plataforma.fromJson(data as Map<String, dynamic>);
  }

  Future<Plataforma> atualizar(int id, Plataforma plataforma) async {
    final data = await putJson('${ApiConfig.plataformas}/$id', plataforma.toJson());
    return Plataforma.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deletar(int id) async {
    await deleteVoid('${ApiConfig.plataformas}/$id');
  }
}