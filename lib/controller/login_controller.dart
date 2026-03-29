import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginController extends GetxController {
  late final TextEditingController usernameEditingController;
  var username = ''.obs;
  var isEnabled = false.obs;

  @override
  void onInit() {
    super.onInit();
    usernameEditingController = TextEditingController();
  }

  @override
  void onClose() {
    usernameEditingController.dispose();
    super.onClose();
  }

  void onFieldChange(String value) {
    username = RxString(value);
    username.value.length > 2
        ? isEnabled = RxBool(true)
        : isEnabled = RxBool(false);
    update();
  }

  void clearUsernameField() {
    isEnabled = RxBool(false);
    usernameEditingController.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    update();
  }
}
