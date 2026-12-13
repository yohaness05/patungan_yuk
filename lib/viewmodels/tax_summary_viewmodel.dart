import 'package:flutter/foundation.dart';

import '../models/bill_models.dart';

class TaxSummaryViewModel extends ChangeNotifier {
  final int subtotal;
  final List<Participant> participants;
  final List<FoodItem> foodItems;

  TaxSummaryViewModel({
    required this.subtotal,
    required this.participants,
    required this.foodItems,
  });

  bool _isDeliveryMode = true;
  bool get isDeliveryMode => _isDeliveryMode;

  // Nominal PPN dalam Rupiah (bisa diisi 0 jika tidak ada)
  int _taxAmount = 0;
  int get taxAmount => _taxAmount;

  // Nominal Ongkir dalam Rupiah
  int _deliveryFee = 0;
  int get deliveryFee => _isDeliveryMode ? _deliveryFee : 0;

  // Nominal Diskon Promo dalam Rupiah
  int _discount = 0;
  int get discount => _discount;

  final int _smartRounding = 500;
  int get smartRounding => _smartRounding;

  void toggleDeliveryMode(bool value) {
    _isDeliveryMode = value;
    notifyListeners();
  }

  void setTaxAmount(int amount) {
    _taxAmount = amount < 0 ? 0 : amount;
    notifyListeners();
  }

  void setDeliveryFee(int amount) {
    _deliveryFee = amount < 0 ? 0 : amount;
    notifyListeners();
  }

  void setDiscount(int amount) {
    _discount = amount < 0 ? 0 : amount;
    notifyListeners();
  }

  int get grandTotal {
    int rawTotal = subtotal + _taxAmount + deliveryFee - _discount;
    if (rawTotal < 0) return 0;
    if (_smartRounding > 0) {
      int remainder = rawTotal % _smartRounding;
      if (remainder > 0) {
        rawTotal += (_smartRounding - remainder);
      }
    }
    return rawTotal;
  }

  String get formattedGrandTotal => CurrencyHelper.formatRupiah(grandTotal);
  String get formattedTaxAmount => CurrencyHelper.formatRupiah(_taxAmount);
  String get formattedDeliveryFee => CurrencyHelper.formatRupiah(_deliveryFee);
  String get formattedDiscount => CurrencyHelper.formatRupiah(_discount);

  Map<String, int> get splitAmounts {
    if (participants.isEmpty) return {};

    final Map<String, double> personSubtotals = {
      for (var p in participants) p.id: 0.0,
    };

    for (var item in foodItems) {
      if (item.orderedBy.isNotEmpty) {
        double share = item.price / item.orderedBy.length;
        for (var p in item.orderedBy) {
          personSubtotals[p.id] = (personSubtotals[p.id] ?? 0) + share;
        }
      }
    }

    final Map<String, int> result = {};
    for (var p in participants) {
      double pSub = personSubtotals[p.id] ?? 0;
      if (subtotal > 0) {
        double ratio = pSub / subtotal;
        result[p.name] = (grandTotal * ratio).round();
      } else {
        result[p.name] = 0;
      }
    }
    return result;
  }
}
