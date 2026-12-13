import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/bill_models.dart';
import '../theme/app_colors.dart';
import '../viewmodels/home_viewmodel.dart';
import '../viewmodels/tax_summary_viewmodel.dart';

class SummaryQrisView extends StatelessWidget {
  final TaxSummaryViewModel viewModel;

  const SummaryQrisView({super.key, required this.viewModel});

  void _showSaveHistoryDialog(BuildContext context) {
    final titleController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Simpan ke Riwayat'),
        content: TextField(
          controller: titleController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Judul Patungan',
            hintText: 'Contoh: Makan Siang Kantor',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final title = titleController.text.trim();
              if (title.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Masukkan judul patungan terlebih dahulu!'),
                  ),
                );
                return;
              }

              final now = DateTime.now();
              const months = [
                'Jan',
                'Feb',
                'Mar',
                'Apr',
                'Mei',
                'Jun',
                'Jul',
                'Agu',
                'Sep',
                'Okt',
                'Nov',
                'Des',
              ];

              final history = BillHistory(
                title: title,
                amount: viewModel.grandTotal,
                participantCount: viewModel.participants.length,
                date: '${now.day} ${months[now.month - 1]} ${now.year}',
                items: List.from(viewModel.foodItems),
                subtotal: viewModel.subtotal,
                taxAmount: viewModel.taxAmount,
                deliveryFee: viewModel.deliveryFee,
                discount: viewModel.discount,
                splitPerPerson: Map.from(viewModel.splitAmounts),
              );

              HomeViewModel.instance.addHistory(history);

              Navigator.pop(dialogContext);
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _copyToClipboard(BuildContext context, Map<String, int> splits) {
    final summaryText = splits.entries
        .map((e) => '${e.key}: ${CurrencyHelper.formatRupiah(e.value)}')
        .join('\n');
    Clipboard.setData(
      ClipboardData(
        text:
            'Tagihan PatunganYuk (${viewModel.formattedGrandTotal}):\n$summaryText',
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Rincian berhasil disalin untuk WA!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final splits = viewModel.splitAmounts;

    return Scaffold(
      backgroundColor: AppColors.darkHeader,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Ringkasan Bayar',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Tagihan',
                    style: TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  Text(
                    viewModel.formattedGrandTotal,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text(
                    'Receipt',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...splits.entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${entry.key}:',
                            style: const TextStyle(
                              color: AppColors.textBody,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            CurrencyHelper.formatRupiah(entry.value),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.qr_code_2,
                      size: 130,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'QRIS Statis Payer',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: () => _copyToClipboard(context, splits),
                  icon: const Icon(Icons.copy, size: 18, color: Colors.white),
                  label: const Text(
                    'Salin Teks WA',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white38),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => _showSaveHistoryDialog(context),
                  icon: const Icon(Icons.check_circle, size: 18),
                  label: const Text('Selesai & Simpan Riwayat'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
