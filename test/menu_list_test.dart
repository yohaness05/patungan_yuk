import 'package:flutter_test/flutter_test.dart';
import 'package:patungan_yuk/viewmodels/manage_bill_viewmodel.dart';

void main() {
  group('Pengujian Pengelolaan List Menu (ManageBillViewModel)', () {
    // Test 1: Menguji input beberapa item menu sekaligus dan cek subtotalnya
    test('Berhasil menambahkan beberapa menu ke dalam list dan menghitung subtotal', () {
      // Arrange (Siapkan ViewModel dan peserta)
      final viewModel = ManageBillViewModel();
      viewModel.addParticipant('Raka');
      viewModel.addParticipant('Budi');
      final peserta = viewModel.participants;

      // Act (Inputkan 3 item menu ke dalam list)
      viewModel.addFoodItem('Ayam Bakar', 35000, [peserta[0]]);
      viewModel.addFoodItem('Es Teh Manis', 10000, [peserta[1]]);
      viewModel.addFoodItem('Kentang Goreng', 25000, peserta); // Dipesan berdua

      // Assert (Pastikan jumlah item di list = 3 dan subtotal = 70.000)
      expect(viewModel.foodItems.length, equals(3));
      expect(viewModel.foodItems[0].title, equals('Ayam Bakar'));
      expect(viewModel.foodItems[2].orderedBy.length, equals(2));
      expect(viewModel.subtotal, equals(70000));
      expect(viewModel.formattedSubtotal, equals('Rp 70.000'));
    });

    // Test 2: Validasi input menu yang salah/kosong tidak boleh masuk ke list
    test('Menolak input menu jika nama kosong, harga <= 0, atau belum memilih pemesan', () {
      // Arrange
      final viewModel = ManageBillViewModel();
      viewModel.addParticipant('Raka');
      final peserta = viewModel.participants;

      // Act (Coba input data yang tidak valid)
      viewModel.addFoodItem('', 20000, peserta); // Nama kosong
      viewModel.addFoodItem('Nasi Putih', 0, peserta); // Harga 0
      viewModel.addFoodItem('Kerupuk', -5000, peserta); // Harga minus
      viewModel.addFoodItem('Sate Ayam', 30000, []); // Pemesan kosong

      // Assert (List menu harus tetap kosong dan subtotal tetap 0)
      expect(viewModel.foodItems.isEmpty, isTrue);
      expect(viewModel.subtotal, equals(0));
    });

    // Test 3: Menghapus salah satu menu dari list dan memastikan subtotal berkurang
    test('Menghapus item menu dari list mengurangi jumlah item dan subtotal otomatis', () {
      // Arrange
      final viewModel = ManageBillViewModel();
      viewModel.addParticipant('Raka');
      final peserta = viewModel.participants;

      viewModel.addFoodItem('Mie Goreng', 20000, peserta);
      viewModel.addFoodItem('Jus Alpukat', 15000, peserta);
      final idMenuPertama = viewModel.foodItems.first.id;

      // Act (Hapus item pertama yaitu Mie Goreng)
      viewModel.removeFoodItem(idMenuPertama);

      // Assert (Tersisa 1 item yaitu Jus Alpukat dengan subtotal Rp 15.000)
      expect(viewModel.foodItems.length, equals(1));
      expect(viewModel.foodItems.first.title, equals('Jus Alpukat'));
      expect(viewModel.subtotal, equals(15000));
    });
  });
}
