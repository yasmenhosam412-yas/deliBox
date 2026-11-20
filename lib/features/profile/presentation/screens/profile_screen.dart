import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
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
          Map<String, dynamic> userData = {};
          if (state is ProfileLoaded) {
            userData = state.userData;
          }

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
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
                        'cubit': context.read<ProfileCubit>(),
                        'phoneNumber': userData['phone'] ?? '',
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
                    Navigator.pushNamed(context, Routes.address);
                  },
                ),
                SizedBox(height: 12.h),

                // 3. المحفظة
                _buildProfileItem(
                  icon: Icons.account_balance_wallet_outlined,
                  title: "المحفظة",
                  onTap: () {
                    Navigator.pushNamed(context, Routes.wallet);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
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
            Icon(icon, color: ColorManager.gradientDark, size: 22),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                style: getBoldStyle(fontSize: 15, color: Colors.black),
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