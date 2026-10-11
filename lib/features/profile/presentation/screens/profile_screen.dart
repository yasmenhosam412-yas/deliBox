import 'package:flutter/material.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/resources/color_manager.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text("حسابي الشخصي 👤", style: getBoldStyle(fontSize: 22, color: ColorManager.gradientDark)),
    );
  }
}
