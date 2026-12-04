import 'package:flutter/foundation.dart';
import '../models/estudio.dart';
import '../repositories/estudio_repository.dart';

class EstudioViewModel extends ChangeNotifier {
  final EstudioRepository _repository;

  EstudioViewModel({EstudioRepository? repository})
      : _repository = repository ?? EstudioRepository();

  List<Estudio> _items = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _filtroNome = '';
  int _currentPage = 0;
  int _totalPages = 1;
  int _totalElements = 0;

  List<Estudio> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get filtroNome => _filtroNome;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalElements => _totalElements;

  Future<void> carregar({
    String? nome,
    int page = 0,
    int size = 10,
    String sort = 'nome',
  }) async {
    if (nome != null) {
      _filtroNome = nome;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _repository.listar(
        nome: _filtroNome.isEmpty ? null : _filtroNome,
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

  Future<bool> criar(Estudio estudio) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.criar(estudio);
      await carregar(page: 0);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> atualizar(int id, Estudio estudio) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.atualizar(id, estudio);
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