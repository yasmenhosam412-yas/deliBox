import 'package:delibox/features/home/data/models/service_model.dart';
import 'package:delibox/features/home/data/models/services_response.dart';
import 'package:delibox/features/home/data/models/stores_page.dart';
import 'package:delibox/features/store/models/store_response_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('services payload marks هاتلي as custom_order', () {
    final response = ServicesResponse.fromJson({
      'success': true,
      'message': 'قائمة الخدمات',
      'data': [
        {
          'id': 2,
          'name': 'سوبر ماركت',
          'category_type': 'store',
          'icon_url': 'https://example.com/store.webp',
        },
        {
          'id': 1,
          'name': 'هاتلي ',
          'category_type': 'custom_order',
          'icon_url': 'https://example.com/hatly.webp',
        },
      ],
    });

    expect(response.services, hasLength(2));
    expect(response.services.first.isCustomOrder, isFalse);
    expect(response.services.last.isCustomOrder, isTrue);
    expect(response.services.last.id, '1');
    expect(response.services.last.title.trim(), 'هاتلي');
  });

  test('custom_order stores page reads هاتلي من مكان', () {
    final page = StoresPage.fromJson({
      'success': true,
      'message': 'تفاصيل الخدمة',
      'data': {
        'stores': [
          {
            'id': 2,
            'name': 'هاتلي من مكان ',
            'image_url': 'https://example.com/logo.webp',
            'description':
                'هذه الخدمة لا يمكن طلب اي اكلات من خارج الاب الا علي حسب مزاج الادمن\n',
            'store_type': 'deliver',
            'is_open': true,
            'avg_rating': null,
            'avg_prep_time_minutes': null,
          },
        ],
        'meta': {
          'current_page': 1,
          'last_page': 1,
          'per_page': 15,
          'total': 1,
        },
      },
    });

    expect(page.stores, hasLength(1));
    expect(page.stores.first.id, 2);
    expect(page.stores.first.name, 'هاتلي من مكان');
    expect(page.stores.first.storeType, 'deliver');
    expect(page.hasMore, isFalse);
  });

  test('custom_order store details keep empty categories', () {
    final store = StoreResponseModel.fromJson({
      'success': true,
      'message': 'تفاصيل المتجر وأقسامه',
      'data': {
        'id': 2,
        'name': 'هاتلي من مكان ',
        'image_url': 'https://example.com/logo.webp',
        'description':
            'هذه الخدمة لا يمكن طلب اي اكلات من خارج الاب الا علي حسب مزاج الادمن\n',
        'store_type': 'deliver',
        'categories': [],
      },
    });

    expect(store.id, 2);
    expect(store.name, 'هاتلي من مكان');
    expect(store.storeType, 'deliver');
    expect(store.categories, isEmpty);
    expect(store.description, contains('هذه الخدمة'));
  });

  test('ServiceModel custom_order check uses category_type', () {
    final service = ServiceModel.fromJson({
      'id': 1,
      'name': 'هاتلي',
      'category_type': 'custom_order',
      'icon_url': '',
    });
    expect(service.isCustomOrder, isTrue);
  });
}
