import 'package:flutter/material.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/resources/color_manager.dart';

class FavoriteTab extends StatelessWidget {
  const FavoriteTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text("المحلات المفضلة ❤️", style: getBoldStyle(fontSize: 22, color: ColorManager.gradientDark)),
    );
  }
}
