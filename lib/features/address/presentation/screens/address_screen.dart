import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../logic/address_cubit.dart';
import '../../logic/address_state.dart';
import '../widgets/address_item_card.dart';

class AddressScreen extends StatelessWidget {
  const AddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final titleField = TextEditingController();
    final detailsField = TextEditingController();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "قائمة العناوين",

          style: getBoldStyle(fontSize: 20, color: ColorManager.gradientDark),
        ),
      ),
      body: SafeArea(
        child: BlocBuilder<AddressCubit, AddressState>(
          builder: (context, state) {
            final cubit = BlocProvider.of<AddressCubit>(context);
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Column(
                children: [
                  Text(
                    "اختر عنواناً وانطلق في تجربة تسوق تجمع بين السهولة والمتعة وكل اللي تحتاجه في مكان واحد",
                    style: getMediumStyle(fontSize: 14, color: Colors.black54),
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                  ),
                  SizedBox(height: 20.h),


                  Expanded(
                    child: ListView.separated(
                      itemCount: cubit.savedAddresses.length,
                      separatorBuilder: (_, __) => SizedBox(height: 12.h),
                      itemBuilder: (_, i) => AddressItemCard(
                        title: cubit.savedAddresses[i].title,
                        description: cubit.savedAddresses[i].description,
                      ),
                    ),
                  ),


                  if (cubit.isFormVisible)
                    Container(
                      margin: EdgeInsets.symmetric(vertical: 12.h),
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.r),

                        border: Border.all(color: ColorManager.gradientLight.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        children: [
                          TextField(
                            controller: titleField,
                            textDirection: TextDirection.rtl,
                            decoration: const InputDecoration(
                              hintText: "اسم العنوان (المنزل، العمل)",
                              hintTextDirection: TextDirection.rtl,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          TextField(
                            controller: detailsField,
                            textDirection: TextDirection.rtl,
                            decoration: const InputDecoration(
                              hintText: "تفاصيل العنوان بالكامل",
                              hintTextDirection: TextDirection.rtl,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          CustomButton(
                            text: "حفظ العنوان في القائمة",
                            backgroundColor: ColorManager.gradientDark,
                            textColor: Colors.white,
                            onPressed: () {
                              cubit.saveAddress(title: titleField.text, details: detailsField.text);
                              titleField.clear(); detailsField.clear();
                            },
                          ),
                        ],
                      ),
                    ),


                  CustomButton(
                    text: cubit.isFormVisible ? "إلغاء الإدخال" : "إضافة عنوان جديد",

                    backgroundColor: cubit.isFormVisible ? Colors.grey : ColorManager.gradientDark,
                    textColor: Colors.white,
                    onPressed: () => cubit.toggleForm(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
