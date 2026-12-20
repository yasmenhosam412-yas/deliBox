import 'package:delibox/core/utils/payment_config.dart';
import 'package:delibox/features/custom_order/presentation/widgets/payment_method_section.dart';
import 'package:delibox/features/product/data/models/payment_destination_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses payment destinations from the client API envelope', () {
    final destinations = PaymentDestinationModel.listFromResponse({
      'success': true,
      'message': 'تم جلب أرقام التحويل بنجاح.',
      'data': {
        'payment_destinations': [
          {'id': 4, 'name': 'فودافون ', 'phone': '01205179358'},
          {'id': 5, 'name': 'انستا ', 'phone': '0155159359'},
        ],
      },
    });

    expect(destinations, hasLength(2));
    expect(destinations.first.id, 4);
    expect(destinations.first.name, 'فودافون');
    expect(destinations.first.phone, '01205179358');
    expect(destinations.last.name, 'انستا');
    expect(destinations.last.phone, '0155159359');
  });

  testWidgets('Hatley transfer step shows API destination numbers', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (_, __) => MaterialApp(
          home: Scaffold(
            body: PaymentMethodSection(
              selectedMethod: PaymentConfig.wallet,
              onMethodChanged: (_) {},
              transferReceipt: null,
              onReceiptSelected: (_) {},
              destinations: const [
                PaymentDestinationModel(
                  id: 4,
                  name: 'فودافون',
                  phone: '01205179358',
                ),
                PaymentDestinationModel(
                  id: 5,
                  name: 'انستا',
                  phone: '0155159359',
                ),
              ],
              selectedDestinationId: 4,
              onDestinationSelected: (_) {},
              destinationsLoading: false,
              destinationsError: null,
              onRetryDestinations: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('فودافون'), findsOneWidget);
    expect(find.text('01205179358'), findsOneWidget);
    expect(find.text('انستا'), findsOneWidget);
    expect(find.text('0155159359'), findsOneWidget);
    expect(find.text('اختر رقم التحويل:'), findsOneWidget);
  });
}
