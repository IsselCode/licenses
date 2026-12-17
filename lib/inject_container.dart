import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:licenses/core/services/navigation_service.dart';
import 'package:licenses/core/services/reg_exp_service.dart';
import 'package:licenses/core/services/toast_service.dart';
import 'package:licenses/src/controllers/authentication_controller.dart';
import 'package:licenses/src/controllers/licenses_controller.dart';
import 'package:licenses/src/models/auth_model.dart';
import 'package:licenses/src/models/licenses_model.dart';

GetIt locator = GetIt.instance;

Future<void> injectContainer() async {

  locator.registerLazySingleton(
    () => NavigationService(initialPage: AppPage.splash),
  );
  locator.registerLazySingleton(() => ToastService(),);
  locator.registerLazySingleton(() => FormFieldValidationService(),);

  // Services
  locator.registerLazySingleton(() => FirebaseAuth.instance,);
  locator.registerLazySingleton(() => FirebaseFirestore.instance,);

  // Controllers
  locator.registerLazySingleton(() => AuthenticationController(authModel: locator()),);
  locator.registerLazySingleton(() => LicensesController(licensesModel: locator()),);

  // Modelo
  locator.registerLazySingleton(() => AuthModel(firebaseAuth: locator()),);
  locator.registerLazySingleton(() => LicensesModel(firestore: locator()),);

}
