import 'package:delivery_man_app/controllers/Client/client_controller.dart';
import 'package:delivery_man_app/controllers/Client/timer_service.dart';
import 'package:delivery_man_app/providers/StartingSettings_providers/get_starting_settings_provider.dart';
import 'package:delivery_man_app/repositories/starting_settings_repository.dart';
import 'package:delivery_man_app/services/networking/starting_settings_api_service.dart';
import 'package:get/get.dart';

class StartingSettingsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StartingSettingsApiService>(
        () => StartingSettingsApiServiceImpWithHttp(
              clientController: Get.find<HttpClientService>(),
              timerService: Get.find<TimerService>(),
            ));
    Get.lazyPut<StartingSettingsRepository>(() => StartingSettingsRepository(
        startingSettingsApiService: Get.find(), networkInfo: Get.find()));
    Get.lazyPut<GetStartingSettingsProvider>(
      () => GetStartingSettingsProvider(Get.find()),
    );
  }
}
