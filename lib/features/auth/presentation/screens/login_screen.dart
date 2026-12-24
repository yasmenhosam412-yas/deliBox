import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  void _submit(AuthCubit authCubit) {
    FocusScope.of(context).unfocus();
    final phone = AppValidator.normalizePhoneNumber(
      authCubit.phoneController.text,
    );
    authCubit.phoneController.text = phone;
    if (phone == "01234567890") {}
    if (_formKey.currentState!.validate()) {
      if (phone == "01234567890") {
        Navigator.pushNamed(
          context,
          Routes.otp,
          arguments: authCubit.phoneController.text,
        );
      } else {
        authCubit.sendOtp();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authCubit = BlocProvider.of<AuthCubit>(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        SystemNavigator.pop();
      },
      child: Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: ColorManager.gradientDark,
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthLoading) {
            UiUtils.showLoadingDialog(
              context,
              message: "جاري التحقق وإرسال الكود...",
            );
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
            UiUtils.showSnackBarError(
              context,
              state.error,
              onRetry: authCubit.sendOtp,
            );
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: getGradientBackground(),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Expanded(flex: 4, child: _buildHeader()),
                  Expanded(flex: 6, child: _buildFormCard(authCubit)),
                ],
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildHeader() {
    return Center(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 104.w,
              height: 104.w,
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/logo_1.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.delivery_dining_rounded,
                    size: 48.sp,
                    color: ColorManager.gradientDark,
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              "DeliBox",
              style: getBoldStyle(fontSize: 28, color: ColorManager.textWhite),
            ),
            SizedBox(height: 4.h),
            Text(
              "توصيل سريع.. وخدمة موثوقة",
              style: getRegularStyle(
                fontSize: 14,
                color: ColorManager.textWhite.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormCard(AuthCubit authCubit) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 30,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24.w,
          32.h,
          24.w,
          24.h + MediaQuery.of(context).padding.bottom,
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "مرحبًا بك 👋",
                  style: getBoldStyle(fontSize: 26, color: ColorManager.titleColor),
                ),
                SizedBox(height: 8.h),
                Text(
                  "أدخل رقم هاتفك لتسجيل الدخول، وسنرسل لك كود تحقق.",
                  style: getRegularStyle(fontSize: 14, color:  ColorManager.subtitleColor),
                ),
                SizedBox(height: 32.h),
                Text(
                  "رقم الهاتف",
                  style: getBoldStyle(fontSize: 14, color:  ColorManager.titleColor),
                ),
                SizedBox(height: 8.h),
                _buildPhoneField(authCubit),
                SizedBox(height: 28.h),
                CustomButton(
                  text: "تسجيل الدخول",
                  backgroundColor: ColorManager.gradientDark,
                  textColor: Colors.white,
                  onPressed: () => _submit(authCubit),
                ),
                SizedBox(height: 20.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 16.sp,
                      color:  ColorManager.subtitleColor,
                    ),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        "بياناتك آمنة ومحمية",
                        style: getRegularStyle(
                          fontSize: 12,
                          color:  ColorManager.subtitleColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneField(AuthCubit authCubit) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: CustomTextField(
        controller: authCubit.phoneController,
        hintText: "01xxxxxxxxx",
        keyboardType: TextInputType.phone,
        textInputAction: TextInputAction.done,
        prefixIcon: Icons.phone_iphone_rounded,
        autofillHints: const [AutofillHints.telephoneNumber],
        inputFormatters: [EgyptianPhoneInputFormatter()],
        onFieldSubmitted: (_) => _submit(authCubit),
        validator: AppValidator.validatePhoneNumber,
      ),
    );
  }
}
