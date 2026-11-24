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
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  /// API values: `male` / `female`
  String? selectedGender;
  bool _filled = false;

  static const _genders = <String, String>{
    'male': 'ذكر',
    'female': 'أنثى',
  };

  @override
  void initState() {
    super.initState();
    phoneController.text = widget.phoneNumber;
    WidgetsBinding.instance.addPostFrameCallback((_) => _prefillFromCubit());
  }

  void _prefillFromCubit() {
    if (!mounted || _filled) return;
    final cubit = context.read<ProfileCubit>();
    final data = cubit.state is ProfileLoaded
        ? (cubit.state as ProfileLoaded).userData
        : cubit.userData;
    if (data.isEmpty && widget.phoneNumber.isEmpty) return;
    _applyUserData(data);
  }

  void _applyUserData(Map<String, dynamic> data) {
    if (_filled && data.isEmpty) return;

    final name = (data['name'] ?? data['full_name'] ?? '').toString();
    final phone =
        (data['phone'] ?? data['phone_number'] ?? widget.phoneNumber).toString();
    final age = (data['age'] ?? '').toString();
    final email = (data['email'] ?? '').toString();
    final genderRaw = (data['gender'] ?? '').toString().trim().toLowerCase();

    if (name.isNotEmpty) nameController.text = name;
    if (phone.isNotEmpty) phoneController.text = phone;
    if (age.isNotEmpty) ageController.text = age;
    if (email.isNotEmpty) emailController.text = email;

    if (genderRaw == 'male' || genderRaw == 'ذكر' || genderRaw == 'm') {
      selectedGender = 'male';
    } else if (genderRaw == 'female' ||
        genderRaw == 'أنثى' ||
        genderRaw == 'f') {
      selectedGender = 'female';
    }

    _filled = true;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    ageController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> _onSave() async {
    FocusScope.of(context).unfocus();

    final updateData = <String, dynamic>{};
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final age = ageController.text.trim();
    final email = emailController.text.trim();

    if (name.isNotEmpty) updateData['name'] = name;
    if (phone.isNotEmpty) updateData['phone'] = phone;
    if (age.isNotEmpty) updateData['age'] = age;
    if (selectedGender != null) updateData['gender'] = selectedGender;
    if (email.isNotEmpty) updateData['email'] = email;

    if (updateData.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('لا توجد بيانات لتحديثها'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    await context.read<ProfileCubit>().updateProfileData(updateData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'تعديل الملف الشخصي',
          style: getBoldStyle(fontSize: 18, color: ColorManager.gradientDark),
        ),
        iconTheme: const IconThemeData(color: ColorManager.gradientDark),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE8EEEE)),
        ),
      ),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listenWhen: (previous, current) =>
            current is ProfileUpdateSuccess || current is ProfileError,
        listener: (context, state) {
          if (state is ProfileUpdateSuccess) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('تم تحديث الملف الشخصي بنجاح'),
                  backgroundColor: ColorManager.primaryGreen,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            Navigator.pop(context);
          } else if (state is ProfileError) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                ),
              );
          }
        },
        builder: (context, state) {
          if (!_filled && state is ProfileLoaded) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _applyUserData(state.userData);
            });
          }

          final isLoading = state is ProfileLoading;

          return AbsorbPointer(
            absorbing: isLoading,
            child: Form(
              key: _formKey,
              child: ListView(
                padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
                children: [
                  _buildLabel('اسم المستخدم'),
                  SizedBox(height: 6.h),
                  _buildTextField(
                    controller: nameController,
                    hint: 'أدخل اسم المستخدم',
                  ),
                  SizedBox(height: 16.h),
                  _buildLabel('رقم الهاتف'),
                  SizedBox(height: 6.h),
                  _buildTextField(
                    controller: phoneController,
                    hint: 'رقم الهاتف',
                    keyboardType: TextInputType.phone,
                  ),
                  SizedBox(height: 16.h),
                  _buildLabel('العمر'),
                  SizedBox(height: 6.h),
                  _buildTextField(
                    controller: ageController,
                    hint: 'أدخل العمر',
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: 16.h),
                  _buildLabel('الجنس'),
                  SizedBox(height: 6.h),
                  DropdownButtonFormField<String>(
                    // Recreate once after profile prefill so initialValue applies.
                    key: ValueKey(_filled ? 'gender-ready' : 'gender-pending'),
                    initialValue: selectedGender,
                    hint: Text(
                      'اختر الجنس',
                      style: getRegularStyle(fontSize: 14, color: Colors.grey),
                    ),
                    decoration: _inputDecoration(),
                    dropdownColor: Colors.white,
                    items: _genders.entries
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() => selectedGender = value);
                    },
                  ),
                  SizedBox(height: 16.h),
                  _buildLabel('البريد الالكتروني'),
                  SizedBox(height: 6.h),
                  _buildTextField(
                    controller: emailController,
                    hint: 'البريد الالكتروني',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  SizedBox(height: 30.h),
                  SizedBox(
                    width: double.infinity,
                    height: 50.h,
                    child: CustomButton(
                      text: isLoading ? 'جاري الحفظ...' : 'حفظ',
                      backgroundColor: ColorManager.gradientDark,
                      textColor: Colors.white,
                      onPressed: isLoading ? () {} : _onSave,
                    ),
                  ),
                  if (isLoading) ...[
                    SizedBox(height: 16.h),
                    const Center(
                      child: CircularProgressIndicator(
                        color: ColorManager.gradientLight,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: getBoldStyle(fontSize: 14, color: ColorManager.titleColor),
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
      style: getRegularStyle(fontSize: 14, color: ColorManager.titleColor),
      decoration: _inputDecoration().copyWith(
        hintText: hint,
        hintStyle: getRegularStyle(fontSize: 14, color: Colors.grey),
      ),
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
        borderSide: const BorderSide(
          color: ColorManager.gradientDark,
          width: 1.5,
        ),
      ),
    );
  }
}
