import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../data/models/city_model.dart';
import '../../data/models/region_model.dart';

class AddressFormWidget extends StatelessWidget {
  final List<CityModel> cities;
  final List<RegionModel> regions;
  final CityModel? selectedCity;
  final RegionModel? selectedRegion;
  final ValueChanged<CityModel?> onCityChanged;
  final ValueChanged<RegionModel?> onRegionChanged;
  final TextEditingController labelController;
  final TextEditingController phoneController;
  final TextEditingController landmarkController;
  final TextEditingController streetController;
  final TextEditingController buildingController;
  final TextEditingController floorController;
  final TextEditingController apartmentController;
  final VoidCallback onSubmit;
  final bool isLoading;

  const AddressFormWidget({
    super.key,
    required this.cities,
    required this.regions,
    required this.selectedCity,
    required this.selectedRegion,
    required this.onCityChanged,
    required this.onRegionChanged,
    required this.labelController,
    required this.phoneController,
    required this.landmarkController,
    required this.streetController,
    required this.buildingController,
    required this.floorController,
    required this.apartmentController,
    required this.onSubmit,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        textDirection: TextDirection.rtl,
        children: [
          // المدينة
          _buildLabel("المدينة *"),
          SizedBox(height: 6.h),
          DropdownButtonFormField<CityModel>(
            value: selectedCity,
            hint: Text("اختر المدينة", style: getRegularStyle(fontSize: 14, color: Colors.grey)),
            decoration: _inputDecoration(),
            items: cities.map((city) {
              return DropdownMenuItem(
                value: city,
                child: Text(city.name, style: getRegularStyle(fontSize: 14, color: Colors.black87)),
              );
            }).toList(),
            onChanged: onCityChanged,
          ),
          SizedBox(height: 16.h),

          // المنطقة
          _buildLabel("المنطقة *"),
          SizedBox(height: 6.h),
          DropdownButtonFormField<RegionModel>(
            value: selectedRegion,
            hint: Text("اختر المنطقة", style: getRegularStyle(fontSize: 14, color: Colors.grey)),
            decoration: _inputDecoration(),
            items: regions.map((region) {
              return DropdownMenuItem(
                value: region,
                child: Text(region.name, style: getRegularStyle(fontSize: 14, color: Colors.black87)),
              );
            }).toList(),
            onChanged: onRegionChanged,
          ),
          SizedBox(height: 16.h),


          _buildLabel("مسمى العنوان * (مثل: المنزل، العمل)"),
          SizedBox(height: 6.h),
          _buildTextField(controller: labelController, hint: "المنزل"),
          SizedBox(height: 16.h),


          _buildLabel("رقم الهاتف *"),
          SizedBox(height: 6.h),
          _buildTextField(controller: phoneController, hint: "01205179358", keyboardType: TextInputType.phone),
          SizedBox(height: 16.h),


          _buildLabel("علامة مميزة"),
          SizedBox(height: 6.h),
          _buildTextField(controller: landmarkController, hint: "بجوار مسجد..."),
          SizedBox(height: 16.h),


          _buildLabel("الشارع"),
          SizedBox(height: 6.h),
          _buildTextField(controller: streetController, hint: "اسم الشارع"),
          SizedBox(height: 16.h),


          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildLabel("المبنى"),
                    SizedBox(height: 6.h),
                    _buildTextField(controller: buildingController, hint: "رقم المبنى"),
                  ],
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildLabel("الطابق"),
                    SizedBox(height: 6.h),
                    _buildTextField(controller: floorController, hint: "رقم الطابق"),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 30.h),

          SizedBox(
            width: double.infinity,
            child: CustomButton(
              text: isLoading ? "جاري الحفظ..." : "حفظ العنوان",
              backgroundColor: ColorManager.gradientDark,
              textColor: Colors.white,
              onPressed: isLoading ? () {} : onSubmit,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: getBoldStyle(fontSize: 14, color: ColorManager.gradientDark),
      textDirection: TextDirection.rtl,
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String hint, TextInputType keyboardType = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textDirection: TextDirection.rtl,
      decoration: _inputDecoration().copyWith(
        hintText: hint,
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
        borderSide: const BorderSide(color: ColorManager.primaryGreen, width: 1.5),
      ),
    );
  }
}