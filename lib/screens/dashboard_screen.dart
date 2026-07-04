import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../../lib/screens/announcements_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Hitung stat akademik
    double totalGrades = appState.academicRecords
        .fold(0.0, (sum, record) => sum + record.average);
    double avgGrade = totalGrades / appState.academicRecords.length;
    
    int totalAttendance = appState.academicRecords
        .fold(0, (sum, record) => sum + record.attendance);
    double avgAttendance = totalAttendance / appState.academicRecords.length;

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Profile Header Widget
              _buildProfileHeader(context, appState, isDark),
              const SizedBox(height: 20),
              
              // 2. Finance Summary card (Glow Deep Blue card)
              _buildFinanceCard(context, appState, isDark),
              const SizedBox(height: 20),
              
              // 3. Quick Stats row
              _buildQuickStats(context, avgGrade, avgAttendance, appState.allAnnouncements.length, isDark),
              const SizedBox(height: 24),
              
              // 4. Quick Actions
              Text(
                'Menu Utama',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              _buildQuickActions(context, isDark),
              const SizedBox(height: 24),
              
              // 5. Short announcements highlight
              Row(
                mainAxisAlignment: MainAxisAlignment.between,
                children: [
                  Text(
                    'Pengumuman Terbaru',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  TextButton(
                    onPressed: () {
                      // Ini bisa di-trigger untuk mengganti tab ke Pengumuman
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Gunakan Navigasi Bawah untuk melihat semua pengumuman'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    child: const Text('Lihat Semua', style: TextStyle(color: AppColors.primaryGold)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildAnnouncementsHighlight(context, appState, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, AppState appState, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassDecoration(context: context),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryGold, width: 2),
            ),
            child: CircleAvatar(
              radius: 28,
              backgroundColor: isDark ? AppColors.accentBlue : AppColors.primaryBlue.withOpacity(0.1),
              child: Text(
                appState.studentName.substring(0, 2).toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGold,
                  fontSize: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appState.studentName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'NIS: ${appState.studentNis}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.textMutedLight : AppColors.textMuted,
                  ),
                ),
                Text(
                  appState.studentClass,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.glowGold : AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
          // Ringbell Icon / Quick Profile Check
          Icon(
            Icons.verified_user,
            color: isDark ? AppColors.primaryGold : AppColors.success,
            size: 26,
          ),
        ],
      ),
    );
  }

  Widget _buildFinanceCard(BuildContext context, AppState appState, bool isDark) {
    int unpaidTotal = appState.unpaidBillsTotal;
    bool hasUnpaid = unpaidTotal > 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.cardGlowGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primaryGold.withOpacity(isDark ? 0.3 : 0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(isDark ? 0.5 : 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.between,
            children: const [
              Text(
                'STATUS KEUANGAN',
                style: TextStyle(
                  color: AppColors.textMutedLight,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              Icon(Icons.payment, color: AppColors.primaryGold, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            hasUnpaid ? 'Ada Tagihan Belum Dibayar' : 'Semua Tagihan Lunas',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            hasUnpaid 
              ? 'Rp ${unpaidTotal.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}'
              : 'Rp 0',
            style: TextStyle(
              color: hasUnpaid ? AppColors.glowGold : AppColors.success,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                hasUnpaid ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                color: hasUnpaid ? AppColors.warning : AppColors.success,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                hasUnpaid 
                  ? 'Jatuh tempo SPP terdekat: 10 Juli 2026'
                  : 'Terima kasih telah membayar tepat waktu',
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(
    BuildContext context, 
    double avgGrade, 
    double avgAttendance, 
    int announcementCount, 
    bool isDark
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildStatItem(
            context, 
            'IP Kunci', 
            avgGrade.toStringAsFixed(1), 
            Icons.auto_awesome, 
            AppColors.primaryGold,
            isDark
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatItem(
            context, 
            'Kehadiran', 
            '${avgAttendance.toStringAsFixed(0)}%', 
            Icons.calendar_today, 
            Colors.blue,
            isDark
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatItem(
            context, 
            'Informasi', 
            '$announcementCount Baru', 
            Icons.info_outline, 
            AppColors.success,
            isDark
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(
    BuildContext context, 
    String label, 
    String value, 
    IconData icon, 
    Color color,
    bool isDark
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: AppTheme.glassDecoration(context: context),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isDark ? AppColors.textMutedLight : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isDark) {
    final actions = [
      {'name': 'Jadwal', 'icon': Icons.menu_book, 'color': AppColors.primaryBlue},
      {'name': 'Rapor', 'icon': Icons.trending_up, 'color': AppColors.primaryGold},
      {'name': 'Billing', 'icon': Icons.receipt_long, 'color': AppColors.success},
      {'name': 'Kontak', 'icon': Icons.phone_in_talk, 'color': Colors.purple},
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: actions.map((act) {
        return Column(
          children: [
            InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Menu ${act['name']} dapat diakses dari tab navigasi bawah.'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardDark : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.15 : 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    )
                  ]
                ),
                child: Icon(
                  act['icon'] as IconData,
                  color: act['color'] as Color,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              act['name'] as String,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
            )
          ],
        );
      }).toList(),
    );
  }

  Widget _buildAnnouncementsHighlight(BuildContext context, AppState appState, bool isDark) {
    // Tampilkan 2 pengumuman teratas
    final highlights = appState.allAnnouncements.take(2).toList();
    
    return Column(
      children: highlights.map((ann) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: ann.title.contains('UAS')
                  ? AppColors.primaryGold.withOpacity(0.15)
                  : AppColors.primaryBlue.withOpacity(0.15),
              child: Icon(
                ann.title.contains('UAS') ? Icons.school : Icons.campaign_outlined,
                color: ann.title.contains('UAS') ? AppColors.primaryGold : AppColors.primaryBlue,
              ),
            ),
            title: Text(
              ann.title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              ann.content,
              style: const TextStyle(fontSize: 11),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 12),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => AnnouncementDetailScreen(announcement: ann),
                ),
              );
            },
          ),
        );
      }).toList(),
    );
  }
}
