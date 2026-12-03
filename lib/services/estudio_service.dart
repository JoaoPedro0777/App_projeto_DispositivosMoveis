import '../config/api_config.dart';
import '../config/paged_response.dart';
import '../models/estudio.dart';
import 'api_service_base.dart';

class EstudioService extends ApiServiceBase {
  EstudioService({super.client});

  Future<PagedResponse<Estudio>> buscarTodos({
    String? nome,
    int page = 0,
    int size = 10,
    String sort = 'nome',
  }) async {
    final data = await getJson(ApiConfig.estudios, {
      if (nome != null && nome.isNotEmpty) 'nome': nome,
      'page': '$page',
      'size': '$size',
      'sort': sort,
    });
    return PagedResponse.fromHateoasJson(
      data as Map<String, dynamic>,
      Estudio.fromJson,
    );
  }

  Future<Estudio> buscarPorId(int id) async {
    final data = await getJson('${ApiConfig.estudios}/$id');
    return Estudio.fromJson(data as Map<String, dynamic>);
  }

  Future<Estudio> criar(Estudio estudio) async {
    final data = await postJson(ApiConfig.estudios, estudio.toJson());
    return Estudio.fromJson(data as Map<String, dynamic>);
  }

  Future<Estudio> atualizar(int id, Estudio estudio) async {
    final data = await putJson('${ApiConfig.estudios}/$id', estudio.toJson());
    return Estudio.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deletar(int id) async {
    await deleteVoid('${ApiConfig.estudios}/$id');
  }
}