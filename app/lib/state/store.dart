import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/catalog.dart';

class BagLine {
  final Product product;
  final Volume size;
  int qty;
  BagLine(this.product, this.size, this.qty);

  String get key => '${product.id}|${size.label}';
  int get total => size.price * qty;
}

class Order {
  final String number;
  final DateTime placedAt;
  final List<Map<String, dynamic>> lines; // {name, size, qty, price}
  final int total;
  final String name;
  final String phone;
  final String fulfilment; // Delivery | Pickup
  final String address;
  final String payment;
  final String note;

  Order({
    required this.number,
    required this.placedAt,
    required this.lines,
    required this.total,
    required this.name,
    required this.phone,
    required this.fulfilment,
    required this.address,
    required this.payment,
    required this.note,
  });

  int get itemCount => lines.fold(0, (s, l) => s + (l['qty'] as int));

  Map<String, dynamic> toJson() => {
        'number': number,
        'placedAt': placedAt.toIso8601String(),
        'lines': lines,
        'total': total,
        'name': name,
        'phone': phone,
        'fulfilment': fulfilment,
        'address': address,
        'payment': payment,
        'note': note,
      };

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        number: j['number'],
        placedAt: DateTime.parse(j['placedAt']),
        lines: (j['lines'] as List).cast<Map<String, dynamic>>(),
        total: j['total'],
        name: j['name'],
        phone: j['phone'],
        fulfilment: j['fulfilment'],
        address: j['address'],
        payment: j['payment'],
        note: j['note'] ?? '',
      );
}

/// App-wide state: age confirmation, bag and order history. Persisted locally.
class Store extends ChangeNotifier {
  Store(this._prefs) {
    _ageOk = _prefs.getBool('age_ok') ?? false;
    final raw = _prefs.getStringList('orders') ?? const [];
    orders = raw.map((s) => Order.fromJson(jsonDecode(s))).toList();
  }

  final SharedPreferences _prefs;

  bool _ageOk = false;
  bool get ageOk => _ageOk;
  void confirmAge() {
    _ageOk = true;
    _prefs.setBool('age_ok', true);
    notifyListeners();
  }

  final List<BagLine> lines = [];
  List<Order> orders = [];

  int get count => lines.fold(0, (s, l) => s + l.qty);
  int get subtotal => lines.fold(0, (s, l) => s + l.total);

  void add(Product p, Volume size, int qty) {
    final i = lines.indexWhere((l) => l.product.id == p.id && l.size.label == size.label);
    if (i >= 0) {
      lines[i].qty = (lines[i].qty + qty).clamp(1, 24);
    } else {
      lines.add(BagLine(p, size, qty));
    }
    notifyListeners();
  }

  void setQty(BagLine line, int qty) {
    if (qty <= 0) {
      lines.remove(line);
    } else {
      line.qty = qty.clamp(1, 24);
    }
    notifyListeners();
  }

  void remove(BagLine line) {
    lines.remove(line);
    notifyListeners();
  }

  Future<Order> placeOrder({
    required String name,
    required String phone,
    required bool delivery,
    required String address,
    required String payment,
    required String note,
  }) async {
    // No ordering backend exists yet: the order is kept on the device and the
    // shop is contacted by phone to confirm. Replace this with an API call.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final now = DateTime.now();
    final order = Order(
      number: 'IS-${(now.millisecondsSinceEpoch ~/ 1000 % 1000000).toString().padLeft(6, '0')}',
      placedAt: now,
      lines: [
        for (final l in lines)
          {'id': l.product.id, 'name': l.product.name, 'size': l.size.label, 'qty': l.qty, 'price': l.size.price},
      ],
      total: subtotal,
      name: name,
      phone: phone,
      fulfilment: delivery ? 'Delivery' : 'Pickup',
      address: delivery ? address : Catalog.address,
      payment: payment,
      note: note,
    );
    orders.insert(0, order);
    _prefs.setStringList('orders', orders.map((o) => jsonEncode(o.toJson())).toList());
    lines.clear();
    notifyListeners();
    return order;
  }
}

class StoreScope extends InheritedNotifier<Store> {
  const StoreScope({super.key, required Store store, required super.child}) : super(notifier: store);

  static Store of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;

  static Store read(BuildContext context) =>
      (context.getElementForInheritedWidgetOfExactType<StoreScope>()!.widget as StoreScope).notifier!;
}
