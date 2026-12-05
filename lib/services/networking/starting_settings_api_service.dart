import 'package:delivery_man_app/models/StartingSettings/starting_settings_model.dart';
import 'package:delivery_man_app/services/networking/api_config/api_methods.dart';
import '../../controllers/Client/client_controller.dart';
import '../../controllers/Client/timer_service.dart';

abstract class StartingSettingsApiService {
  Future<StartingSettingsModel> getStartingSettingsApi(
      {required String token});
}

class StartingSettingsApiServiceImpWithHttp
    implements StartingSettingsApiService {
  final HttpClientService clientController;
  final TimerService timerService;

  StartingSettingsApiServiceImpWithHttp({
    required this.clientController,
    required this.timerService,
  });

  @override
  Future<StartingSettingsModel> getStartingSettingsApi(
      {required String token}) async {
    clientController.reOpenSecondaryClient();

    final response =
        await ApiMethodsDelivery.getRequest<StartingSettingsModel>(
      urlPath: 'mobile/home/startingSettings',
      token: token,
      client: clientController.secondaryClient,
      timerService: timerService,
      isGlobalTimer: false,
      fromJson: StartingSettingsModel.fromJson,
    );

    return response;
  }
}
