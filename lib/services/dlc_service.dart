import '../config/api_config.dart';
import '../config/paged_response.dart';
import '../models/dlc.dart';
import 'api_service_base.dart';

class DlcService extends ApiServiceBase {
  DlcService({super.client});

  Future<PagedResponse<Dlc>> buscarTodos({
    String? nome,
    int? jogoId,
    int page = 0,
    int size = 10,
    String sort = 'nome',
  }) async {
    final data = await getJson(ApiConfig.dlcs, {
      if (nome != null && nome.isNotEmpty) 'nome': nome,
      if (jogoId != null) 'jogoId': '$jogoId',
      'page': '$page',
      'size': '$size',
      'sort': sort,
    });
    return PagedResponse.fromHateoasJson(
      data as Map<String, dynamic>,
      Dlc.fromJson,
    );
  }

  Future<Dlc> buscarPorId(int id) async {
    final data = await getJson('${ApiConfig.dlcs}/$id');
    return Dlc.fromJson(data as Map<String, dynamic>);
  }

  Future<Dlc> criar(Dlc dlc, {required int jogoId}) async {
    final data = await postJson(ApiConfig.dlcs, dlc.toRequestJson(jogoId: jogoId));
    return Dlc.fromJson(data as Map<String, dynamic>);
  }

  Future<Dlc> atualizar(int id, Dlc dlc, {required int jogoId}) async {
    final data = await putJson('${ApiConfig.dlcs}/$id', dlc.toRequestJson(jogoId: jogoId));
    return Dlc.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deletar(int id) async {
    await deleteVoid('${ApiConfig.dlcs}/$id');
  }
}