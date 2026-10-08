import 'package:flutter/material.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/resources/color_manager.dart';

class CartTab extends StatelessWidget {
  const CartTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text("سلة المشتريات 🛍️", style: getBoldStyle(fontSize: 22, color: ColorManager.gradientDark)),
    );
  }
}
