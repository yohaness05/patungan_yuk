import 'package:flutter/material.dart';

import '../models/bill_models.dart';

class ManageBillViewModel extends ChangeNotifier {
  int _selectedNavIndex = 0;
  int get selectedNavIndex => _selectedNavIndex;

  final List<Participant> _participants = [
    Participant(id: '1', name: 'Raka', avatarColor: Colors.teal.shade300),
    Participant(id: '2', name: 'Andi', avatarColor: Colors.orange.shade300),
    Participant(id: '3', name: 'Budi', avatarColor: Colors.blue.shade300),
  ];

  final List<FoodItem> _foodItems = [
    const FoodItem(
      id: '101',
      title: 'Nasi Goreng Spesial',
      price: 45000,
      icon: Icons.rice_bowl,
      participantCount: 1,
    ),
    const FoodItem(
      id: '102',
      title: 'Pizza Sharing',
      price: 120000,
      icon: Icons.local_pizza,
      participantCount: 3,
    ),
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
    _participants.add(
      Participant(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name.trim(),
        avatarColor: Colors.purple.shade300,
      ),
    );
    notifyListeners();
  }

  // Fungsi baru untuk menambah menu makanan
  void addFoodItem(String title, int price) {
    if (title.trim().isEmpty || price <= 0) return;
    _foodItems.add(
      FoodItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title.trim(),
        price: price,
        icon: Icons.fastfood,
        participantCount: _participants.length,
      ),
    );
    notifyListeners();
  }

  void removeFoodItem(String id) {
    _foodItems.removeWhere((item) => item.id == id);
    notifyListeners();
  }
}
