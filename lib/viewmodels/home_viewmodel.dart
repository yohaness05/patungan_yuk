import 'package:flutter/foundation.dart';

import '../models/bill_models.dart';

class HomeViewModel extends ChangeNotifier {
  final List<BillHistory> _histories = [
    const BillHistory(
      title: 'Makan Siang Kantor',
      amount: 245000,
      participantCount: 3,
      date: '21 Jan 2023',
    ),
    const BillHistory(
      title: 'GoFood Kopi Sore',
      amount: 88500,
      participantCount: 2,
      date: '29 Jan 2023',
    ),
  ];

  List<BillHistory> get histories => List.unmodifiable(_histories);
}
