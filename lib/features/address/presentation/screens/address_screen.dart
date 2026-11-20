import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../auth/logic/auth_cubit.dart';
import '../../logic/address_cubit.dart';
import '../../logic/address_state.dart';
import '../widgets/address_item_card.dart';
import '../widgets/map_picker_screen.dart';
import 'address_details_screen.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AddressCubit>().fetchAddresses();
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
                    child: cubit.savedAddresses.isEmpty &&
                            state is AddressErrorState
                        ? CustomErrorWidget(
                            title: 'تعذر تحميل العناوين',
                            message: state.message,
                            onRetry: cubit.fetchAddresses,
                          )
                        : cubit.savedAddresses.isEmpty
                        ? Center(
                            child: Text(
                              "لا توجد عناوين مسجلة حالياً",
                              style: getRegularStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: cubit.savedAddresses.length,
                            separatorBuilder: (_, __) => SizedBox(height: 12.h),
                            itemBuilder: (_, i) {
                              final address = cubit.savedAddresses[i];
                              return InkWell(
                                onTap: () {
                                  cubit.selectActiveAddress(address);
                                  Navigator.pushNamedAndRemoveUntil(
                                    context,
                                    Routes.home,
                                    (route) => false,
                                  );
                                },
                                child: AddressItemCard(
                                  label: address.addressLabel,
                                  details:
                                      """
${address.cityName ?? ''}
${address.regionName ?? ''}
${address.streetDetails}
""",
                                ),
                              );
                            },
                          ),
                  ),

                  SizedBox(height: 16.h),

                  CustomButton(
                    text: "إضافة عنوان جديد",
                    backgroundColor: ColorManager.gradientDark,
                    textColor: Colors.white,
                    onPressed: () async {
                      final String userPhone = context
                          .read<AuthCubit>()
                          .phoneController
                          .text
                          .trim();

                      final LatLng? chosenLatLng = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MapPickerScreen(),
                        ),
                      );

                      if (chosenLatLng != null && context.mounted) {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BlocProvider.value(
                              value: cubit,
                              child: AddressDetailsScreen(
                                latitude: chosenLatLng.latitude,
                                longitude: chosenLatLng.longitude,
                                phoneNumber: userPhone,
                              ),
                            ),
                          ),
                        );
                        cubit.fetchAddresses();
                      }
                    },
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
