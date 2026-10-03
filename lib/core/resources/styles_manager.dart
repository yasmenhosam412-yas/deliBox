import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'font_manager.dart';
import 'color_manager.dart';

Decoration getGradientBackground() {
  return const BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        ColorManager.gradientDark,
        ColorManager.gradientLight,
        ColorManager.gradientDark,
      ],
      stops: [0.0, 0.5, 1.0],
    ),
  );
}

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
