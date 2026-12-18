import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/repositories/home_repository.dart';

/// Default [HomeRepository] implementation backed by [ApiClient].
class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<bool> checkApiHealth() async {
    final response = await _apiClient.get<dynamic>(ApiEndpoints.health);
    final statusCode = response.statusCode ?? 0;
    return statusCode >= 200 && statusCode < 300;
  }
}
