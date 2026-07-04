import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';

class AcademicScreen extends StatelessWidget {
  const AcademicScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Hitung rata-rata akademis keseluruhan
    double totalGrades = appState.academicRecords
        .fold(0.0, (sum, record) => sum + record.average);
    double avgGrade = totalGrades / appState.academicRecords.length;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: const TabBar(
          indicatorColor: AppColors.primaryGold,
          labelColor: AppColors.primaryGold,
          unselectedLabelColor: AppColors.textMuted,
          tabs: [
            Tab(icon: Icon(Icons.stars), text: 'Nilai Akademik'),
            Tab(icon: Icon(Icons.schedule), text: 'Jadwal Pesantren'),
          ],
        ),
        body: TabBarView(
          children: [
            // Tab 1: Nilai Akademik
            _buildGradesTab(context, appState, avgGrade, isDark),
            
            // Tab 2: Jadwal Pesantren
            _buildScheduleTab(context, appState, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildGradesTab(BuildContext context, AppState appState, double avgGrade, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // GPA / IPK Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: AppTheme.glassDecoration(context: context),
            child: Row(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 72,
                      height: 72,
                      child: CircularProgressIndicator(
                        value: avgGrade / 100,
                        strokeWidth: 8,
                        color: AppColors.primaryGold,
                        backgroundColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade200,
                      ),
                    ),
                    Text(
                      avgGrade.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  ],
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rata-rata Nilai (IP)',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Muhammad Faalih saat ini berada di peringkat atas kelas VIII-A. Pertahankan prestasinya!',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.textMutedLight : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          Text(
            'Daftar Nilai Mata Pelajaran',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          
          // Grades list cards
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: appState.academicRecords.length,
            itemBuilder: (context, idx) {
              final record = appState.academicRecords[idx];
              
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: _getTypeColor(record.type).withOpacity(0.15),
                    child: Text(
                      record.letterGrade,
                      style: TextStyle(
                        color: _getTypeColor(record.type),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    record.subject,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    'Kategori: ${record.type} · Kehadiran: ${record.attendance}%',
                    style: const TextStyle(fontSize: 11),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Divider(height: 1),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildGradeSubItem('Ujian Tengah (UTS)', record.midterm.toStringAsFixed(0)),
                              _buildGradeSubItem('Ujian Akhir (UAS)', record.finalExam.toStringAsFixed(0)),
                              _buildGradeSubItem('Rata-rata Kelas', '83'),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.black.withOpacity(0.2) : Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: const [
                                    Icon(Icons.edit_note, size: 16, color: AppColors.primaryGold),
                                    SizedBox(width: 4),
                                    Text(
                                      'Catatan Asatidz / Pengajar:',
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryGold),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  record.notes,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                    color: isDark ? AppColors.textLight : AppColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGradeSubItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildScheduleTab(BuildContext context, AppState appState, bool isDark) {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: appState.scheduleList.length,
      itemBuilder: (context, idx) {
        final item = appState.scheduleList[idx];
        
        return IntrinsicHeight(
          child: Row(
            children: [
              // Timeline line / indicator
              Column(
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: AppColors.primaryGold,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? AppColors.backgroundDark : Colors.white,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryGold.withOpacity(0.4),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(
                      width: 2,
                      color: idx == appState.scheduleList.length - 1
                          ? Colors.transparent
                          : AppColors.textMuted.withOpacity(0.3),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              
              // Timeline Content card
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? Colors.white.withOpacity(0.04) : Colors.grey.shade100,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['time'] ?? '',
                        style: TextStyle(
                          color: AppColors.primaryGold,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['activity'] ?? '',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'Al-Quran':
        return Colors.green;
      case 'Praktik':
        return Colors.teal;
      case 'Teori':
        return Colors.blue;
      default:
        return AppColors.primaryBlue;
    }
  }
}
