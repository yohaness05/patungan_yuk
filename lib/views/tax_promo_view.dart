import 'package:flutter/material.dart';

import '../models/bill_models.dart';
import '../theme/app_colors.dart';
import '../viewmodels/tax_summary_viewmodel.dart';
import 'summary_qris_view.dart';

class TaxPromoView extends StatelessWidget {
  final TaxSummaryViewModel viewModel;

  const TaxPromoView({super.key, required this.viewModel});

  void _showAmountDialog({
    required BuildContext context,
    required String title,
    required int currentValue,
    required ValueChanged<int> onSave,
  }) {
    final controller = TextEditingController(
      text: currentValue > 0 ? currentValue.toString() : '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            prefixText: 'Rp ',
            hintText: '0 (kosongkan jika tidak ada)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = int.tryParse(controller.text.trim()) ?? 0;
              onSave(value);
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 48, 16, 24),
                decoration: const BoxDecoration(
                  color: AppColors.darkHeader,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(24),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Atur Pajak & Promo',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildSettingTile(
                      icon: Icons.delivery_dining,
                      title: 'Mode Pesan-Antar',
                      subtitle: viewModel.isDeliveryMode
                          ? 'Online (ON)'
                          : 'Offline (OFF)',
                      trailing: Switch(
                        value: viewModel.isDeliveryMode,
                        activeColor: AppColors.lightGreen,
                        onChanged: viewModel.toggleDeliveryMode,
                      ),
                    ),
                    const Divider(color: Colors.white24),
                    _buildSettingTile(
                      icon: Icons.receipt,
                      title: 'PPN / Pajak',
                      subtitle: viewModel.taxAmount > 0
                          ? viewModel.formattedTaxAmount
                          : 'Rp 0 (Tidak ada pajak)',
                      trailing: const Icon(
                        Icons.edit,
                        color: Colors.white54,
                        size: 18,
                      ),
                      onTap: () => _showAmountDialog(
                        context: context,
                        title: 'Nominal PPN / Pajak',
                        currentValue: viewModel.taxAmount,
                        onSave: viewModel.setTaxAmount,
                      ),
                    ),
                    const Divider(color: Colors.white24),
                    _buildSettingTile(
                      icon: Icons.local_shipping,
                      title: 'Ongkir',
                      subtitle: viewModel.isDeliveryMode
                          ? '${viewModel.formattedDeliveryFee} (Bagi Rata)'
                          : 'Rp 0 (Mode Offline)',
                      trailing: viewModel.isDeliveryMode
                          ? const Icon(
                              Icons.edit,
                              color: Colors.white54,
                              size: 18,
                            )
                          : null,
                      onTap: viewModel.isDeliveryMode
                          ? () => _showAmountDialog(
                              context: context,
                              title: 'Nominal Ongkir',
                              currentValue: viewModel.deliveryFee,
                              onSave: viewModel.setDeliveryFee,
                            )
                          : null,
                    ),
                    const Divider(color: Colors.white24),
                    _buildSettingTile(
                      icon: Icons.discount,
                      title: 'Diskon Promo',
                      subtitle: viewModel.discount > 0
                          ? '-${viewModel.formattedDiscount} (Proporsional)'
                          : 'Rp 0 (Tidak ada promo)',
                      trailing: const Icon(
                        Icons.edit,
                        color: Colors.white54,
                        size: 18,
                      ),
                      onTap: () => _showAmountDialog(
                        context: context,
                        title: 'Nominal Diskon Promo',
                        currentValue: viewModel.discount,
                        onSave: viewModel.setDiscount,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.darkHeader,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.auto_fix_high,
                                color: AppColors.lightGreen,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Smart Rounding',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Rp ${viewModel.smartRounding}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text(
                          'Offline',
                          style: TextStyle(
                            color: !viewModel.isDeliveryMode
                                ? AppColors.primaryGreen
                                : Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text('|', style: TextStyle(color: Colors.grey)),
                        Text(
                          'Online',
                          style: TextStyle(
                            color: viewModel.isDeliveryMode
                                ? AppColors.primaryGreen
                                : Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text('|', style: TextStyle(color: Colors.grey)),
                        const Text('Tax', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () async {
                          final result = await Navigator.push<BillHistory>(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  SummaryQrisView(viewModel: viewModel),
                            ),
                          );
                          if (result != null && context.mounted) {
                            Navigator.pop(context, result);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: const Text(
                          'Tampilkan Ringkasan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(icon, color: AppColors.lightGreen, size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }
}
