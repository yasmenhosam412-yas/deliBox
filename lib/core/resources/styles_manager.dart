import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'font_manager.dart';


TextStyle _getTextStyle(double fontSize, FontWeight fontWeight, Color color) {
  return TextStyle(
    fontSize: fontSize.sp,
    fontFamily: FontConstants.fontFamily,
    fontWeight: fontWeight,
    color: color,
  );
}


TextStyle getLightStyle({double fontSize = 14, required Color color}) {
  return _getTextStyle(fontSize, FontWeightManager.light, color);
}


TextStyle getRegularStyle({double fontSize = 16, required Color color}) {
  return _getTextStyle(fontSize, FontWeightManager.regular, color);
}


TextStyle getMediumStyle({double fontSize = 18, required Color color}) {
  return _getTextStyle(fontSize, FontWeightManager.medium, color);
}


TextStyle getSemiBoldStyle({double fontSize = 20, required Color color}) {
  return _getTextStyle(fontSize, FontWeightManager.semibold, color);
}


TextStyle getBoldStyle({double fontSize = 24, required Color color}) {
  return _getTextStyle(fontSize, FontWeightManager.bold, color);
}
