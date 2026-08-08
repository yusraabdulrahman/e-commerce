import 'package:flutter/foundation.dart';
import '../data/models/product_model.dart';
import '../data/repositories/product_repository.dart';
import '../data/services/api_client.dart';

enum LoadStatus { initial, loading, success, error }

/// Drives the Home screen: the full product catalogue, the category
/// list, the currently selected category, and the search query. Filtering
/// and searching happen client-side against the already-fetched list,
/// which keeps the UI instant and avoids refetching on every keystroke.
class ProductProvider extends ChangeNotifier {
  final ProductRepository _repository;

  ProductProvider({ProductRepository? repository})
      : _repository = repository ?? ProductRepository();

  LoadStatus _status = LoadStatus.initial;
  String? _errorMessage;
  List<Product> _allProducts = [];
  List<String> _categories = [];
  String? _selectedCategory; // null = "All"
  String _searchQuery = '';

  LoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  List<String> get categories => _categories;
  String? get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  /// The list the UI should actually render: category-filtered and
  /// search-filtered on top of the full catalogue.
  List<Product> get visibleProducts {
    Iterable<Product> result = _allProducts;

    if (_selectedCategory != null) {
      result = result.where((p) => p.category == _selectedCategory);
    }

    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.trim().toLowerCase();
      result = result.where((p) => p.title.toLowerCase().contains(query));
    }

    return result.toList();
  }

  Future<void> loadInitialData() async {
    _status = LoadStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.fetchAllProducts(),
        _repository.fetchCategories(),
      ]);
      _allProducts = results[0] as List<Product>;
      _categories = results[1] as List<String>;
      _status = LoadStatus.success;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = LoadStatus.error;
    } catch (_) {
      _errorMessage = 'Could not load products. Please try again.';
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> refresh() => loadInitialData();

  void selectCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }
}
