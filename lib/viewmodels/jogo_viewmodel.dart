import 'package:flutter/foundation.dart';
import '../models/jogo.dart';
import '../repositories/jogo_repository.dart';

class JogoViewModel extends ChangeNotifier {
  final JogoRepository _repository;

  JogoViewModel({JogoRepository? repository})
      : _repository = repository ?? JogoRepository();

  List<Jogo> _items = [];
  Jogo? _jogoSelecionado;
  bool _isLoading = false;
  String? _errorMessage;
  String _filtroNome = '';
  int _currentPage = 0;
  int _totalPages = 1;
  int _totalElements = 0;

  List<Jogo> get items => List.unmodifiable(_items);
  Jogo? get jogoSelecionado => _jogoSelecionado;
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

  Future<void> buscarPorId(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _jogoSelecionado = await _repository.buscarPorId(id);
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> criar(
    Jogo jogo, {
    required int plataformaId,
    required int estudioId,
    required int publisherId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.criar(
        jogo,
        plataformaId: plataformaId,
        estudioId: estudioId,
        publisherId: publisherId,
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
    Jogo jogo, {
    required int plataformaId,
    required int estudioId,
    required int publisherId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.atualizar(
        id,
        jogo,
        plataformaId: plataformaId,
        estudioId: estudioId,
        publisherId: publisherId,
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