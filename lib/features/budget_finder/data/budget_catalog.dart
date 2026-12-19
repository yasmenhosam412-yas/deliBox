import 'package:flutter/material.dart';

enum BudgetService {
  meal('وجبة', Icons.restaurant_rounded),
  drink('مشروب', Icons.local_cafe_rounded),
  dessert('حلويات', Icons.cake_rounded),
  grocery('بقالة', Icons.shopping_basket_rounded);

  final String label;
  final IconData icon;

  const BudgetService(this.label, this.icon);
}

class BudgetPick {
  final BudgetService service;
  final String name;
  final String place;
  final double price;

  const BudgetPick({
    required this.service,
    required this.name,
    required this.place,
    required this.price,
  });
}

const budgetCatalog = <BudgetPick>[
  BudgetPick(
    service: BudgetService.meal,
    name: 'طبق كشري وسط',
    place: 'مطعم شعبي',
    price: 45,
  ),
  BudgetPick(
    service: BudgetService.meal,
    name: 'سلطة دجاج',
    place: 'مطبخ صحي',
    price: 70,
  ),
  BudgetPick(
    service: BudgetService.meal,
    name: 'سندوتش فراخ مشوي',
    place: 'مشاوي البيت',
    price: 85,
  ),
  BudgetPick(
    service: BudgetService.meal,
    name: 'أرز بصدور الدجاج',
    place: 'وجبات يومية',
    price: 95,
  ),
  BudgetPick(
    service: BudgetService.meal,
    name: 'برجر كلاسيك',
    place: 'برجر هاوس',
    price: 120,
  ),
  BudgetPick(
    service: BudgetService.meal,
    name: 'بيتزا وسط',
    place: 'فرن البيتزا',
    price: 160,
  ),
  BudgetPick(
    service: BudgetService.meal,
    name: 'مندي لحم',
    place: 'مطبخ شرقي',
    price: 180,
  ),
  BudgetPick(
    service: BudgetService.meal,
    name: 'مشاوي لشخصين',
    place: 'مشاوي البيت',
    price: 220,
  ),
  BudgetPick(
    service: BudgetService.drink,
    name: 'مياه غازية',
    place: 'كافيه الحي',
    price: 15,
  ),
  BudgetPick(
    service: BudgetService.drink,
    name: 'شاي بالنعناع',
    place: 'كافيه الحي',
    price: 20,
  ),
  BudgetPick(
    service: BudgetService.drink,
    name: 'قهوة تركي',
    place: 'مقهى الركن',
    price: 25,
  ),
  BudgetPick(
    service: BudgetService.drink,
    name: 'عصير برتقال طازج',
    place: 'عصائر طازة',
    price: 40,
  ),
  BudgetPick(
    service: BudgetService.drink,
    name: 'كابتشينو',
    place: 'مقهى الركن',
    price: 50,
  ),
  BudgetPick(
    service: BudgetService.drink,
    name: 'لاتيه',
    place: 'مقهى الركن',
    price: 55,
  ),
  BudgetPick(
    service: BudgetService.drink,
    name: 'سموذي مانجو',
    place: 'عصائر طازة',
    price: 65,
  ),
  BudgetPick(
    service: BudgetService.drink,
    name: 'ميلك شيك',
    place: 'كافيه الحي',
    price: 75,
  ),
  BudgetPick(
    service: BudgetService.dessert,
    name: 'بسبوسة',
    place: 'حلواني البلد',
    price: 35,
  ),
  BudgetPick(
    service: BudgetService.dessert,
    name: 'آيس كريم ثلاث كرات',
    place: 'آيس كريم المدينة',
    price: 45,
  ),
  BudgetPick(
    service: BudgetService.dessert,
    name: 'براوني',
    place: 'حلواني البلد',
    price: 55,
  ),
  BudgetPick(
    service: BudgetService.dessert,
    name: 'كنافة بالقشطة',
    place: 'حلواني البلد',
    price: 60,
  ),
  BudgetPick(
    service: BudgetService.dessert,
    name: 'تشيز كيك',
    place: 'باتيسري',
    price: 85,
  ),
  BudgetPick(
    service: BudgetService.dessert,
    name: 'وافل نوتيلا',
    place: 'باتيسري',
    price: 90,
  ),
  BudgetPick(
    service: BudgetService.grocery,
    name: 'خبز ومخبوزات',
    place: 'فرن الحي',
    price: 40,
  ),
  BudgetPick(
    service: BudgetService.grocery,
    name: 'سلة خضار يومية',
    place: 'سوق الخضار',
    price: 80,
  ),
  BudgetPick(
    service: BudgetService.grocery,
    name: 'ألبان وجبن',
    place: 'سوبرماركت',
    price: 110,
  ),
  BudgetPick(
    service: BudgetService.grocery,
    name: 'سلة فطار',
    place: 'سوبرماركت',
    price: 150,
  ),
  BudgetPick(
    service: BudgetService.grocery,
    name: 'أساسيات الأسبوع',
    place: 'سوبرماركت',
    price: 200,
  ),
];

List<BudgetPick> picksFor({
  required BudgetService service,
  required double budget,
}) {
  final matches = budgetCatalog
      .where((item) => item.service == service && item.price <= budget)
      .toList();
  matches.sort((a, b) => b.price.compareTo(a.price));
  return matches;
}

double? cheapestPrice(BudgetService service) {
  double? lowest;
  for (final item in budgetCatalog) {
    if (item.service != service) continue;
    if (lowest == null || item.price < lowest) lowest = item.price;
  }
  return lowest;
}

String formatMoney(num value) {
  final rounded = value == value.roundToDouble();
  final amount = rounded ? value.toInt().toString() : value.toStringAsFixed(2);
  return '$amount ج.م';
}
