import 'package:flutter/foundation.dart';
import '../models/favorito.dart';
import '../repositories/favorito_repository.dart';

class FavoritoViewModel extends ChangeNotifier {
  final FavoritoRepository _repository;

  FavoritoViewModel({FavoritoRepository? repository})
      : _repository = repository ?? FavoritoRepository();

  List<Favorito> _items = [];
  bool _isLoading = false;
  String? _errorMessage;
  int? _filtroUsuarioId;
  int _currentPage = 0;
  int _totalPages = 1;
  int _totalElements = 0;

  List<Favorito> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int? get filtroUsuarioId => _filtroUsuarioId;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalElements => _totalElements;

  Future<void> carregar({
    int? usuarioId,
    bool limparFiltroUsuario = false,
    int page = 0,
    int size = 10,
    String sort = 'dataAdicionado,desc',
  }) async {
    if (limparFiltroUsuario) {
      _filtroUsuarioId = null;
    } else if (usuarioId != null) {
      _filtroUsuarioId = usuarioId;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _repository.listar(
        usuarioId: _filtroUsuarioId,
        page: page,
        size: size,
        sort: sort,
      );
      _items = response.items;
      _currentPage = response.currentPage;
      _totalPages = response.totalPages;
      _totalElements = response.totalElements;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> criar({
    required int usuarioId,
    required int jogoId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.criar(usuarioId: usuarioId, jogoId: jogoId);
      await carregar(page: 0);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletar(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.deletar(id);
      await carregar(page: _currentPage);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void limparErro() {
    _errorMessage = null;
    notifyListeners();
  }
}