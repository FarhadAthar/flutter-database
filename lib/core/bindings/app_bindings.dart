import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/data/local/database_helper.dart';
import 'package:flutter_application_1/data/repositories/user_repository.dart';
import 'package:flutter_application_1/features/home/viewmodels/home_view_model.dart';
import 'package:flutter_application_1/models/data_model.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AppBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UserRepository>(
      () => UserRepository(
        hiveBox: Hive.box<DataModel>(AppConstants.dataBoxName),
        databaseHelper: DatabaseHelper.instance,
      ),
      fenix: true,
    );

    Get.lazyPut<HomeViewModel>(
      () => HomeViewModel(repository: Get.find<UserRepository>()),
      fenix: true,
    );
  }
}
