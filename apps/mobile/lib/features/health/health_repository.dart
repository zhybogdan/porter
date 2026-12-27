import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:porter_api/porter_api.dart';

import '../../api/api_client.dart';

final healthRepositoryProvider = Provider<HealthRepository>(
  (ref) => HealthRepository(ref.watch(apiClientProvider).getHealthApi()),
);

/// The latest answer. Invalidate it to ask again.
final healthProvider = FutureProvider.autoDispose<Health>(
  (ref) => ref.watch(healthRepositoryProvider).check(),
);

/// What the app can say about the backend.
enum Health { ok, databaseDown, unreachable }

/// Asks the API whether it is alive.
///
/// The screen gets a [Health] and never sees HTTP: status codes and dio's
/// exceptions stop here.
class HealthRepository {
  const HealthRepository(this._api);

  final HealthApi _api;

  Future<Health> check() async {
    try {
      final response = await _api.healthControllerCheck();
      return response.data?.status == HealthReportStatusEnum.ok
          ? Health.ok
          : Health.databaseDown;
    } on DioException catch (error) {
      // The API answers 503 when it is up and its database is not.
      return error.response?.statusCode == 503
          ? Health.databaseDown
          : Health.unreachable;
    }
  }
}
