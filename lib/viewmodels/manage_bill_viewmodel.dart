import 'package:flutter/material.dart';

import '../models/bill_models.dart';

class ManageBillViewModel extends ChangeNotifier {
  int _selectedNavIndex = 0;
  int get selectedNavIndex => _selectedNavIndex;

  // Kosong di awal (tanpa Raka, Andi, Budi)
  final List<Participant> _participants = [];

  // Kosong di awal (tanpa Nasi Goreng & Pizza)
  final List<FoodItem> _foodItems = [];

  final List<Color> _avatarPalette = [
    Colors.teal.shade400,
    Colors.orange.shade400,
    Colors.blue.shade400,
    Colors.purple.shade400,
    Colors.pink.shade400,
    Colors.indigo.shade400,
  ];

  List<Participant> get participants => List.unmodifiable(_participants);
  List<FoodItem> get foodItems => List.unmodifiable(_foodItems);

  int get subtotal => _foodItems.fold(0, (sum, item) => sum + item.price);
  String get formattedSubtotal => CurrencyHelper.formatRupiah(subtotal);

  void setNavIndex(int index) {
    _selectedNavIndex = index;
    notifyListeners();
  }

  void addParticipant(String name) {
    if (name.trim().isEmpty) return;
    final color = _avatarPalette[_participants.length % _avatarPalette.length];
    _participants.add(
      Participant(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name.trim(),
        avatarColor: color,
      ),
    );
    notifyListeners();
  }

  void addFoodItem(String title, int price, List<Participant> orderedBy) {
    if (title.trim().isEmpty || price <= 0 || orderedBy.isEmpty) return;
    _foodItems.add(
      FoodItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title.trim(),
        price: price,
        icon: Icons.fastfood,
        orderedBy: List.from(orderedBy),
      ),
    );
    notifyListeners();
  }

  void removeFoodItem(String id) {
    _foodItems.removeWhere((item) => item.id == id);
    notifyListeners();
  }
}
