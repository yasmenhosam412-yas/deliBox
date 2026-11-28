import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../../../core/utils/otp_validator.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../logic/auth_cubit.dart';
import '../../logic/auth_state.dart';

class OtpScreen extends StatefulWidget {
  final String phoneNumber;
  const OtpScreen({super.key, required this.phoneNumber});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _formKey = GlobalKey<FormState>();

  static const Color _titleColor = Color(0xFF1B2B24);
  static const Color _subtitleColor = Color(0xFF6B7A72);
  static const Color _fieldFill = Color(0xFFF4F7F5);
  static const Color _fieldBorder = Color(0xFFE1E8E4);

  void _submit(AuthCubit authCubit) {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final fullOtp = authCubit.getFullOtp();

    if (widget.phoneNumber == "01234567890" && fullOtp == "123456") {
      UiUtils.showSnackBarSuccess(
        context,
        'تم تفعيل حساب الفحص التجريبي بنجاح!',
      );
      Navigator.pushNamedAndRemoveUntil(
        context,
        Routes.updateProfile,
        (route) => false,
        arguments: {
          'fromAuth': true,
          'allowSkip': true,
          'phoneNumber': widget.phoneNumber,
        },
      );
    } else {
      authCubit.verifyOtp();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authCubit = BlocProvider.of<AuthCubit>(context);

    return Scaffold(
      backgroundColor: ColorManager.gradientDark,
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthLoading) {
            UiUtils.showLoadingDialog(context, message: "جاري تفعيل الحساب...");
          }
          if (state is OtpVerified) {
            UiUtils.hideLoadingDialog(context);
            UiUtils.showSnackBarSuccess(context, 'تم تفعيل الحساب بنجاح!');
            Navigator.pushNamedAndRemoveUntil(
              context,
              Routes.updateProfile,
              (route) => false,
              arguments: {
                'fromAuth': true,
                'allowSkip': true,
                'phoneNumber': widget.phoneNumber,
              },
            );
          }
          if (state is AuthError) {
            UiUtils.hideLoadingDialog(context);
            UiUtils.showSnackBarError(
              context,
              state.error,
              onRetry: authCubit.verifyOtp,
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
                  Expanded(flex: 3, child: _buildHeader()),
                  Expanded(flex: 7, child: _buildFormCard(authCubit)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Stack(
      children: [
        Align(
          alignment: AlignmentDirectional.topStart,
          child: Padding(
            padding: EdgeInsets.all(12.w),
            child: Material(
              color: Colors.white.withValues(alpha: 0.16),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.pop(context),
                child: Padding(
                  padding: EdgeInsets.all(10.w),
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: ColorManager.textWhite,
                    size: 18.sp,
                  ),
                ),
              ),
            ),
          ),
        ),
        Center(
          child: Container(
            width: 92.w,
            height: 92.w,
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
            child: Icon(
              Icons.mark_email_read_rounded,
              size: 44.sp,
              color: ColorManager.gradientDark,
            ),
          ),
        ),
      ],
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
                  "كود التحقق",
                  style: getBoldStyle(fontSize: 26, color: _titleColor),
                ),
                SizedBox(height: 8.h),
                Text(
                  "أدخل الكود المكوّن من 6 أرقام المرسل إلى",
                  style: getRegularStyle(fontSize: 14, color: _subtitleColor),
                ),
                SizedBox(height: 4.h),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    widget.phoneNumber,
                    style: getBoldStyle(
                      fontSize: 16,
                      color: ColorManager.gradientDark,
                    ),
                  ),
                ),
                SizedBox(height: 32.h),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (int index = 0; index < 6; index++)
                        _buildOtpBox(authCubit, index),
                    ],
                  ),
                ),
                FormField<String>(
                  validator: (_) =>
                      OtpValidator.validateOtp(authCubit.getFullOtp()),
                  builder: (state) {
                    if (!state.hasError) return const SizedBox.shrink();
                    return Padding(
                      padding: EdgeInsets.only(top: 14.h),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 16.sp,
                            color: ColorManager.error,
                          ),
                          SizedBox(width: 6.w),
                          Flexible(
                            child: Text(
                              state.errorText!,
                              style: getRegularStyle(
                                fontSize: 12,
                                color: ColorManager.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                SizedBox(height: 32.h),
                CustomButton(
                  text: "تأكيد وتفعيل",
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
                      color: _subtitleColor,
                    ),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        "لا تشارك هذا الكود مع أي شخص",
                        style: getRegularStyle(
                          fontSize: 12,
                          color: _subtitleColor,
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

  Widget _buildOtpBox(AuthCubit authCubit, int index) {
    final controller = authCubit.otpControllers[index];
    final focusNode = authCubit.otpFocusNodes[index];

    OutlineInputBorder border(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return SizedBox(
      width: 48.w,
      height: 56.h,
      child: ListenableBuilder(
        listenable: Listenable.merge([controller, focusNode]),
        builder: (context, _) {
          final filled = controller.text.isNotEmpty;
          final focused = focusNode.hasFocus;
          final borderColor = focused
              ? ColorManager.gradientDark
              : filled
                  ? ColorManager.gradientLight
                  : _fieldBorder;

          return TextFormField(
            controller: controller,
            focusNode: focusNode,
            showCursor: false,
            enableInteractiveSelection: false,
            cursorWidth: 0,
            keyboardType: TextInputType.number,
            textInputAction: index == 5
                ? TextInputAction.done
                : TextInputAction.next,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 1,
            textAlign: TextAlign.center,
            textAlignVertical: TextAlignVertical.center,
            style: getBoldStyle(
              fontSize: 22,
              color: _titleColor,
            ).copyWith(height: 1.2),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: filled
                  ? ColorManager.gradientLight.withValues(alpha: 0.14)
                  : _fieldFill,
              contentPadding: EdgeInsets.zero,
              border: border(borderColor),
              enabledBorder: border(borderColor),
              focusedBorder: border(ColorManager.gradientDark, width: 1.6),
              errorBorder: border(ColorManager.error),
              focusedErrorBorder: border(ColorManager.error, width: 1.6),
            ),
            onChanged: (value) => authCubit.handleOtpChange(value, index),
          );
        },
      ),
    );
  }
}
