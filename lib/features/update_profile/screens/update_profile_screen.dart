import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../profile/logic/profile_cubit.dart';
import '../profile_setup.dart';

class UpdateProfileScreen extends StatefulWidget {
  final String phoneNumber;
  final Map<String, dynamic>? initialUserData;

  /// Right after login: this page is first, then the address step.
  final bool fromAuth;

  /// User may leave without saving. Not a required gate.
  final bool allowSkip;

  const UpdateProfileScreen({
    super.key,
    required this.phoneNumber,
    this.initialUserData,
    this.fromAuth = false,
    this.allowSkip = false,
  });

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  /// API values: `male` / `female`
  String? selectedGender;
  bool _filled = false;
  bool _isSaving = false;
  bool _left = false;

  static const _genders = <String, String>{
    'male': 'ذكر',
    'female': 'أنثى',
  };

  @override
  void initState() {
    super.initState();
    phoneController.text = widget.phoneNumber;

    final initial = widget.initialUserData;
    if (initial != null && initial.isNotEmpty) {
      _applyUserData(initial);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => _loadProfile());
  }

  /// Always hits Get Profile so fields show the latest server data.
  void _loadProfile() {
    if (!mounted) return;
    final cubit = context.read<ProfileCubit>();

    final cached = _userDataFromCubit(cubit);
    if (cached.isNotEmpty) {
      _applyUserData(cached);
    }

    cubit.getProfileData();
  }

  Map<String, dynamic> _userDataFromCubit(ProfileCubit cubit) {
    final state = cubit.state;
    if (state is ProfileLoaded) {
      return Map<String, dynamic>.from(state.userData);
    }
    if (state is ProfileUpdateSuccess) {
      return Map<String, dynamic>.from(state.userData);
    }
    return cubit.userData;
  }

  String _readString(dynamic value) {
    if (value == null) return '';
    final text = value.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return '';
    return text;
  }

  void _applyUserData(Map<String, dynamic> raw) {
    if (raw.isEmpty) return;

    // Unwrap if a full API envelope was passed by mistake.
    final data = (raw['data'] is Map)
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : raw;

    final name = _readString(data['name'] ?? data['full_name']);
    final phone = _readString(data['phone'] ?? data['phone_number']);
    final email = _readString(data['email']);
    final genderRaw = _readString(data['gender']).toLowerCase();

    nameController.text = name;
    phoneController.text =
        phone.isNotEmpty ? phone : widget.phoneNumber;
    emailController.text = email;

    if (genderRaw == 'male' || genderRaw == 'ذكر' || genderRaw == 'm') {
      selectedGender = 'male';
    } else if (genderRaw == 'female' ||
        genderRaw == 'أنثى' ||
        genderRaw == 'f') {
      selectedGender = 'female';
    } else {
      selectedGender = null;
    }

    _filled = true;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> _onSave() async {
    FocusScope.of(context).unfocus();

    final updateData = <String, dynamic>{};
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final email = emailController.text.trim();

    if (name.isNotEmpty) updateData['name'] = name;
    if (phone.isNotEmpty) updateData['phone'] = phone;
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

    setState(() => _isSaving = true);
    await context.read<ProfileCubit>().updateProfileData(updateData);
    if (mounted) setState(() => _isSaving = false);
  }

  Future<void> _leave({required bool skipped}) async {
    if (_left || !mounted) return;
    _left = true;
    if (skipped && widget.allowSkip) {
      await ProfileSetup.markSkipped();
    }
    if (!mounted) return;

    if (widget.fromAuth) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        Routes.address,
        (route) => false,
        arguments: const {'fromAuth': true},
      );
      return;
    }

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFirstStep = widget.allowSkip || widget.fromAuth;

    return PopScope(
      canPop: !widget.fromAuth,
      onPopInvokedWithResult: (didPop, _) {
        if (widget.fromAuth && !didPop) {
          _leave(skipped: true);
          return;
        }
        if (didPop && widget.allowSkip && !_left) {
          ProfileSetup.markSkipped();
        }
      },
      child: Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          isFirstStep ? 'كمّل بياناتك' : 'تعديل الملف الشخصي',
          style: getBoldStyle(fontSize: 18, color: ColorManager.gradientDark),
        ),
        leading: widget.fromAuth
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                onPressed: () => _leave(skipped: true),
              )
            : null,
        iconTheme: const IconThemeData(color: ColorManager.gradientDark),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE8EEEE)),
        ),
      ),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listenWhen: (previous, current) =>
            current is ProfileUpdateSuccess ||
            current is ProfileError ||
            current is ProfileLoaded,
        listener: (context, state) {
          if (state is ProfileLoaded) {
            // Always refresh fields from Get Profile response.
            _applyUserData(state.userData);
            if (widget.fromAuth &&
                ProfileSetup.readName(state.userData).isNotEmpty) {
              _leave(skipped: false);
            }
            return;
          }

          if (state is ProfileUpdateSuccess) {
            _applyUserData(state.userData);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('تم تحديث الملف الشخصي بنجاح'),
                  backgroundColor: ColorManager.primaryGreen,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            _leave(skipped: false);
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
          final isLoadingProfile = state is ProfileLoading && !_filled;
          final isBusy = _isSaving;

          if (isLoadingProfile) {
            return const Center(
              child: CircularProgressIndicator(
                color: ColorManager.gradientLight,
              ),
            );
          }

          return AbsorbPointer(
            absorbing: isBusy,
            child: Form(
              key: _formKey,
              child: ListView(
                padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
                children: [
                  if (isFirstStep) ...[
                    Text(
                      'كمّل بياناتك قبل ما تتفرج على المنتجات وتعمل طلب. تقدر تتخطى الخطوة دي وتكمّلها بعدين.',
                      style: getRegularStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 20.h),
                  ],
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
                  _buildLabel('الجنس'),
                  SizedBox(height: 6.h),
                  DropdownButtonFormField<String>(
                    key: ValueKey(
                      _filled ? 'gender-$selectedGender' : 'gender-pending',
                    ),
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
                      text: isBusy ? 'جاري الحفظ...' : 'حفظ',
                      backgroundColor: ColorManager.gradientDark,
                      textColor: Colors.white,
                      onPressed: isBusy ? () {} : _onSave,
                    ),
                  ),
                  if (widget.allowSkip) ...[
                    SizedBox(height: 8.h),
                    TextButton(
                      onPressed: isBusy ? null : () => _leave(skipped: true),
                      child: Text(
                        'تخطي',
                        style: getBoldStyle(
                          fontSize: 15,
                          color: ColorManager.gradientDark,
                        ),
                      ),
                    ),
                  ],
                  if (isBusy) ...[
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
