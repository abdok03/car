import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginController extends GetxController implements GetxService {
  TextEditingController emali = TextEditingController();
  TextEditingController password = TextEditingController();

  bool showPassword = true;

  void showOfPassword() {
    showPassword = !showPassword;
    update();
  }
}
