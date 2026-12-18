import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../home/presentation/tabs/home_tab.dart';
import '../../data/models/city_model.dart';
import '../../data/models/region_model.dart';

class AddressFormWidget extends StatelessWidget {
  final List<CityModel> cities;
  final List<RegionModel> regions;
  final CityModel? selectedCity;
  final RegionModel? selectedRegion;
  final ValueChanged<CityModel?> onCityChanged;
  final ValueChanged<RegionModel?> onRegionChanged;
  final String selectedLabel;
  final ValueChanged<String> onLabelChanged;
  final TextEditingController phoneController;
  final TextEditingController landmarkController;
  final TextEditingController streetController;
  final TextEditingController buildingController;
  final TextEditingController floorController;
  final TextEditingController apartmentController;
  final VoidCallback onSubmit;
  final bool isLoading;
  final String submitText;

  const AddressFormWidget({
    super.key,
    required this.cities,
    required this.regions,
    required this.selectedCity,
    required this.selectedRegion,
    required this.onCityChanged,
    required this.onRegionChanged,
    required this.selectedLabel,
    required this.onLabelChanged,
    required this.phoneController,
    required this.landmarkController,
    required this.streetController,
    required this.buildingController,
    required this.floorController,
    required this.apartmentController,
    required this.onSubmit,
    required this.isLoading,
    this.submitText = "حفظ العنوان",
  });

  /// The two address titles the user can pick from.
  static const String homeLabel = "المنزل";
  static const String workLabel = "العمل";

