import '../config/paged_response.dart';
import '../models/usuario.dart';
import '../services/usuario_service.dart';
import 'repository_helpers.dart';

class UsuarioRepository {
  final UsuarioService _service;

  UsuarioRepository({UsuarioService? service})
      : _service = service ?? UsuarioService();

  Future<PagedResponse<Usuario>> listar({
    String? nome,
    int page = 0,
    int size = 10,
    String sort = 'nome',
  }) async {
    try {
      return await _service.buscarTodos(
        nome: nome,
        page: page,
        size: size,
        sort: sort,
      );
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao carregar usuários.'));
    }
  }

  Future<Usuario> buscarPorId(int id) async {
    try {
      return await _service.buscarPorId(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao buscar usuário.'));
    }
  }

  Future<Usuario> criar(Usuario usuario, {required String senha}) async {
    try {
      return await _service.criar(usuario, senha: senha);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao cadastrar usuário.'));
    }
  }

  Future<Usuario> atualizar(int id, Usuario usuario, {required String senha}) async {
    try {
      return await _service.atualizar(id, usuario, senha: senha);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao atualizar usuário.'));
    }
  }

  Future<void> deletar(int id) async {
    try {
      await _service.deletar(id);
    } catch (e) {
      throw Exception(mapRepositoryError(e, 'Erro ao excluir usuário.'));
    }
  }
}