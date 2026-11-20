import 'package:delibox/core/utils/ui_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../data/models/address_model.dart';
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
  String selectedLabel = AddressFormWidget.homeLabel;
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
    phoneController.dispose();
    landmarkController.dispose();
    streetController.dispose();
    buildingController.dispose();
    floorController.dispose();
    apartmentController.dispose();
    super.dispose();
  }

  void _submitAddress(AddressCubit cubit) {
    final region = selectedRegion;
    final label = selectedLabel;
    final street = streetController.text.trim();
    final building = buildingController.text.trim();
    final floor = floorController.text.trim();
    final apartment = apartmentController.text.trim();
    final landmark = landmarkController.text.trim();

    if (region == null) {
      UiUtils.showSnackBarWarning(context, "الرجاء اختيار المدينة والمنطقة");
      return;
    }
    if (street.isEmpty) {
      UiUtils.showSnackBarWarning(context, "الرجاء إدخال اسم الشارع");
      return;
    }

    // The API stores one street field, so the building/floor/apartment
    // details are appended to it.
    final streetDetails = [
      street,
      if (building.isNotEmpty) "مبنى: $building",
      if (floor.isNotEmpty) "طابق: $floor",
      if (apartment.isNotEmpty) "شقة: $apartment",
    ].join(" - ");

    cubit.saveNewAddress(
      AddressModel(
        regionId: region.id,
        addressLabel: label,
        streetDetails: streetDetails,
        latitude: widget.latitude,
        longitude: widget.longitude,
        landmark: landmark.isEmpty ? null : landmark,
      ),
    );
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
            UiUtils.showSnackBarSuccess(context, "تم حفظ العنوان بنجاح");
            Navigator.pushNamedAndRemoveUntil(
              context,
              Routes.home,
              (route) => false,
            );
          } else if (state is AddressErrorState) {
            final cubit = context.read<AddressCubit>();
            UiUtils.showSnackBarError(
              context,
              state.message,
              // Retry whatever failed: loading cities, loading regions, or
              // saving the address.
              onRetry: () {
                if (cubit.cities.isEmpty) {
                  cubit.fetchCities();
                } else if (selectedCity != null && cubit.regions.isEmpty) {
                  cubit.fetchRegions(selectedCity!.id);
                } else {
                  _submitAddress(cubit);
                }
              },
            );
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
            selectedLabel: selectedLabel,
            onLabelChanged: (value) => setState(() => selectedLabel = value),
            phoneController: phoneController,
            landmarkController: landmarkController,
            streetController: streetController,
            buildingController: buildingController,
            floorController: floorController,
            apartmentController: apartmentController,
            isLoading: isLoading,
            onSubmit: () => _submitAddress(cubit),
          );
        },
      ),
    );
  }
}
