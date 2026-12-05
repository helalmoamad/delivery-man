import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:delivery_man_app/models/StartingSettings/starting_settings_model.dart';
import 'package:delivery_man_app/services/networking/starting_settings_api_service.dart';
import '../shared/errors/failures.dart';
import '../shared/network_info/network_info.dart';
import 'repo_network_request.dart';

class StartingSettingsRepository {
  final StartingSettingsApiService startingSettingsApiService;
  final NetworkInfo networkInfo;

  StartingSettingsRepository(
      {required this.startingSettingsApiService, required this.networkInfo});

  Future<Either<FailureDelivery, StartingSettingsModel>> getStartingSettings(
      {required String token}) async {
    return RepoNetworkRequest.makeNetworkRequest<StartingSettingsModel>(
      networkInfo: networkInfo,
      request: () =>
          startingSettingsApiService.getStartingSettingsApi(token: token),
    );
  }
}
