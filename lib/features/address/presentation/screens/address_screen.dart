import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../auth/logic/auth_cubit.dart';
import '../../data/models/address_model.dart';
import '../../logic/address_cubit.dart';
import '../../logic/address_state.dart';
import '../widgets/address_item_card.dart';
import '../widgets/map_picker_screen.dart';
import '../widgets/no_address_prompt.dart';
import 'address_details_screen.dart';

class AddressScreen extends StatefulWidget {
  /// After login/OTP: user must pick an address and cannot go back.
  final bool fromAuth;

  const AddressScreen({super.key, this.fromAuth = false});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AddressCubit>().fetchAddresses();
  }

  Future<void> _editAddress(
    BuildContext context,
    AddressCubit cubit,
    AddressModel address,
  ) async {
    final String userPhone =
        context.read<AuthCubit>().phoneController.text.trim();

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: AddressDetailsScreen(
            latitude: address.latitude,
            longitude: address.longitude,
            phoneNumber: userPhone,
            existingAddress: address,
          ),
        ),
      ),
    );

    if (saved == true) {
      cubit.fetchAddresses();
    }
  }

  Future<void> _confirmDelete(AddressCubit cubit, AddressModel address) async {
    final addressId = address.id;
    if (addressId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            'حذف العنوان',
            style: getBoldStyle(fontSize: 18, color: ColorManager.gradientDark),
          ),
          content: Text(
            'هل تريد حذف "${address.addressLabel}"؟',
            style: getRegularStyle(fontSize: 14, color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                'إلغاء',
                style: getBoldStyle(fontSize: 14, color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                'حذف',
                style: getBoldStyle(fontSize: 14, color: ColorManager.error),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && mounted) {
      cubit.deleteAddress(addressId);
    }
  }

  Future<void> _addAddress(AddressCubit cubit) async {
    final String userPhone = context
        .read<AuthCubit>()
        .phoneController
        .text
        .trim();

    final LatLng? chosenLatLng = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MapPickerScreen()),
    );

    if (chosenLatLng != null && mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: cubit,
            child: AddressDetailsScreen(
              latitude: chosenLatLng.latitude,
              longitude: chosenLatLng.longitude,
              phoneNumber: userPhone,
              fromAuth: widget.fromAuth,
            ),
          ),
        ),
      );
      if (!widget.fromAuth) {
        cubit.fetchAddresses();
      }
    }
  }

  void _goHomeWithAddress(AddressCubit cubit) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      Routes.home,
      (route) => false,
      arguments: cubit,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Post-login address step must not return to OTP/login or leave a black screen.
      canPop: !widget.fromAuth,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          automaticallyImplyLeading: !widget.fromAuth,
          title: Text(
            "قائمة العناوين",
            style: getBoldStyle(fontSize: 20, color: ColorManager.gradientDark),
          ),
        ),
        body: SafeArea(
          child: BlocConsumer<AddressCubit, AddressState>(
            listenWhen: (_, current) =>
                current is AddressErrorState &&
                context.read<AddressCubit>().savedAddresses.isNotEmpty,
            listener: (context, state) {
              if (state is! AddressErrorState) return;
              UiUtils.showSnackBarError(context, state.message);
            },
            builder: (context, state) {
              final cubit = BlocProvider.of<AddressCubit>(context);
              final loadFailed =
                  cubit.savedAddresses.isEmpty && state is AddressErrorState;
              final noAddressYet =
                  cubit.savedAddresses.isEmpty &&
                  state is! AddressLoadingState &&
                  state is! AddressInitialState &&
                  state is! AddressErrorState;
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Column(
                  children: [
                    if (!noAddressYet && !loadFailed) ...[
                      Text(
                        widget.fromAuth
                            ? "اختر عنوان التوصيل للمتابعة إلى التطبيق"
                            : "اختر عنواناً وانطلق في تجربة تسوق تجمع بين السهولة والمتعة وكل اللي تحتاجه في مكان واحد",
                        style: getMediumStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                      ),
                      SizedBox(height: 20.h),
                    ],
                    Expanded(
                      child: cubit.savedAddresses.isEmpty &&
                              state is AddressErrorState
                          ? CustomErrorWidget(
                              title: 'تعذر تحميل العناوين',
                              message: state.message,
                              onRetry: cubit.fetchAddresses,
                            )
                          : cubit.savedAddresses.isEmpty &&
                                (state is AddressLoadingState ||
                                    state is AddressInitialState)
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: ColorManager.gradientDark,
                              ),
                            )
                          : cubit.savedAddresses.isEmpty
                              ? Center(
                                  child: NoAddressPrompt(
                                    onAddAddress: () => _addAddress(cubit),
                                  ),
                                )
                              : ListView.separated(
                                  itemCount: cubit.savedAddresses.length,
                                  separatorBuilder: (_, __) =>
                                      SizedBox(height: 12.h),
                                  itemBuilder: (_, i) {
                                    final address = cubit.savedAddresses[i];
                                    return AddressItemCard(
                                      label: address.addressLabel,
                                      isDefault: address.isDefault,
                                      onMakePrimary: address.isDefault
                                          ? null
                                          : () => cubit.setPrimaryAddress(
                                                address,
                                              ),
                                      onTap: () {
                                        cubit.selectActiveAddress(address);
                                        if (widget.fromAuth) {
                                          _goHomeWithAddress(cubit);
                                        } else if (Navigator.of(context)
                                            .canPop()) {
                                          Navigator.of(context).pop();
                                        } else {
                                          _goHomeWithAddress(cubit);
                                        }
                                      },
                                      onEdit: widget.fromAuth
                                          ? null
                                          : () => _editAddress(
                                                context,
                                                cubit,
                                                address,
                                              ),
                                      onDelete: address.id == null
                                          ? null
                                          : () => _confirmDelete(cubit, address),
                                      details:
                                          """
${address.cityName ?? ''}
${address.regionName ?? ''}
${address.streetDetails}
""",
                                    );
                                  },
                                ),
                    ),
                    if (state is! AddressErrorState &&
                        (cubit.savedAddresses.isNotEmpty ||
                            state is AddressLoadingState ||
                            state is AddressInitialState)) ...[
                      SizedBox(height: 16.h),
                      CustomButton(
                        text: "إضافة عنوان جديد",
                        backgroundColor: ColorManager.gradientDark,
                        textColor: Colors.white,
                        onPressed: () => _addAddress(cubit),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
