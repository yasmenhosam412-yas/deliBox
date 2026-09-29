class AppValidator {

  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'من فضلك أدخل رقم الهاتف';
    }

    final regExp = RegExp(r'^01[0125][0-9]{8}$');
    if (!regExp.hasMatch(value)) {
      return 'رقم الهاتف غير صحيح (مثال: 01xxxxxxxxx)';
    }
    return null;
  }


  static String? validateOtp(String? value) {
    if (value == null || value.isEmpty) {
      return 'برجاء إدخال الكود كاملاً';
    }
    return null;
  }
}
