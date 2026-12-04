import 'package:flutter/foundation.dart';
import '../models/comentario.dart';
import '../repositories/comentario_repository.dart';

class ComentarioViewModel extends ChangeNotifier {
  final ComentarioRepository _repository;

  ComentarioViewModel({ComentarioRepository? repository})
      : _repository = repository ?? ComentarioRepository();

  List<Comentario> _items = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _filtroTexto = '';
  int? _filtroJogoId;
  int _currentPage = 0;
  int _totalPages = 1;
  int _totalElements = 0;

  List<Comentario> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get filtroTexto => _filtroTexto;
  int? get filtroJogoId => _filtroJogoId;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalElements => _totalElements;

  Future<void> carregar({
    String? texto,
    int? jogoId,
    bool limparFiltroJogo = false,
    int page = 0,
    int size = 10,
    String sort = 'dataHora,desc',
  }) async {
    if (texto != null) {
      _filtroTexto = texto;
    }
    if (limparFiltroJogo) {
      _filtroJogoId = null;
    } else if (jogoId != null) {
      _filtroJogoId = jogoId;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _repository.listar(
        texto: _filtroTexto.isEmpty ? null : _filtroTexto,
        jogoId: _filtroJogoId,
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

  Future<bool> criar(
    Comentario comentario, {
    required int usuarioId,
    required int jogoId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.criar(
        comentario,
        usuarioId: usuarioId,
        jogoId: jogoId,
      );
      await carregar(page: 0);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> atualizar(
    int id,
    Comentario comentario, {
    required int usuarioId,
    required int jogoId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.atualizar(
        id,
        comentario,
        usuarioId: usuarioId,
        jogoId: jogoId,
      );
      await carregar(page: _currentPage);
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