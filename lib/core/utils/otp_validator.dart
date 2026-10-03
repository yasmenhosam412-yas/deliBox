class OtpValidator {
  static String? validateOtp(String? value) {
    if (value == null || value.isEmpty) {
      return 'برجاء إدخال الكود كاملاً';
    }
    final regExp = RegExp(r'^[0-9]{6}$');
    if (!regExp.hasMatch(value)) {
      return 'كود التحقق يجب أن يكون 6 ارقام';
    }
    return null;
  }
}
