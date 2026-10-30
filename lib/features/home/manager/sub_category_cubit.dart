import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/sub_category_repository.dart';
import 'sub_category_state.dart';

class SubCategoryCubit extends Cubit<SubCategoryState> {
  final SubCategoryRepository _repository;

  SubCategoryCubit(this._repository) : super(SubCategoryInitial());

  void fetchStores(int serviceId) async {
    emit(SubCategoryLoading());
    try {
      final stores = await _repository.getStoresByService(serviceId);
      emit(SubCategorySuccess(stores));
    } catch (e) {
      emit(SubCategoryError(e.toString()));
    }
  }
}