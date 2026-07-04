import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';

class FinanceScreen extends StatelessWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: const TabBar(
          indicatorColor: AppColors.primaryGold,
          labelColor: AppColors.primaryGold,
          unselectedLabelColor: AppColors.textMuted,
          tabs: [
            Tab(icon: Icon(Icons.receipt_long_outlined), text: 'Tagihan Aktif'),
            Tab(icon: Icon(Icons.history_toggle_off_outlined), text: 'Riwayat Lunas'),
          ],
        ),
        body: TabBarView(
          children: [
            // Tab 1: Tagihan Aktif
            _buildUnpaidTab(context, appState, isDark),
            
            // Tab 2: Riwayat Lunas
            _buildPaidTab(context, appState, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildUnpaidTab(BuildContext context, AppState appState, bool isDark) {
    final unpaidInvoices = appState.invoices.where((inv) => !inv.isPaid).toList();
    final totalUnpaid = appState.unpaidBillsTotal;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Total Tagihan Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: AppTheme.glassDecoration(context: context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TOTAL TAGIHAN BELUM DIBAYAR',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMuted,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Rp ${_formatCurrency(totalUnpaid)}',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: totalUnpaid > 0 ? AppColors.primaryGold : AppColors.success,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      totalUnpaid > 0 ? Icons.error_outline : Icons.check_circle_outline,
                      color: totalUnpaid > 0 ? AppColors.warning : AppColors.success,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      totalUnpaid > 0 
                        ? 'Mohon lakukan penyelesaian pembayaran sebelum jatuh tempo.'
                        : 'Kewajiban administrasi Anda telah terpenuhi. Terima kasih.',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.textMutedLight : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          
          Text(
            'Rincian Tagihan',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          
          Expanded(
            child: unpaidInvoices.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle_outline, size: 60, color: AppColors.success),
                        const SizedBox(height: 12),
                        const Text('Tidak ada tagihan aktif.'),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: unpaidInvoices.length,
                    itemBuilder: (context, idx) {
                      final inv = unpaidInvoices[idx];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primaryGold.withOpacity(0.15),
                            child: const Icon(Icons.payment, color: AppColors.primaryGold),
                          ),
                          title: Text(
                            inv.title,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Periode: ${inv.period} · Jatuh Tempo: ${inv.dueDate}', style: const TextStyle(fontSize: 11)),
                              const SizedBox(height: 4),
                              Text(
                                'Rp ${_formatCurrency(inv.amount)}',
                                style: const TextStyle(
                                  color: AppColors.primaryGold,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              backgroundColor: AppColors.primaryBlue,
                              foregroundColor: Colors.white,
                              textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            onPressed: () {
                              _showPaymentModal(context, appState, inv);
                            },
                            child: const Text('Bayar'),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaidTab(BuildContext context, AppState appState, bool isDark) {
    final paidInvoices = appState.invoices.where((inv) => inv.isPaid).toList();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Riwayat Transaksi Sukses',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          
          Expanded(
            child: paidInvoices.isEmpty
                ? const Center(child: Text('Belum ada riwayat pembayaran.'))
                : ListView.builder(
                    itemCount: paidInvoices.length,
                    itemBuilder: (context, idx) {
                      final inv = paidInvoices[idx];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          leading: const CircleAvatar(
                            backgroundColor: Colors.greenOpacity15,
                            child: Icon(Icons.check, color: Colors.green),
                          ),
                          title: Text(
                            inv.title,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('No. Bill: ${inv.id}', style: const TextStyle(fontSize: 10)),
                              Text('Lunas pada: ${inv.paidDate ?? "-"}', style: const TextStyle(fontSize: 11)),
                              const SizedBox(height: 4),
                              Text(
                                'Rp ${_formatCurrency(inv.amount)}',
                                style: const TextStyle(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.download, color: AppColors.primaryGold),
                            tooltip: 'Unduh Bukti Bayar',
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Mengunduh kuitansi ${inv.id}...'),
                                  backgroundColor: AppColors.success,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showPaymentModal(BuildContext context, AppState appState, Invoice invoice) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.between,
                children: [
                  const Text(
                    'Konfirmasi Pembayaran',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 12),
              Text(
                invoice.title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.between,
                children: [
                  const Text('Total Pembayaran', style: TextStyle(color: AppColors.textMuted)),
                  Text(
                    'Rp ${_formatCurrency(invoice.amount)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryGold),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Pilih Metode Transfer Bank:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 8),
              
              // Bank Options Simulator
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildBankOption('BSI Syariah', true),
                  _buildBankOption('Mandiri', false),
                  _buildBankOption('BRI', false),
                ],
              ),
              const SizedBox(height: 32),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    // Eksekusi pembayaran di provider
                    appState.payInvoice(invoice.id);
                    Navigator.of(ctx).pop();
                    
                    // Notifikasi sukses
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Pembayaran ${invoice.title} Berhasil dilakukan!'),
                        backgroundColor: AppColors.success,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  },
                  child: const Text('Konfirmasi & Bayar Sekarang'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBankOption(String name, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primaryGold.withOpacity(0.15) : Colors.transparent,
        border: Border.all(
          color: isSelected ? AppColors.primaryGold : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        name,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
          color: isSelected ? AppColors.primaryGold : AppColors.textMuted,
        ),
      ),
    );
  }

  String _formatCurrency(int val) {
    return val.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}

// Helper colors for UI transparency
extension CustomColors on Colors {
  static const Color greenOpacity15 = Color(0x2610B981);
}
