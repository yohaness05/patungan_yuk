import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patungan_yuk/models/bill_models.dart';
import 'package:patungan_yuk/viewmodels/manage_bill_viewmodel.dart';
import 'package:patungan_yuk/viewmodels/tax_summary_viewmodel.dart';

void main() {
  group('PatunganYuk Bill & Split Calculation Unit Tests', () {
    // Test 1: Menguji format mata uang Rupiah
    test('CurrencyHelper formats integer into Rupiah string correctly', () {
      // Arrange (Siapkan data awal)
      const int amount = 125000;

      // Act (Jalankan fungsi yang diuji)
      final String formatted = CurrencyHelper.formatRupiah(amount);

      // Assert (Verifikasi hasil sesuai harapan)
      expect(formatted, equals('Rp 125.000'));
    });

    // Test 2: Menguji penambahan peserta dan menu pada ManageBillViewModel
    test('ManageBillViewModel adds participant, food item, and calculates subtotal', () {
      // Arrange
      final manageViewModel = ManageBillViewModel();
      manageViewModel.addParticipant('Raka');
      manageViewModel.addParticipant('Andi');
      final participants = manageViewModel.participants;

      // Act
      manageViewModel.addFoodItem('Nasi Goreng', 45000, [participants[0]]);
      manageViewModel.addFoodItem('Pizza Sharing', 100000, participants);

      // Assert
      expect(manageViewModel.participants.length, equals(2));
      expect(manageViewModel.foodItems.length, equals(2));
      expect(manageViewModel.subtotal, equals(145000));
    });

    // Test 3: Menguji perhitungan total akhir (Pajak, Ongkir, Diskon, Smart Rounding)
    test('TaxSummaryViewModel calculates grandTotal with tax, delivery, discount, and smart rounding', () {
      // Arrange
      final p1 = Participant(id: '1', name: 'Raka', avatarColor: Colors.teal);
      final p2 = Participant(id: '2', name: 'Andi', avatarColor: Colors.orange);
      final items = [
        FoodItem(
          id: '101',
          title: 'Menu A',
          price: 100000,
          icon: Icons.fastfood,
          orderedBy: [p1, p2],
        ),
      ];

      final taxViewModel = TaxSummaryViewModel(
        subtotal: 100000,
        participants: [p1, p2],
        foodItems: items,
      );

      // Act
      taxViewModel.toggleDeliveryMode(true);
      taxViewModel.setTaxAmount(11000); // + Rp 11.000
      taxViewModel.setDeliveryFee(15000); // + Rp 15.000
      taxViewModel.setDiscount(20000); // - Rp 20.000
      // Raw total = 100.000 + 11.000 + 15.000 - 20.000 = 106.000 (kelipatan 500, tidak perlu pembulatan)

      // Assert
      expect(taxViewModel.grandTotal, equals(106000));
      expect(taxViewModel.formattedGrandTotal, equals('Rp 106.000'));
    });

    // Test 4: Menguji pembagian tagihan per orang secara proporsional
    test('TaxSummaryViewModel splits bill proportionally based on each participant order', () {
      // Arrange
      final p1 = Participant(id: '1', name: 'Raka', avatarColor: Colors.teal);
      final p2 = Participant(id: '2', name: 'Andi', avatarColor: Colors.orange);

      // Raka pesan Rp 75.000 (75%), Andi pesan Rp 25.000 (25%). Total subtotal = Rp 100.000
      final items = [
        FoodItem(
          id: '101',
          title: 'Steak',
          price: 75000,
          icon: Icons.fastfood,
          orderedBy: [p1],
        ),
        FoodItem(
          id: '102',
          title: 'Es Teh',
          price: 25000,
          icon: Icons.local_drink,
          orderedBy: [p2],
        ),
      ];

      final taxViewModel = TaxSummaryViewModel(
        subtotal: 100000,
        participants: [p1, p2],
        foodItems: items,
      );
      taxViewModel.toggleDeliveryMode(false); // Tanpa ongkir
      taxViewModel.setTaxAmount(0);
      taxViewModel.setDiscount(0);

      // Act
      final splits = taxViewModel.splitAmounts;

      // Assert
      expect(splits['Raka'], equals(75000));
      expect(splits['Andi'], equals(25000));
    });
  });
}
