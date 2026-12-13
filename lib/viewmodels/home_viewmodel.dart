import 'package:flutter/foundation.dart';

import '../models/bill_models.dart';

class HomeViewModel extends ChangeNotifier {
  // Singleton: agar semua halaman mengakses data riwayat yang sama
  static final HomeViewModel instance = HomeViewModel._internal();
  factory HomeViewModel() => instance;
  HomeViewModel._internal();

  final List<BillHistory> _histories = [];

  List<BillHistory> get histories => List.unmodifiable(_histories);

  void addHistory(BillHistory history) {
    _histories.insert(0, history);
    notifyListeners();
  }
}
