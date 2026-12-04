import 'package:flutter/foundation.dart';
import '../models/avaliacao.dart';
import '../repositories/avaliacao_repository.dart';

class AvaliacaoViewModel extends ChangeNotifier {
  final AvaliacaoRepository _repository;

  AvaliacaoViewModel({AvaliacaoRepository? repository})
      : _repository = repository ?? AvaliacaoRepository();

  List<Avaliacao> _items = [];
  bool _isLoading = false;
  String? _errorMessage;
  int? _filtroJogoId;
  int _currentPage = 0;
  int _totalPages = 1;
  int _totalElements = 0;

  List<Avaliacao> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int? get filtroJogoId => _filtroJogoId;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalElements => _totalElements;

  Future<void> carregar({
    int? jogoId,
    bool limparFiltroJogo = false,
    int page = 0,
    int size = 10,
    String sort = 'dataPostagem,desc',
  }) async {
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
    Avaliacao avaliacao, {
    required int usuarioId,
    required int jogoId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.criar(
        avaliacao,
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
    Avaliacao avaliacao, {
    required int usuarioId,
    required int jogoId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.atualizar(
        id,
        avaliacao,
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