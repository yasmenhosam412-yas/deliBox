import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/utils/ui_utils.dart';

class ImagePickerSection extends StatelessWidget {
  final File? selectedImage;
  final Function(File) onImageSelected;

  const ImagePickerSection({
    super.key,
    required this.selectedImage,
    required this.onImageSelected,
  });

  Future<void> _processImage(
    BuildContext parentContext,
    BuildContext sheetContext,
    ImageSource source,
  ) async {
    Navigator.of(sheetContext, rootNavigator: true).pop();
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 40,
      );

      if (pickedFile != null) {
        onImageSelected(File(pickedFile.path));
      }
    } catch (_) {
      if (parentContext.mounted) {
        UiUtils.showSnackBarError(
          parentContext,
          "تعذر فتح الكاميرا أو المعرض، حاول مرة أخرى",
        );
      }
    }
  }

  void _showPickerOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (BuildContext bc) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: Wrap(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.photo_library_rounded, color: ColorManager.primaryGreen),
                  title: Text('اختيار من معرض الصور (Gallery)', style: getMediumStyle(fontSize: 15, color: ColorManager.gradientDark)),
                  onTap: () => _processImage(context, bc, ImageSource.gallery),
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt_rounded, color: ColorManager.primaryGreen),
                  title: Text('التقاط صورة فورية (Camera)', style: getMediumStyle(fontSize: 15, color: ColorManager.gradientDark)),
                  onTap: () => _processImage(context, bc, ImageSource.camera),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("مطلوب", style: getRegularStyle(fontSize: 12, color: Colors.redAccent)),
            Text("صورة المنتج أو الروشتة الطبية *", style: getBoldStyle(fontSize: 14, color: ColorManager.gradientDark)),
          ],
        ),
        SizedBox(height: 8.h),
        GestureDetector(

          onTap: () => _showPickerOptions(context),
          child: Container(
            width: double.infinity,
            height: 120.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: ColorManager.primaryGreen.withValues(alpha: 0.4)),
            ),
            child: selectedImage == null
                ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_rounded, color: ColorManager.gradientLight, size: 32),
                SizedBox(height: 6.h),
                Text("اضغط هنا لإرفاق صورة أو تصوير الروشتة", style: getBoldStyle(fontSize: 14, color: ColorManager.gradientDark)),
                Text("يتم ضغط الحجم تلقائياً لراحة السيرفر", style: getRegularStyle(fontSize: 11, color: Colors.grey)),
              ],
            )
                : ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: Image.file(selectedImage!, fit: BoxFit.cover),
            ),
          ),
        ),
      ],
    );
  }
}
