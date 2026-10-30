import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/resources/color_manager.dart';
import '../../logic/profile_cubit.dart';


class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProfileCubit()..getProfileData(),
      child: const ProfileView(),
    );
  }
}

class ProfileView extends StatefulWidget {
  const ProfileView({Key? key}) : super(key: key);

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _ageController;
  late TextEditingController _genderController;
  late TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _ageController = TextEditingController();
    _genderController = TextEditingController();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _ageController.dispose();
    _genderController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.textWhite,
      appBar: AppBar(
        backgroundColor: ColorManager.textWhite,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'تعديل الملف الشخصي',
          style: TextStyle(
            color: ColorManager.backgroundBlack,
            fontWeight: FontWeight.bold,
            fontSize: 18,

          ),
        ),
        iconTheme: IconThemeData(color: ColorManager.backgroundBlack),
      ),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state is ProfileUpdateSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: ColorManager.gradientDark,
              ),
            );
          } else if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ProfileLoading) {
            return Center(
              child: CircularProgressIndicator(
                color: ColorManager.gradientDark,
              ),
            );
          }

          if (state is ProfileLoaded) {
            _nameController.text = state.userData['name'] ?? '';
            _phoneController.text = state.userData['phone'] ?? '';
            _ageController.text = state.userData['age']?.toString() ?? '';
            _genderController.text = state.userData['gender'] ?? '';
            _emailController.text = state.userData['email'] ?? '';
          }

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  _buildCustomTextField(
                    label: 'اسم المستخدم',
                    controller: _nameController,
                  ),
                  const SizedBox(height: 16),
                  _buildCustomTextField(
                    label: 'رقم الهاتف',
                    controller: _phoneController,
                    readOnly: true,
                  ),
                  const SizedBox(height: 16),
                  _buildCustomTextField(
                    label: 'العمر',
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  _buildCustomTextField(
                    label: 'الجنس',
                    controller: _genderController,
                    suffixIcon: Icons.arrow_drop_down,
                  ),
                  const SizedBox(height: 16),
                  _buildCustomTextField(
                    label: 'البريد الالكتروني',
                    controller: _emailController,
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorManager.gradientDark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          context.read<ProfileCubit>().updateProfileData(
                            name: _nameController.text,
                            email: _emailController.text,
                            phone: _phoneController.text,
                          );
                        }
                      },
                      child: Text(
                        'حفظ التعديلات',
                        style: TextStyle(
                          fontSize: 16,
                          color: ColorManager.textWhite,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCustomTextField({
    required String label,
    required TextEditingController controller,
    bool readOnly = false,
    TextInputType? keyboardType,
    IconData? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: ColorManager.backgroundBlack,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: keyboardType,
          textAlign: TextAlign.right,
          decoration: InputDecoration(
            suffixIcon: suffixIcon != null ? Icon(suffixIcon, color: ColorManager.backgroundBlack) : null,
            filled: true,
            fillColor: ColorManager.textWhite,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: ColorManager.backgroundBlack),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: ColorManager.backgroundBlack),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: ColorManager.gradientDark, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}