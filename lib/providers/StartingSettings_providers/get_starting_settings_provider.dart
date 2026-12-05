import 'package:dartz/dartz.dart';
import 'package:delivery_man_app/models/StartingSettings/starting_settings_model.dart';
import 'package:delivery_man_app/repositories/starting_settings_repository.dart';
import '../../shared/errors/failures.dart';

class GetStartingSettingsProvider {
  final StartingSettingsRepository startingSettingsRepository;

  GetStartingSettingsProvider(this.startingSettingsRepository);

  Future<Either<FailureDelivery, StartingSettingsModel>> call(
      {required String token}) async {
    return await startingSettingsRepository.getStartingSettings(token: token);
  }
}
