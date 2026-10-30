import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../../../core/utils/validator.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../logic/auth_cubit.dart';
import '../../logic/auth_state.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final authCubit = BlocProvider.of<AuthCubit>(context);

    return Scaffold(
      backgroundColor: ColorManager.primaryGreen,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: getGradientBackground(),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: BlocListener<AuthCubit, AuthState>(
                listener: (context, state) {
                  if (state is AuthLoading) {
                    UiUtils.showLoadingDialog(context, message: "جاري التحقق وإرسال الكود...");
                  }
                  if (state is AuthSuccess) {
                    UiUtils.hideLoadingDialog(context);
                    Navigator.pushNamed(
                      context,
                      Routes.otp,
                      arguments: authCubit.phoneController.text,
                    );
                  }
                  if (state is AuthError) {
                    UiUtils.hideLoadingDialog(context);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error)));
                  }
                },
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("مرحبًا", style: getBoldStyle(fontSize: 32, color: ColorManager.textWhite)),
                      SizedBox(height: 12.h),
                      Text("ادخل رقم الهاتف", style: getLightStyle(fontSize: 16, color: ColorManager.textWhite)),
                      SizedBox(height: 40.h),


                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        child: CustomTextField(
                          controller: authCubit.phoneController,
                          hintText: "01xxxxxxxxx",
                          keyboardType: TextInputType.phone,
                          validator: AppValidator.validatePhoneNumber,
                        ),
                      ),
                      SizedBox(height: 24.h),


                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        child: CustomButton(
                          text: "تسجيل دخول",
                          backgroundColor: Colors.white,
                          textColor: ColorManager.gradientLight,
                          onPressed: () {
                            Navigator.pushNamed(context, Routes.otp ,  arguments: authCubit.phoneController.text);
                            if (formKey.currentState!.validate()) {
                              authCubit.sendOtp();
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
