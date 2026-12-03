import '../config/api_config.dart';
import '../config/paged_response.dart';
import '../models/usuario.dart';
import 'api_service_base.dart';

class UsuarioService extends ApiServiceBase {
  UsuarioService({super.client});

  Future<PagedResponse<Usuario>> buscarTodos({
    String? nome,
    int page = 0,
    int size = 10,
    String sort = 'nome',
  }) async {
    final data = await getJson(ApiConfig.usuarios, {
      if (nome != null && nome.isNotEmpty) 'nome': nome,
      'page': '$page',
      'size': '$size',
      'sort': sort,
    });
    return PagedResponse.fromHateoasJson(
      data as Map<String, dynamic>,
      Usuario.fromJson,
    );
  }

  Future<Usuario> buscarPorId(int id) async {
    final data = await getJson('${ApiConfig.usuarios}/$id');
    return Usuario.fromJson(data as Map<String, dynamic>);
  }

  Future<Usuario> criar(Usuario usuario, {required String senha}) async {
    final data = await postJson(
      ApiConfig.usuarios,
      usuario.toRequestJson(senha: senha),
    );
    return Usuario.fromJson(data as Map<String, dynamic>);
  }

  Future<Usuario> atualizar(int id, Usuario usuario, {required String senha}) async {
    final data = await putJson(
      '${ApiConfig.usuarios}/$id',
      usuario.toRequestJson(senha: senha),
    );
    return Usuario.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deletar(int id) async {
    await deleteVoid('${ApiConfig.usuarios}/$id');
  }
}