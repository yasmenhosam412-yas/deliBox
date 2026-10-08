import 'package:flutter/material.dart';
import '../../../../core/widgets/home_app_bar.dart';
import '../../../../core/widgets/home_categories.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          // 1. شريط البحث وصورة العرض الإعلانية
          HomeAppBar(),

          // 2. قائمة الأقسام الثلاثة الدائرية البارزة بالظلال
          HomeCategories(),

          // هنا لاحقاً في الأيام القادمة سنضيف كروت المحلات (Store Cards List)
        ],
      ),
    );
  }
}
