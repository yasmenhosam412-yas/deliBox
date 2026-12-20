import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../service/api/api_service.dart';
import '../../data/models/sub_category_model.dart';
import '../../data/repositories/sub_category_repository.dart';
import '../../manager/sub_category_cubit.dart';
import '../../manager/sub_category_state.dart';
import '../../widgets/store_card.dart';

class SubCategoryScreen extends StatelessWidget {
  final String categoryTitle;
  final String serviceId;
  final String categoryType;

  const SubCategoryScreen({
    super.key,
    required this.categoryTitle,
    required this.serviceId,
    this.categoryType = '',
  });

  bool get isCustomOrder =>
      categoryType.trim().toLowerCase() == 'custom_order';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SubCategoryCubit(
        SubCategoryRepository(ApiService(DioClient().dio)),
      )..fetchStores(serviceId),
      child: _SubCategoryView(
        categoryTitle: categoryTitle,
        serviceId: serviceId,
        isCustomOrder: isCustomOrder,
      ),
    );
  }
}

class _SubCategoryView extends StatefulWidget {
  final String categoryTitle;
  final String serviceId;
  final bool isCustomOrder;

  const _SubCategoryView({
    required this.categoryTitle,
    required this.serviceId,
    required this.isCustomOrder,
  });

  @override
  State<_SubCategoryView> createState() => _SubCategoryViewState();
}

class _SubCategoryViewState extends State<_SubCategoryView> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int _shortListLoads = 0;
  int _shortListStoreCount = -1;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_searchController.text.trim().isNotEmpty) return;
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      context.read<SubCategoryCubit>().loadMore();
    }
  }

  /// The first page can be shorter than the screen, so no scroll ever fires.
  void _loadMoreIfListIsShort(SubCategorySuccess state) {
    if (!state.hasMore || state.isLoadingMore) return;
    if (_searchController.text.trim().isNotEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      if (_searchController.text.trim().isNotEmpty) return;
      final position = _scrollController.position;
      if (!position.hasContentDimensions || position.maxScrollExtent > 240) {
        _shortListLoads = 0;
        return;
      }
      final current = context.read<SubCategoryCubit>().state;
      if (current is! SubCategorySuccess ||
          !current.hasMore ||
          current.isLoadingMore) {
        return;
      }
      if (_shortListStoreCount == current.stores.length) {
        _shortListLoads++;
      } else {
        _shortListStoreCount = current.stores.length;
        _shortListLoads = 1;
      }
      // A failed page leaves the list the same length. Don't retry forever.
      if (_shortListLoads > 1) return;
      context.read<SubCategoryCubit>().loadMore();
    });
  }

  void _onSearchChanged(String _) {
    setState(() {});
  }

  List<StoreItemModel> _visibleStores(List<StoreItemModel> stores) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return stores;
    return stores
        .where((store) => store.name.toLowerCase().contains(query))
        .toList();
  }

  void _openStore(StoreItemModel store) {
    if (!widget.isCustomOrder) {
      Navigator.pushNamed(
        context,
        Routes.store,
        arguments: <String, dynamic>{
          'serviceId': widget.serviceId.toString(),
          'storeId': store.id.toString(),
          'storeName': store.name,
        },
      );
      return;
    }

    Navigator.pushNamed(
      context,
      Routes.customOrder,
      arguments: <String, dynamic>{
        'title': store.name,
        'description': store.description,
        'serviceId': widget.serviceId,
        'storeId': store.id.toString(),
        'storeType': store.storeType,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F8F8),
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: ColorManager.titleColor),
          title: Text(
            widget.categoryTitle,
            style: getBoldStyle(fontSize: 20, color: ColorManager.titleColor),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: const Color(0xFFE8EEEE)),
          ),
        ),
        body: Column(
          children: [
            _buildSearchBar(),
            Expanded(
              child: BlocBuilder<SubCategoryCubit, SubCategoryState>(
                builder: (context, state) {
                  if (state is SubCategoryLoading) {
                    return const StoreListSkeleton();
                  }

                  if (state is SubCategoryError) {
                    return CustomErrorWidget(
                      message: state.message,
                      onRetry: () => context
                          .read<SubCategoryCubit>()
                          .fetchStores(widget.serviceId),
                    );
                  }

                  if (state is SubCategorySuccess) {
                    final stores = _visibleStores(state.stores);
                    final searching = _searchController.text.trim().isNotEmpty;

                    if (stores.isEmpty) {
                      return Center(
                        child: Text(
                          searching
                              ? 'لا توجد نتائج للبحث'
                              : 'لا توجد متاجر متاحة حالياً',
                          style: getMediumStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    }

                    final showLoader = state.hasMore && !searching;
                    if (showLoader) _loadMoreIfListIsShort(state);

                    return ListView.separated(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        16.w,
                        4.h,
                        16.w,
                        24.h + MediaQuery.of(context).padding.bottom,
                      ),
                      itemCount: stores.length + (showLoader ? 1 : 0),
                      separatorBuilder: (_, _) => SizedBox(height: 12.h),
                      itemBuilder: (context, i) {
                        if (i >= stores.length) {
                          return const LoadMoreSkeleton();
                        }
                        final store = stores[i];
                        return StoreCard(
                          name: store.name,
                          imagePath: store.imagePath,
                          rating: store.rating,
                          deliveryTime: store.deliveryTime,
                          description: store.description,
                          isOpen: store.isOpen,
                          isVerified: store.isVerified,
                          showStoreMeta: !widget.isCustomOrder,
                          onTap: () => _openStore(store),
                        );
                      },
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
      child: TextField(
        controller: _searchController,
        textDirection: TextDirection.rtl,
        onChanged: _onSearchChanged,
        style: getRegularStyle(fontSize: 14, color: ColorManager.titleColor),
        decoration: InputDecoration(
          hintText: 'ابحث عن متجر...',
          hintStyle: getRegularStyle(fontSize: 14, color: Colors.grey),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: Colors.grey.shade500,
            size: 22.sp,
          ),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    color: Colors.grey.shade500,
                    size: 20.sp,
                  ),
                  onPressed: _searchController.clear,
                ),
          filled: true,
          fillColor: const Color(0xFFF4F7F5),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 12.h,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.r),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.r),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.r),
            borderSide: const BorderSide(
              color: ColorManager.gradientLight,
              width: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
