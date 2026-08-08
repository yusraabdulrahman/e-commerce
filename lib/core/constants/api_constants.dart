/// Central place for every Fake Store API endpoint.
/// Keeping these in one file means a base-URL change is a one-line edit.
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://fakestoreapi.com';

  static const String products = '$baseUrl/products';
  static const String categories = '$baseUrl/products/categories';
  static String productsByCategory(String category) =>
      '$baseUrl/products/category/$category';
  static String productById(int id) => '$baseUrl/products/$id';

  static const String login = '$baseUrl/auth/login';
  static const String users = '$baseUrl/users';
  static String userById(int id) => '$baseUrl/users/$id';
}
