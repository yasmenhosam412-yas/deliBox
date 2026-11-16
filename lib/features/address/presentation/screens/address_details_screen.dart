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
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "تفاصيل العنوان",
          style: getBoldStyle(fontSize: 20, color: ColorManager.gradientDark),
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
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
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
            labelController: labelController,
            phoneController: phoneController,
            landmarkController: landmarkController,
            streetController: streetController,
            buildingController: buildingController,
            floorController: floorController,
            apartmentController: apartmentController,
            isLoading: isLoading,
            onSubmit: () {
              if (selectedRegion == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("الرجاء اختيار المدينة والمنطقة"),
                    backgroundColor: Colors.orange,
                  ),
                );
                return;
              }

              final addressModel = AddressModel(
                regionId: selectedRegion!.id,
                addressLabel: labelController.text,
                streetDetails: "${streetController.text} - مبنى: ${buildingController.text}\nطابق: ${floorController.text}",
                latitude: widget.latitude,
                longitude: widget.longitude,
                landmark: landmarkController.text,
              );

              cubit.saveNewAddress(addressModel);
            },
          );
        },
      ),
    );
  }
}