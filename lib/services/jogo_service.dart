import '../config/api_config.dart';
import '../config/paged_response.dart';
import '../models/jogo.dart';
import 'api_service_base.dart';

class JogoService extends ApiServiceBase {
  JogoService({super.client});

  Future<PagedResponse<Jogo>> buscarTodos({
    String? nome,
    int page = 0,
    int size = 10,
    String sort = 'nome',
  }) async {
    final data = await getJson(ApiConfig.jogos, {
      if (nome != null && nome.isNotEmpty) 'nome': nome,
      'page': '$page',
      'size': '$size',
      'sort': sort,
    });
    return PagedResponse.fromHateoasJson(
      data as Map<String, dynamic>,
      Jogo.fromJson,
    );
  }

  Future<Jogo> buscarPorId(int id) async {
    final data = await getJson('${ApiConfig.jogos}/$id');
    return Jogo.fromJson(data as Map<String, dynamic>);
  }

  Future<Jogo> criar(
    Jogo jogo, {
    required int plataformaId,
    required int estudioId,
    required int publisherId,
  }) async {
    final data = await postJson(
      ApiConfig.jogos,
      jogo.toRequestJson(
        plataformaId: plataformaId,
        estudioId: estudioId,
        publisherId: publisherId,
      ),
    );
    return Jogo.fromJson(data as Map<String, dynamic>);
  }

  Future<Jogo> atualizar(
    int id,
    Jogo jogo, {
    required int plataformaId,
    required int estudioId,
    required int publisherId,
  }) async {
    final data = await putJson(
      '${ApiConfig.jogos}/$id',
      jogo.toRequestJson(
        plataformaId: plataformaId,
        estudioId: estudioId,
        publisherId: publisherId,
      ),
    );
    return Jogo.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deletar(int id) async {
    await deleteVoid('${ApiConfig.jogos}/$id');
  }
}