import '../models/models.dart';
import '../services/api_service.dart';

/// Coordinates authentication actions requested by the views.
class AuthController {
  User? get currentUser => Api.currentUser;

  Future<Map<String, dynamic>> login(String email, String password) =>
      Api.login(email, password);

  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) => Api.register(name, email, password);

  Future<void> logout() => Api.logout();
}
