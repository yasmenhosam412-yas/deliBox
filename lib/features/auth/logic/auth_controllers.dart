import 'package:flutter/material.dart';

class AuthControllers {

  static final TextEditingController phoneController = TextEditingController();


  static final TextEditingController otpController = TextEditingController();


  static void disposeAll() {
    phoneController.clear();
    otpController.clear();
  }
}
