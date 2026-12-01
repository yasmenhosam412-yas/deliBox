import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';

class _HatlyOption {
  final String title;
  final String subtitle;
  final IconData icon;

  const _HatlyOption({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

const _options = <_HatlyOption>[
  _HatlyOption(
    title: 'هاتلي من مكان',
    subtitle:
        'اطلب من أي صيدلية، سوبرماركت، مطعم أو متجر وسيصلك حتى باب البيت',
    icon: Icons.store_mall_directory_rounded,
  ),
  _HatlyOption(
    title: 'هاتلي من مكان ل مكان',
    subtitle: 'أتريد توصيل طرد أو أغراض من مكان لآخر؟ نحن نكلف المندوب بنقله',
    icon: Icons.local_shipping_rounded,
  ),
  _HatlyOption(
    title: 'وصل لمكان',
    subtitle: 'مهمة توصيل سريعة لغرض أو أوراق أو مستندات تخصك',
    icon: Icons.delivery_dining_rounded,
  ),
];

class HatlyServicesScreen extends StatelessWidget {
  const HatlyServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "خدمة هاتلي",
          style: getBoldStyle(fontSize: 20, color: ColorManager.gradientDark),
        ),
        iconTheme: const IconThemeData(color: ColorManager.gradientDark),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
          itemCount: _options.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: EdgeInsets.only(bottom: 24.h),
                child: Text(
                  'اختر نوع الخدمة التي تحتاجها وسنقوم بتلبيتها فوراً:',
                  style: getMediumStyle(fontSize: 14, color: Colors.grey),
                ),
              );
            }

            final option = _options[index - 1];
            return Padding(
              padding: EdgeInsets.only(bottom: 16.h),
              child: _buildServiceCard(
                context,
                title: option.title,
                subtitle: option.subtitle,
                icon: option.icon,
                onTap: () => _navigateToCustomOrder(context, option.title),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildServiceCard(
      BuildContext context, {
        required String title,
        required String subtitle,
        required IconData icon,
        required VoidCallback onTap,
      }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: const Color(0xFFFBFBFB),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: ColorManager.primaryGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: ColorManager.primaryGreen, size: 28),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                textDirection: TextDirection.rtl,
                children: [
                  Text(
                    title,
                    style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: getRegularStyle(fontSize: 12, color: Colors.grey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.arrow_back_ios_rounded
                  : Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToCustomOrder(BuildContext context, String title) {
    Navigator.pushNamed(
      context,
      Routes.customOrder,
      arguments: {'title': title},
    );
  }
}