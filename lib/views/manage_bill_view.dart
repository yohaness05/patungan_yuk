import 'package:flutter/material.dart';

import '../models/bill_models.dart';
import '../theme/app_colors.dart';
import '../viewmodels/manage_bill_viewmodel.dart';
import '../widgets/food_item_card.dart';

class ManageBillView extends StatefulWidget {
  const ManageBillView({super.key});

  @override
  State<ManageBillView> createState() => _ManageBillViewState();
}

class _ManageBillViewState extends State<ManageBillView> {
  final ManageBillViewModel _viewModel = ManageBillViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showAddParticipantDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Peserta'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Masukkan nama peserta'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              _viewModel.addParticipant(controller.text);
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  // Dialog baru untuk menambah item menu makanan
  void _showAddFoodDialog() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Menu'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                hintText: 'Nama makanan/minuman',
              ),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'Harga (contoh: 25000)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final price = int.tryParse(priceController.text) ?? 0;
              _viewModel.addFoodItem(nameController.text, price);
              Navigator.pop(context);
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        return Scaffold(
          body: Column(
            children: [
              _buildTopSection(),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Baris Judul Item List + Tombol Tambah Menu
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Item List',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _showAddFoodDialog,
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Tambah Menu'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primaryGreen,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: _viewModel.foodItems.length,
                          itemBuilder: (context, index) {
                            final item = _viewModel.foodItems[index];
                            return FoodItemCard(
                              item: item,
                              onDelete: () =>
                                  _viewModel.removeFoodItem(item.id),
                            );
                          },
                        ),
                      ),
                      _buildSummarySection(),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: _buildBottomNav(),
        );
      },
    );
  }

  Widget _buildTopSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 48, 16, 20),
      color: AppColors.darkHeader,
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 8),
              const Text(
                'Kelola Tagihan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ..._viewModel.participants.map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: _buildParticipantTile(p),
                  ),
                ),
                _buildAddParticipantTile(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantTile(Participant participant) {
    return Container(
      width: 72,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: participant.avatarColor,
            child: const Icon(Icons.person, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 6),
          Text(
            participant.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildAddParticipantTile() {
    return InkWell(
      onTap: _showAddParticipantDialog,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 72,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.lightGreen,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Column(
          children: [
            SizedBox(
              height: 36,
              child: Icon(Icons.add, color: Colors.white, size: 24),
            ),
            SizedBox(height: 6),
            Text('Tambah', style: TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildSummarySection() {
    return Column(
      children: [
        const Divider(),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Subtotal', style: TextStyle(color: Colors.black87)),
            Text(
              _viewModel.formattedSubtotal,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Total Participants',
              style: TextStyle(color: Colors.black87),
            ),
            Text(
              '${_viewModel.participants.length} Orang',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _viewModel.selectedNavIndex,
      onTap: _viewModel.setNavIndex,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primaryGreen,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: false,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
        BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Peserta'),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long),
          label: 'Tagihan',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          label: 'Pengaturan',
        ),
      ],
    );
  }
}
