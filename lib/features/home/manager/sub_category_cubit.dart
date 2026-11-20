import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:delibox/core/network/api_handler.dart';
import 'package:delibox/features/home/manager/sub_category_state.dart';
import '../data/repositories/sub_category_repository.dart';

class SubCategoryCubit extends Cubit<SubCategoryState> {
  final SubCategoryRepository _repository;

  SubCategoryCubit(this._repository) : super(SubCategoryInitial());

  void fetchStores(String serviceId) async {
    emit(SubCategoryLoading());
    try {
      final stores = await _repository.getStoresByService(serviceId);
      emit(SubCategorySuccess(stores));
    } catch (e) {
      emit(SubCategoryError(ApiExceptionHandler.getErrorMessage(e)));
    }
  }
}