  static const Color _titleColor = Color(0xFF1B2B24);
  static const Color _subtitleColor = Color(0xFF6B7A72);
  static const Color _fieldFill = Color(0xFFF4F7F5);
  static const Color _fieldBorder = Color(0xFFE1E8E4);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLocationBanner(),
                    SizedBox(height: 16.h),
                    _buildSection(
                      icon: Icons.map_rounded,
                      title: "المدينة والمنطقة",
                      children: [
                        _buildLabel("المدينة *"),
                        _buildDropdown<CityModel>(
                          value: selectedCity,
                          hint: "اختر المدينة",
                          items: cities,
                          itemLabel: (c) => c.name,
                          onChanged: onCityChanged,
                        ),
                        _buildLabel("المنطقة *"),
                        _buildDropdown<RegionModel>(
                          value: selectedRegion,
                          hint: "اختر المنطقة",
                          items: regions,
                          itemLabel: (r) => r.name,
                          onChanged: onRegionChanged,
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    _buildSection(
                      icon: Icons.home_work_rounded,
                      title: "بيانات العنوان",
                      children: [
                        _buildLabel("مسمى العنوان *"),
                        _buildLabelRadios(),
                        SizedBox(height: 16.h),
                        CustomTextField(
                          controller: phoneController,
                          label: "رقم الهاتف *",
                          hintText: "01xxxxxxxxx",
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone_iphone_rounded,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.right,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                        SizedBox(height: 16.h),
                        CustomTextField(
                          controller: streetController,
                          label: "الشارع",
                          hintText: "اسم الشارع",
                          prefixIcon: Icons.signpost_outlined,
                          textInputAction: TextInputAction.next,
                        ),
                        SizedBox(height: 16.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: CustomTextField(
                                controller: buildingController,
                                label: "المبنى",
                                hintText: "رقم المبنى",
                                prefixIcon: Icons.apartment_rounded,
                                textInputAction: TextInputAction.next,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: CustomTextField(
                                controller: floorController,
                                label: "الطابق",
                                hintText: "رقم الطابق",
                                prefixIcon: Icons.layers_outlined,
                                textInputAction: TextInputAction.next,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                        CustomTextField(
                          controller: landmarkController,
                          label: "علامة مميزة",
                          hintText: "بجوار مسجد...",
                          prefixIcon: Icons.flag_outlined,
                          textInputAction: TextInputAction.done,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          _buildBottomBar(context),
        ],
      ),
    );
  }

  Widget _buildLocationBanner() {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: ColorManager.gradientLight.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: ColorManager.gradientLight.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: const BoxDecoration(
              color: ColorManager.gradientDark,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.location_on_rounded,
              color: Colors.white,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "تم تحديد موقعك على الخريطة",
                  style: getBoldStyle(fontSize: 14, color: _titleColor),
                ),
                SizedBox(height: 2.h),
                Text(
                  "أكمل بيانات العنوان ليصلك الطلب بسهولة",
                  style: getRegularStyle(fontSize: 12, color: _subtitleColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: ColorManager.gradientDark, size: 22.sp),
              SizedBox(width: 8.w),
              Text(
                title,
                style: getBoldStyle(fontSize: 16, color: _titleColor),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Divider(color: _fieldBorder, height: 20.h),
          ...children,
        ],
      ),
    );
  }

  /// Home / Work radio selector for the address title.
  Widget _buildLabelRadios() {
    return RadioGroup<String>(
      groupValue: selectedLabel,
      onChanged: (value) {
        if (value != null) onLabelChanged(value);
      },
      child: Row(
        children: [
          Expanded(
            child: _buildLabelOption(
              value: homeLabel,
              icon: Icons.home_rounded,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _buildLabelOption(
              value: workLabel,
              icon: Icons.work_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabelOption({required String value, required IconData icon}) {
    final selected = selectedLabel == value;

    return InkWell(
      onTap: () => onLabelChanged(value),
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: selected
              ? ColorManager.gradientLight.withValues(alpha: 0.14)
              : _fieldFill,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: selected ? ColorManager.gradientDark : _fieldBorder,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Radio<String>(
              value: value,
              activeColor: ColorManager.gradientDark,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            Icon(
              icon,
              size: 20.sp,
              color: selected ? ColorManager.gradientDark : _subtitleColor,
            ),
            SizedBox(width: 6.w),
            Text(
              value,
              style: getBoldStyle(
                fontSize: 14,
                color: selected ? ColorManager.gradientDark : _titleColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(text, style: getBoldStyle(fontSize: 14, color: _titleColor)),
    );
  }

  Widget _buildDropdown<T>({
    required T? value,
    required String hint,
    required List<T> items,
    required String Function(T) itemLabel,
    required ValueChanged<T?> onChanged,
  }) {
    OutlineInputBorder border(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: DropdownButtonFormField<T>(
        key: ValueKey(value),
        initialValue: value,
        isExpanded: true,
        borderRadius: BorderRadius.circular(14.r),
        dropdownColor: Colors.white,
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: ColorManager.gradientDark,
          size: 26.sp,
        ),
        hint: Text(
          hint,
          style: getRegularStyle(fontSize: 15, color: const Color(0xFF9AA7A0)),
        ),
        style: getMediumStyle(fontSize: 16, color: _titleColor),
        decoration: InputDecoration(
          filled: true,
          fillColor: _fieldFill,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 14.h,
          ),
          border: border(_fieldBorder),
          enabledBorder: border(_fieldBorder),
          focusedBorder: border(ColorManager.gradientDark, width: 1.6),
        ),
        items: items
            .map(
              (item) => DropdownMenuItem<T>(
                value: item,
                child: Text(
                  itemLabel(item),
                  style: getRegularStyle(fontSize: 15, color: _titleColor),
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final underNav = !keyboardOpen && HomeTab.covers(context);
    final bottom = 12.h +
        MediaQuery.paddingOf(context).bottom +
        (underNav ? 110.h : 0);

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, bottom),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: CustomButton(
        text: isLoading ? "جاري الحفظ..." : submitText,
        backgroundColor: ColorManager.gradientDark,
        textColor: Colors.white,
        onPressed: isLoading ? () {} : onSubmit,
      ),
    );
  }
}
