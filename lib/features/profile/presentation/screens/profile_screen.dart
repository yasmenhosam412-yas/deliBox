import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../../address/logic/address_cubit.dart';
import '../../../auth/logic/auth_cubit.dart';
import '../../logic/profile_cubit.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "الملف الشخصي",
          style: getBoldStyle(fontSize: 20, color: ColorManager.gradientDark),
        ),
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          final cubit = context.read<ProfileCubit>();
          Map<String, dynamic> userData = cubit.userData;
          if (state is ProfileLoaded) {
            userData = state.userData;
          } else if (state is ProfileUpdateSuccess) {
            userData = state.userData;
          }

          final phone = (userData['phone'] ?? userData['phone_number'] ?? '')
              .toString();

          return Padding(
            padding: EdgeInsets.fromLTRB(
              16.w,
              12.h,
              16.w,
              120.h + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              textDirection: TextDirection.rtl,
              children: [
                _buildProfileItem(
                  icon: Icons.person_outline_rounded,
                  title: "تعديل الملف الشخصي",
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      Routes.updateProfile,
                      arguments: {
                        'cubit': cubit,
                        'phoneNumber': phone,
                        'userData': Map<String, dynamic>.from(userData),
                      },
                    );
                  },
                ),
                SizedBox(height: 12.h),

                _buildProfileItem(
                  icon: Icons.receipt_long_outlined,
                  title: "طلباتي",
                  onTap: () {
                    Navigator.pushNamed(context, Routes.orders);
                  },
                ),
                SizedBox(height: 12.h),

                _buildProfileItem(
                  icon: Icons.location_on_outlined,
                  title: "قائمة العناوين",
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      Routes.address,
                      arguments: {'cubit': context.read<AddressCubit>()},
                    );
                  },
                ),
                SizedBox(height: 12.h),
                _buildProfileItem(
                  icon: Icons.logout_rounded,
                  title: "تسجيل الخروج",
                  color: Colors.red,
                  onTap: () => _logout(context),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: EdgeInsets.symmetric(horizontal: 28.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56.w,
                  height: 56.w,
                  decoration: BoxDecoration(
                    color: ColorManager.error.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.logout_rounded,
                    color: ColorManager.error,
                    size: 28.sp,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'تسجيل الخروج',
                  style: getBoldStyle(
                    fontSize: 18,
                    color: ColorManager.gradientDark,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'هل تريد تسجيل الخروج من الحساب؟',
                  textAlign: TextAlign.center,
                  style: getRegularStyle(
                    fontSize: 14,
                    color: ColorManager.subtitleColor,
                  ),
                ),
                SizedBox(height: 22.h),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: ColorManager.gradientDark,
                          side: const BorderSide(color: Color(0xFFE1EBE4)),
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Text(
                          'إلغاء',
                          style: getBoldStyle(
                            fontSize: 14,
                            color: ColorManager.gradientDark,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorManager.error,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Text(
                          'خروج',
                          style: getBoldStyle(fontSize: 14, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    if (confirmed != true || !context.mounted) return;

    await context.read<AuthCubit>().logout();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      Routes.login,
      (route) => false,
    );
  }

  Widget _buildProfileItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            Icon(icon, color: color ?? ColorManager.gradientDark, size: 22),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                style: getBoldStyle(
                  fontSize: 15,
                  color: color ?? Colors.black,
                ),
                textDirection: TextDirection.rtl,
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}