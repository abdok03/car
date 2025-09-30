// ignore_for_file: prefer_const_constructors

import 'dart:async';

import 'package:get/get.dart';

class HomeController extends GetxController implements GetxService {
  bool isLoading = false;

  void changShimmer() {
    Timer(Duration(seconds: 2), () {
      isLoading = true;
      update();
    });
  }
}

class ExploreController extends GetxController implements GetxService {
  bool load = false;

  void shimmer() {
    Timer(
      Duration(seconds: 2),
      () {
        load = true;
        update();
      },
    );
  }
}
