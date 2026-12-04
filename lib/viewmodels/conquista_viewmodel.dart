import 'package:flutter/foundation.dart';
import '../models/conquista.dart';
import '../repositories/conquista_repository.dart';

class ConquistaViewModel extends ChangeNotifier {
  final ConquistaRepository _repository;

  ConquistaViewModel({ConquistaRepository? repository})
      : _repository = repository ?? ConquistaRepository();

  List<Conquista> _items = [];
  bool _isLoading = false;
  String? _errorMessage;
  int? _jogoIdAtual;
  int _currentPage = 0;
  int _totalPages = 1;
  int _totalElements = 0;

  List<Conquista> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int? get jogoIdAtual => _jogoIdAtual;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalElements => _totalElements;

  Future<void> carregarPorJogo(
    int jogoId, {
    int page = 0,
    int size = 10,
    String sort = 'titulo',
  }) async {
    _jogoIdAtual = jogoId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _repository.listarPorJogo(
        jogoId,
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

  Future<bool> criar(Conquista conquista) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.criar(conquista);
      if (_jogoIdAtual != null) {
        await carregarPorJogo(_jogoIdAtual!, page: 0);
      } else {
        _isLoading = false;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> atualizar(int id, Conquista conquista) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.atualizar(id, conquista);
      if (_jogoIdAtual != null) {
        await carregarPorJogo(_jogoIdAtual!, page: _currentPage);
      } else {
        _isLoading = false;
        notifyListeners();
      }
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
      if (_jogoIdAtual != null) {
        await carregarPorJogo(_jogoIdAtual!, page: _currentPage);
      } else {
        _isLoading = false;
        notifyListeners();
      }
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