import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/resources/color_manager.dart';
import '../../../core/resources/styles_manager.dart';
import '../../../core/widgets/error_widget.dart';
import '../../address/data/models/address_model.dart';
import '../../address/logic/address_cubit.dart';
import '../../address/logic/address_state.dart';
import '../../address/presentation/widgets/no_address_prompt.dart';

/// Opens a bottom sheet listing the user's saved addresses.
///
/// Completes with the chosen [AddressModel], or `null` if the sheet was
/// dismissed or the user chose to add a new address instead.
Future<AddressModel?> showCheckoutAddressSheet(
  BuildContext context, {
  required VoidCallback onAddAddress,
}) {
  final addressCubit = context.read<AddressCubit>();
  // Refresh so newly added addresses show up without leaving the cart.
  addressCubit.fetchAddresses();

  return showModalBottomSheet<AddressModel>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => BlocProvider.value(
      value: addressCubit,
      child: _CheckoutAddressSheet(
        onAddAddress: () {
          Navigator.pop(sheetContext);
          onAddAddress();
        },
      ),
    ),
  );
}

class _CheckoutAddressSheet extends StatelessWidget {
  final VoidCallback onAddAddress;

  const _CheckoutAddressSheet({required this.onAddAddress});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
        child: SafeArea(
          top: false,
          child: BlocBuilder<AddressCubit, AddressState>(
            builder: (context, state) {
              final cubit = context.read<AddressCubit>();
              final addresses = cubit.savedAddresses;
              final primary = addresses
                  .where((address) => address.isDefault)
                  .firstOrNull;
              final selectedId = primary?.id ?? cubit.selectedAddress?.id;

              final confirmedEmpty =
                  addresses.isEmpty &&
                  state is! AddressLoadingState &&
                  state is! AddressInitialState &&
                  state is! AddressErrorState;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Text(
                    confirmedEmpty ? "أضف عنوان التوصيل" : "اختر عنوان التوصيل",
                    textAlign: TextAlign.center,
                    style: getBoldStyle(
                      fontSize: 18,
                      color: ColorManager.gradientDark,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Flexible(
                    child: _buildBody(
                      context,
                      state: state,
                      addresses: addresses,
                      selectedId: selectedId,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  confirmedEmpty
                      ? ElevatedButton.icon(
                          onPressed: onAddAddress,
                          icon: const Icon(
                            Icons.add_location_alt_rounded,
                            color: Colors.white,
                          ),
                          label: Text(
                            "إضافة عنوان",
                            style: getBoldStyle(
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorManager.gradientDark,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            minimumSize: Size(double.infinity, 48.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                        )
                      : OutlinedButton.icon(
                          onPressed: onAddAddress,
                          icon: const Icon(
                            Icons.add_location_alt_rounded,
                            color: ColorManager.gradientDark,
                          ),
                          label: Text(
                            "إضافة عنوان جديد",
                            style: getBoldStyle(
                              fontSize: 14,
                              color: ColorManager.gradientDark,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: Size(double.infinity, 48.h),
                            side: const BorderSide(
                              color: ColorManager.gradientDark,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                        ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required AddressState state,
    required List<AddressModel> addresses,
    required int? selectedId,
  }) {
    if (addresses.isEmpty) {
      if (state is AddressLoadingState || state is AddressInitialState) {
        return const SizedBox(
          height: 120,
          child: Center(
            child: CircularProgressIndicator(color: ColorManager.gradientDark),
          ),
        );
      }

      if (state is AddressErrorState) {
        return SizedBox(
          height: 320.h,
          child: CustomErrorWidget(
            title: 'تعذر تحميل العناوين',
            message: state.message,
            onRetry: context.read<AddressCubit>().fetchAddresses,
          ),
        );
      }

      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: const NoAddressPrompt(),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      itemCount: addresses.length,
      separatorBuilder: (_, __) => SizedBox(height: 10.h),
      itemBuilder: (_, i) {
        final address = addresses[i];
        return _AddressOptionTile(
          address: address,
          isSelected: address.id != null && address.id == selectedId,
        );
      },
    );
  }
}

class _AddressOptionTile extends StatelessWidget {
  final AddressModel address;
  final bool isSelected;

  const _AddressOptionTile({required this.address, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final details = [
      address.cityName,
      address.regionName,
      address.streetDetails,
    ].where((part) => part != null && part.isNotEmpty).join(" - ");

    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: address.id == null ? null : () => Navigator.pop(context, address),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected
                ? ColorManager.gradientDark
                : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            const Icon(
              Icons.location_on_rounded,
              color: ColorManager.gradientDark,
              size: 22,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    address.addressLabel,
                    style: getBoldStyle(
                      fontSize: 14,
                      color: ColorManager.gradientDark,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    details,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: getRegularStyle(fontSize: 12, color: Colors.black87),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: ColorManager.primaryGreen,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
