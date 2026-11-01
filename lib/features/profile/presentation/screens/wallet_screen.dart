import 'package:flutter/material.dart';

import '../../../../core/resources/color_manager.dart';


class WalletScreen extends StatelessWidget {
  const WalletScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.textWhite,
      appBar: AppBar(
        backgroundColor: ColorManager.textWhite,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'المحفظة',
          style: TextStyle(
            color: ColorManager.backgroundBlack,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: ColorManager.backgroundBlack, size: 20),
          onPressed: () => Navigator.pop(context), // متوافق مع RouteGenerator
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: ColorManager.gradientDark,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'لديك 65.0 نقطة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ColorManager.backgroundBlack,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '65.0 نقطة تعادل 0.65 جنيه',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 20),

            // زر استبدال النقاط
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.gradientDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  // يمكنك إضافة التنقل هنا عبر RouteGenerator لاحقاً
                },
                child: Text(
                  'استبدال النقاط',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.textWhite,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),

            // عنوان رصيد المحفظة
            Text(
              'رصيد المحفظة',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ColorManager.backgroundBlack,
              ),
            ),
            const SizedBox(height: 16),

            // دائرة الرصيد
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.shade100, // أو لون خفيف من ColorManager
                border: Border.all(color: Colors.grey.shade200, width: 2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '0.0',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: ColorManager.gradientDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'جنيه',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColorManager.backgroundBlack,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),

            // زر معاملات المحفظة
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.gradientDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  // التنقل لصفحة المعاملات عبر RouteGenerator
                  // Navigator.pushNamed(context, Routes.transactionsRoute);
                },
                child: Text(
                  'معاملات المحفظة',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.textWhite,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // زر شحن المحفظة
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.gradientDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  // التنقل لصفحة الشحن عبر RouteGenerator
                  // Navigator.pushNamed(context, Routes.chargeWalletRoute);
                },
                child: Text(
                  'شحن المحفظة',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.textWhite,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}