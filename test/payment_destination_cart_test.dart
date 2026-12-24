import 'package:delibox/core/utils/payment_config.dart';
import 'package:delibox/features/cart/widgets/cart_payment_section.dart';
import 'package:delibox/features/product/data/models/payment_destination_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('cart transfer step shows API destination numbers', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(430, 932),
        builder: (_, __) => MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CartPaymentSection(
              method: PaymentConfig.wallet,
              onMethodChanged: (_) {},
              receipt: null,
              onReceiptChanged: (_) {},
              totalAmount: 120,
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
      ),
    );

    expect(find.text('فودافون'), findsOneWidget);
    expect(find.text('01205179358'), findsOneWidget);
    expect(find.text('انستا'), findsOneWidget);
    expect(find.text('0155159359'), findsOneWidget);
    expect(find.text('اختر رقم التحويل:'), findsOneWidget);
    expect(find.text('+20 12 05179358'), findsNothing);
  });
}
