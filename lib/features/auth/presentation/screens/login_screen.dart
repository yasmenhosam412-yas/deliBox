import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../../../core/utils/validator.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      backgroundColor: ColorManager.primaryGreen,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(

            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [

                  Text(
                    "مرحبًا",
                    style: getBoldStyle(fontSize: 32, color: ColorManager.textWhite),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 12.h),


                  Text(
                    "ادخل رقم الهاتف",
                    style: getLightStyle(fontSize: 16, color: ColorManager.textWhite),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 40.h),


                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: CustomTextField(
                      controller: _phoneController,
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
                      textColor: ColorManager.primaryGreen,
                      onPressed: () {

                        if (_formKey.currentState!.validate()) {


                          UiUtils.showLoadingDialog(context, message: "جاري التحقق وإرسال الكود...");

                          Future.delayed(const Duration(seconds: 2), () {
                            if (context.mounted) {
                              UiUtils.hideLoadingDialog(context);


                            }
                          });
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
    );
  }
}
