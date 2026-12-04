import 'package:flutter/foundation.dart';
import '../models/dlc.dart';
import '../repositories/dlc_repository.dart';

class DlcViewModel extends ChangeNotifier {
  final DlcRepository _repository;

  DlcViewModel({DlcRepository? repository})
      : _repository = repository ?? DlcRepository();

  List<Dlc> _items = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _filtroNome = '';
  int? _filtroJogoId;
  int _currentPage = 0;
  int _totalPages = 1;
  int _totalElements = 0;

  List<Dlc> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get filtroNome => _filtroNome;
  int? get filtroJogoId => _filtroJogoId;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalElements => _totalElements;

  Future<void> carregar({
    String? nome,
    int? jogoId,
    bool limparFiltroJogo = false,
    int page = 0,
    int size = 10,
    String sort = 'nome',
  }) async {
    if (nome != null) {
      _filtroNome = nome;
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
        nome: _filtroNome.isEmpty ? null : _filtroNome,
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

  Future<bool> criar(Dlc dlc, {required int jogoId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.criar(dlc, jogoId: jogoId);
      await carregar(page: 0);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> atualizar(int id, Dlc dlc, {required int jogoId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.atualizar(id, dlc, jogoId: jogoId);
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