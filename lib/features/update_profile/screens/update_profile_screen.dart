import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../profile/logic/profile_cubit.dart';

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
          icon: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state is ProfileUpdateSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("تم تحديث الملف الشخصي بنجاح"), backgroundColor: Colors.green),
            );
            Navigator.pop(context);
          } else if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          bool isLoading = state is ProfileLoading;

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              textDirection: TextDirection.rtl,
              children: [

                _buildLabel("اسم المستخدم"),
                SizedBox(height: 6.h),
                _buildTextField(controller: nameController, hint: "أدخل اسم المستخدم"),
                SizedBox(height: 16.h),

                _buildLabel("رقم الهاتف"),
                SizedBox(height: 6.h),
                _buildTextField(
                  controller: phoneController,
                  hint: "رقم الهاتف",
                  keyboardType: TextInputType.phone,
                ),
                SizedBox(height: 16.h),

                _buildLabel("العمر"),
                SizedBox(height: 6.h),
                _buildTextField(
                  controller: ageController,
                  hint: "أدخل العمر",
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 16.h),

                _buildLabel("الجنس"),
                SizedBox(height: 6.h),
                DropdownButtonFormField<String>(
                  initialValue: selectedGender,
                  hint: Text("اختر الجنس", style: getRegularStyle(fontSize: 14, color: Colors.grey)),
                  decoration: _inputDecoration(),
                  dropdownColor: Colors.white,
                  items: const [
                    DropdownMenuItem(value: "ذكر", child: Text("ذكر")),
                    DropdownMenuItem(value: "أنثى", child: Text("أنثى")),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedGender = value;
                    });
                  },
                ),
                SizedBox(height: 16.h),

                _buildLabel("البريد الالكتروني"),
                SizedBox(height: 6.h),
                _buildTextField(
                  controller: emailController,
                  hint: "البريد الالكتروني",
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
                    onPressed: isLoading
                        ? () {}
                        : () {
                      final Map<String, dynamic> updateData = {};
                      if (nameController.text.isNotEmpty) updateData['name'] = nameController.text.trim();
                      if (phoneController.text.isNotEmpty) updateData['phone'] = phoneController.text.trim();
                      if (ageController.text.isNotEmpty) updateData['age'] = ageController.text.trim();
                      if (selectedGender != null) updateData['gender'] = selectedGender;
                      if (emailController.text.isNotEmpty) updateData['email'] = emailController.text.trim();

                      context.read<ProfileCubit>().updateProfileData(updateData);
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

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: getBoldStyle(fontSize: 14, color: Colors.black),
      textDirection: TextDirection.rtl,
    );
  }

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

  InputDecoration _inputDecoration() {
    return InputDecoration(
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
        borderSide: const BorderSide(color: ColorManager.gradientDark, width: 1.5),
      ),
    );
  }
}