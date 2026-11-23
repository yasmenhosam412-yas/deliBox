import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/widgets/custom_button.dart';
import '../logic/update_profile_cubit.dart';

class UpdateProfileScreen extends StatefulWidget {
  final String phoneNumber;

  const UpdateProfileScreen({super.key, required this.phoneNumber});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  String? selectedGender;

  @override
  void initState() {
    super.initState();
    // جلب البيانات فور الدخول للشاشة (من الكاش أولاً ثم السيرفر)
    context.read<UpdateProfileCubit>().getProfileData();
    phoneController.text = widget.phoneNumber;
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    ageController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "تعديل الملف الشخصي",
          style: getBoldStyle(fontSize: 18, color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_ios_rounded,
              color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocConsumer<UpdateProfileCubit, UpdateProfileState>(
        listener: (context, state) {
          if (state is UpdateProfileLoaded) {
            // تعبئة الحقول بالبيانات القادمة من الكاش أو السيرفر
            nameController.text = state.user['name']?.toString() ?? '';
            phoneController.text =
                state.user['phone']?.toString() ?? widget.phoneNumber;
            ageController.text = state.user['age']?.toString() ?? '';
            emailController.text = state.user['email']?.toString() ?? '';
            setState(() {
              selectedGender = state.user['gender'];
            });
          } else if (state is UpdateProfileSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("تم التحديث بنجاح"),
                backgroundColor: Colors.green,
              ),
            );
            // نرجع true لتنبيه صفحة ProfileScreen بضرورة إعادة جلب البيانات
            Navigator.pop(context, true);
          } else if (state is UpdateProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          bool isLoading = state is UpdateProfileLoading;

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              textDirection: TextDirection.rtl,
              children: [
                _buildLabel("اسم المستخدم"),
                _buildTextField(controller: nameController, hint: "الاسم"),
                SizedBox(height: 16.h),

                _buildLabel("رقم الهاتف"),
                _buildTextField(
                  controller: phoneController,
                  hint: "الهاتف",
                  keyboardType: TextInputType.phone,
                ),
                SizedBox(height: 16.h),

                _buildLabel("العمر"),
                _buildTextField(
                  controller: ageController,
                  hint: "العمر",
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 16.h),

                _buildLabel("الجنس"),
                DropdownButtonFormField<String>(
                  value: selectedGender,
                  decoration: _inputDecoration(),
                  items: const [
                    DropdownMenuItem(value: "ذكر", child: Text("ذكر")),
                    DropdownMenuItem(value: "أنثى", child: Text("أنثى")),
                  ],
                  onChanged: isLoading ? null : (val) {
                    setState(() => selectedGender = val);
                  },
                ),
                SizedBox(height: 16.h),

                _buildLabel("البريد الالكتروني"),
                _buildTextField(
                  controller: emailController,
                  hint: "الايميل",
                  keyboardType: TextInputType.emailAddress,
                ),
                SizedBox(height: 30.h),

                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: CustomButton(
                    text: isLoading ? "جاري الحفظ..." : "حفظ",
                    backgroundColor: ColorManager.gradientDark,
                    textColor: Colors.white,
                    // حل مشكلة VoidCallback: نمرر وظيفة فارغة بدلاً من null إذا كان isLoading true
                    onPressed: isLoading
                        ? () {}
                        : () {
                      context.read<UpdateProfileCubit>().updateProfile(
                        name: nameController.text.trim(),
                        phone: phoneController.text.trim(),
                        email: emailController.text.trim(),
                        age: ageController.text.trim(),
                        gender: selectedGender,
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLabel(String text) =>
      Padding(
        padding: EdgeInsets.only(bottom: 6.h),
        child: Text(
          text,
          style: getBoldStyle(fontSize: 14, color: Colors.black),
        ),
      );

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textDirection: TextDirection.rtl,
      decoration: _inputDecoration().copyWith(hintText: hint),
    );
  }

  InputDecoration _inputDecoration() =>
      InputDecoration(
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(
              color: ColorManager.gradientDark, width: 1.5),
        ),
      );
}