import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:delibox/core/network/api_handler.dart';
import 'package:delibox/features/home/manager/sub_category_state.dart';
import '../data/models/sub_category_model.dart';
import '../data/repositories/sub_category_repository.dart';

class SubCategoryCubit extends Cubit<SubCategoryState> {
  final SubCategoryRepository _repository;

  SubCategoryCubit(this._repository) : super(SubCategoryInitial());

  String? _serviceId;
  int _currentPage = 1;
  int _lastPage = 1;
  bool _loadingMore = false;

  Future<void> fetchStores(String serviceId) async {
    _serviceId = serviceId;
    _currentPage = 1;
    _lastPage = 1;
    _loadingMore = false;
    emit(SubCategoryLoading());
    try {
      final page = await _repository.getStoresByService(serviceId, page: 1);
      _currentPage = page.currentPage;
      _lastPage = page.lastPage;
      emit(SubCategorySuccess(page.stores, hasMore: page.hasMore));
    } catch (e) {
      emit(SubCategoryError(ApiExceptionHandler.getErrorMessage(e)));
    }
  }

  /// Next page from `data.meta` (`current_page` / `last_page`).
  Future<void> loadMore() async {
    final serviceId = _serviceId;
    if (serviceId == null || isClosed || _loadingMore) return;
    if (_currentPage >= _lastPage) return;

    final current = state;
    if (current is! SubCategorySuccess) return;

    _loadingMore = true;
    emit(
      SubCategorySuccess(
        current.stores,
        hasMore: true,
        isLoadingMore: true,
      ),
    );
    try {
      final requested = _currentPage + 1;
      final page = await _repository.getStoresByService(
        serviceId,
        page: requested,
      );
      if (isClosed) return;
      final latest = state;
      if (latest is! SubCategorySuccess) return;

      if (page.stores.isEmpty) {
        _lastPage = _currentPage;
        emit(SubCategorySuccess(latest.stores, hasMore: false));
        return;
      }

      final known = latest.stores.map((store) => store.id).toSet();
      final merged = List<StoreItemModel>.from(latest.stores);
      for (final store in page.stores) {
        if (known.add(store.id)) merged.add(store);
      }
      // The same page came back again. Stop so the list does not request forever.
      if (merged.length == latest.stores.length) {
        _lastPage = _currentPage;
        emit(SubCategorySuccess(latest.stores, hasMore: false));
        return;
      }
      _currentPage = page.currentPage < requested
          ? requested
          : page.currentPage;
      if (page.lastPage > _lastPage) _lastPage = page.lastPage;
      emit(
        SubCategorySuccess(
          merged,
          hasMore: _currentPage < _lastPage,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      final latest = state;
      if (latest is SubCategorySuccess) {
        emit(
          SubCategorySuccess(
            latest.stores,
            hasMore: _currentPage < _lastPage,
          ),
        );
      }
    } finally {
      _loadingMore = false;
    }
  }
}
