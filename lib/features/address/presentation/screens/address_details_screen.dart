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
  final bool fromAuth;
  final AddressModel? existingAddress;

  const AddressDetailsScreen({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.phoneNumber,
    this.fromAuth = false,
    this.existingAddress,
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
  bool _prefilledCity = false;
  bool _prefilledRegion = false;

  bool get _isEditing => widget.existingAddress != null;

  @override
  void initState() {
    super.initState();
    context.read<AddressCubit>().fetchCities();

    phoneController.text = widget.phoneNumber;
    final existing = widget.existingAddress;
    if (existing != null) {
      _fillFromAddress(existing);
    }
  }

  void _fillFromAddress(AddressModel address) {
    final label = address.addressLabel.trim();
    if (label == AddressFormWidget.workLabel) {
      selectedLabel = AddressFormWidget.workLabel;
    } else if (label == AddressFormWidget.homeLabel) {
      selectedLabel = AddressFormWidget.homeLabel;
    }
    landmarkController.text = address.landmark?.trim() ?? '';

    final parts = address.streetDetails
        .split(' - ')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return;

    final streetParts = <String>[];
    for (final part in parts) {
      if (part.startsWith('مبنى:')) {
        buildingController.text = part.replaceFirst('مبنى:', '').trim();
      } else if (part.startsWith('طابق:')) {
        floorController.text = part.replaceFirst('طابق:', '').trim();
      } else if (part.startsWith('شقة:')) {
        apartmentController.text = part.replaceFirst('شقة:', '').trim();
      } else {
        streetParts.add(part);
      }
    }
    streetController.text = streetParts.join(' - ');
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

    final model = AddressModel(
      id: widget.existingAddress?.id,
      regionId: region.id,
      addressLabel: label,
      streetDetails: streetDetails,
      latitude: widget.latitude,
      longitude: widget.longitude,
      landmark: landmark.isEmpty ? null : landmark,
      isDefault: widget.existingAddress?.isDefault ?? false,
      cityName: selectedCity?.name,
      regionName: region.name,
      cityId: selectedCity?.id,
    );

    if (_isEditing) {
      cubit.updateExistingAddress(model);
    } else {
      cubit.saveNewAddress(model);
    }
  }

  void _prefillCity(List<CityModel> cities) {
    final address = widget.existingAddress;
    if (address == null || _prefilledCity || selectedCity != null) return;

    CityModel? city;
    for (final item in cities) {
      if (address.cityId != null && item.id == address.cityId) {
        city = item;
        break;
      }
      final savedName = address.cityName?.trim() ?? '';
      if (savedName.isNotEmpty && item.name.trim() == savedName) {
        city = item;
      }
    }
    if (city == null) return;

    _prefilledCity = true;
    setState(() {
      selectedCity = city;
      selectedRegion = null;
    });
    context.read<AddressCubit>().fetchRegions(city.id);
  }

  void _prefillRegion(List<RegionModel> regions) {
    final address = widget.existingAddress;
    if (address == null || _prefilledRegion || selectedCity == null) return;

    RegionModel? region;
    for (final item in regions) {
      if (item.id == address.regionId) {
        region = item;
        break;
      }
      final savedName = address.regionName?.trim() ?? '';
      if (savedName.isNotEmpty && item.name.trim() == savedName) {
        region = item;
      }
    }
    _prefilledRegion = true;
    if (region == null) return;
    setState(() => selectedRegion = region);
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
          _isEditing ? "تعديل العنوان" : "تفاصيل العنوان",
          style: getBoldStyle(fontSize: 20, color: ColorManager.gradientDark),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE1E8E4)),
        ),
      ),
      body: BlocConsumer<AddressCubit, AddressState>(
        listener: (context, state) {
          if (state is CitiesLoadedState) {
            _prefillCity(state.cities);
          } else if (state is RegionsLoadedState) {
            _prefillRegion(state.regions);
          } else if (state is AddressSuccessState) {
            UiUtils.showSnackBarSuccess(
              context,
              _isEditing ? "تم تعديل العنوان بنجاح" : "تم حفظ العنوان بنجاح",
            );
            final cubit = context.read<AddressCubit>();

            // After login: clear the whole auth/address stack so back can't
            // return to address selection.
            if (widget.fromAuth) {
              Navigator.pushNamedAndRemoveUntil(
                context,
                Routes.home,
                (route) => false,
                arguments: cubit,
              );
              return;
            }

            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop(true);
            } else {
              Navigator.pushNamedAndRemoveUntil(
                context,
                Routes.home,
                (route) => false,
                arguments: cubit,
              );
            }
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
            submitText: _isEditing ? "حفظ التعديل" : "حفظ العنوان",
            onSubmit: () => _submitAddress(cubit),
          );
        },
      ),
    );
  }
}
