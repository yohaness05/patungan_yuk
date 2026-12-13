import 'package:flutter/material.dart';

import '../models/bill_models.dart';
import '../theme/app_colors.dart';
import '../viewmodels/manage_bill_viewmodel.dart';
import '../viewmodels/tax_summary_viewmodel.dart';
import '../widgets/food_item_card.dart';
import 'tax_promo_view.dart';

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

  void _showAddFoodDialog() {
    if (_viewModel.participants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tambahkan minimal 1 peserta terlebih dahulu!'),
        ),
      );
      return;
    }

    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final Set<String> selectedParticipantIds = {};

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Tambah Menu'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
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
                  const SizedBox(height: 16),
                  const Text(
                    'Dipesan oleh siapa?',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: _viewModel.participants.map((p) {
                      final isSelected = selectedParticipantIds.contains(p.id);
                      return FilterChip(
                        label: Text(p.name),
                        selected: isSelected,
                        selectedColor: AppColors.primaryGreen.withValues(
                          alpha: 0.2,
                        ),
                        checkmarkColor: AppColors.primaryGreen,
                        onSelected: (selected) {
                          setDialogState(() {
                            if (selected) {
                              selectedParticipantIds.add(p.id);
                            } else {
                              selectedParticipantIds.remove(p.id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  final price = int.tryParse(priceController.text) ?? 0;
                  final orderedBy = _viewModel.participants
                      .where((p) => selectedParticipantIds.contains(p.id))
                      .toList();

                  if (nameController.text.trim().isEmpty ||
                      price <= 0 ||
                      orderedBy.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Isi nama, harga, dan pilih minimal 1 pemesan!',
                        ),
                      ),
                    );
                    return;
                  }

                  _viewModel.addFoodItem(nameController.text, price, orderedBy);
                  Navigator.pop(context);
                },
                child: const Text('Tambah'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _onNavTapped(int index) async {
    _viewModel.setNavIndex(index);
    if (index == 2) {
      if (_viewModel.participants.isEmpty || _viewModel.foodItems.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Isi peserta dan daftar menu terlebih dahulu!'),
          ),
        );
        return;
      }

      final result = await Navigator.push<BillHistory>(
        context,
        MaterialPageRoute(
          builder: (_) => TaxPromoView(
            viewModel: TaxSummaryViewModel(
              subtotal: _viewModel.subtotal,
              participants: _viewModel.participants,
              foodItems: _viewModel.foodItems,
            ),
          ),
        ),
      );
      if (result != null && context.mounted) {
        Navigator.pop(context, result);
      }
    }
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
                        child: _viewModel.foodItems.isEmpty
                            ? Center(
                                child: Text(
                                  'Belum ada menu.\nTambah peserta lalu klik "+ Tambah Menu".',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.grey.shade500),
                                ),
                              )
                            : ListView.builder(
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
    final List<Widget> participantWidgets = _viewModel.participants
        .map<Widget>(
          (p) => Padding(
            padding: const EdgeInsets.only(right: 10),
            child: _buildParticipantTile(p),
          ),
        )
        .toList();
    participantWidgets.add(_buildAddParticipantTile());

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
            child: Row(children: participantWidgets),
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
    const navItems = [
      (Icons.home, 'Beranda'),
      (Icons.people, 'Peserta'),
      (Icons.receipt_long, 'Tagihan'),
      (Icons.settings, 'Pengaturan'),
    ];
    return BottomNavigationBar(
      currentIndex: _viewModel.selectedNavIndex,
      onTap: _onNavTapped,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primaryGreen,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: false,
      items: navItems
          .map((e) => BottomNavigationBarItem(icon: Icon(e.$1), label: e.$2))
          .toList(),
    );
  }
}
