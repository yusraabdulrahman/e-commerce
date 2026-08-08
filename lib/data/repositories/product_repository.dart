import '../../core/constants/api_constants.dart';
import '../models/product_model.dart';
import '../services/api_client.dart';

class ProductRepository {
  final ApiClient _apiClient;

  ProductRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<List<Product>> fetchAllProducts() async {
    final response = await _apiClient.get(ApiConstants.products);
    return _parseProductList(response);
  }

  Future<List<Product>> fetchProductsByCategory(String category) async {
    final response = await _apiClient.get(ApiConstants.productsByCategory(category));
    return _parseProductList(response);
  }

  Future<List<String>> fetchCategories() async {
    final response = await _apiClient.get(ApiConstants.categories);
    if (response is List) {
      return response.map((e) => e.toString()).toList();
    }
    return [];
  }

  Future<Product> fetchProductById(int id) async {
    final response = await _apiClient.get(ApiConstants.productById(id));
    if (response is Map<String, dynamic>) {
      return Product.fromJson(response);
    }
    throw ApiException('Product not found.');
  }

  List<Product> _parseProductList(dynamic response) {
    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList();
    }
    return [];
  }
}
