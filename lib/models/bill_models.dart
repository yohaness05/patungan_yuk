import 'package:flutter/material.dart';

class CurrencyHelper {
  static String formatRupiah(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return 'Rp $buffer';
  }
}

class BillHistory {
  final String title;
  final int amount;
  final int participantCount;
  final String date;
  final List<FoodItem> items;
  final int subtotal;
  final int taxAmount;
  final int deliveryFee;
  final int discount;
  final Map<String, int> splitPerPerson;

  const BillHistory({
    required this.title,
    required this.amount,
    required this.participantCount,
    required this.date,
    this.items = const [],
    this.subtotal = 0,
    this.taxAmount = 0,
    this.deliveryFee = 0,
    this.discount = 0,
    this.splitPerPerson = const {},
  });

  String get formattedAmount => CurrencyHelper.formatRupiah(amount);
}

class Participant {
  final String id;
  final String name;
  final Color avatarColor;

  const Participant({
    required this.id,
    required this.name,
    required this.avatarColor,
  });
}

class FoodItem {
  final String id;
  final String title;
  final int price;
  final IconData icon;
  final List<Participant> orderedBy;

  const FoodItem({
    required this.id,
    required this.title,
    required this.price,
    required this.icon,
    required this.orderedBy,
  });

  String get formattedPrice => CurrencyHelper.formatRupiah(price);
  int get participantCount => orderedBy.length;
}
