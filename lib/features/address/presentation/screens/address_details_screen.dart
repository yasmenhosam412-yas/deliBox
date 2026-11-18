import 'package:delibox/core/utils/ui_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../data/models/city_model.dart';
import '../../data/models/region_model.dart';
import '../../logic/address_cubit.dart';
import '../../logic/address_state.dart';
import '../widgets/address_form_widget.dart';

class AddressDetailsScreen extends StatefulWidget {
  final double latitude;
  final double longitude;
  final String phoneNumber;

  const AddressDetailsScreen({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.phoneNumber,
  });

  @override
  State<AddressDetailsScreen> createState() => _AddAddressDetailsScreenState();
}

class _AddAddressDetailsScreenState extends State<AddressDetailsScreen> {
  final TextEditingController labelController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController landmarkController = TextEditingController();
  final TextEditingController streetController = TextEditingController();
  final TextEditingController buildingController = TextEditingController();
  final TextEditingController floorController = TextEditingController();
  final TextEditingController apartmentController = TextEditingController();

  CityModel? selectedCity;
  RegionModel? selectedRegion;

  @override
  void initState() {
    super.initState();
    context.read<AddressCubit>().fetchCities();

    phoneController.text = widget.phoneNumber;
  }

  @override
  void dispose() {
    labelController.dispose();
    phoneController.dispose();
    landmarkController.dispose();
    streetController.dispose();
    buildingController.dispose();
    floorController.dispose();
    apartmentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: ColorManager.gradientDark),
        title: Text(
          "تفاصيل العنوان",
          style: getBoldStyle(fontSize: 20, color: ColorManager.gradientDark),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE1E8E4)),
        ),
      ),
      body: BlocConsumer<AddressCubit, AddressState>(
        listener: (context, state) {
          if (state is AddressSuccessState) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              Routes.home,
              (route) => false,
            );
          } else if (state is AddressErrorState) {
            UiUtils.showSnackBarError(context, state.message);
          }
        },
        builder: (context, state) {
          final cubit = context.read<AddressCubit>();
          bool isLoading = state is AddressLoadingState;

          return AddressFormWidget(
            cities: cubit.cities,
            regions: cubit.regions,
            selectedCity: selectedCity,
            selectedRegion: selectedRegion,
            onCityChanged: (city) {
              setState(() {
                selectedCity = city;
                selectedRegion = null;
              });
              if (city != null) {
                cubit.fetchRegions(city.id);
              }
            },
            onRegionChanged: (region) {
              setState(() {
                selectedRegion = region;
              });
            },
            labelController: labelController,
            phoneController: phoneController,
            landmarkController: landmarkController,
            streetController: streetController,
            buildingController: buildingController,
            floorController: floorController,
            apartmentController: apartmentController,
            isLoading: isLoading,
            onSubmit: () {
              // if (selectedRegion == null) {
              //   UiUtils.showSnackBarWarning(
              //     context,
              //     "الرجاء اختيار المدينة والمنطقة",
              //   );
              //   return;
              // }

              // final addressModel = AddressModel(
              //   regionId: selectedRegion!.id,
              //   addressLabel: labelController.text,
              //   streetDetails:
              //       "${streetController.text} - مبنى: ${buildingController.text}\nطابق: ${floorController.text}",
              //   latitude: widget.latitude,
              //   longitude: widget.longitude,
              //   landmark: landmarkController.text,
              // );

              // cubit.saveNewAddress(addressModel);
              Navigator.pushNamedAndRemoveUntil(
                context,
                Routes.home,
                (route) => false,
              );
            },
          );
        },
      ),
    );
  }
}
