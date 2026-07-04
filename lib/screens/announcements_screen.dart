import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  bool _showOnlyBookmarks = false;

  final List<String> _categories = ['Semua', 'Akademik', 'Kegiatan', 'Finansial', 'Infrastruktur'];

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Filter announcements
    final filteredAnnouncements = appState.allAnnouncements.where((ann) {
      final matchesSearch = ann.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          ann.content.toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesCategory = _selectedCategory == 'Semua' || ann.category == _selectedCategory;
      
      final matchesBookmark = !_showOnlyBookmarks || appState.isBookmarked(ann.id);

      return matchesSearch && matchesCategory && matchesBookmark;
    }).toList();

    return Scaffold(
      body: Column(
        children: [
          // Search & Filter Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                  style: TextStyle(color: isDark ? Colors.white : AppColors.textDark),
                  decoration: InputDecoration(
                    hintText: 'Cari pengumuman...',
                    hintStyle: const TextStyle(color: AppColors.textMuted),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Toggle Bookmarked Only
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Tampilkan favorit saja',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    Switch(
                      value: _showOnlyBookmarks,
                      onChanged: (val) {
                        setState(() {
                          _showOnlyBookmarks = val;
                        });
                      },
                      activeColor: AppColors.primaryGold,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Horizontal Categories Selector
                SizedBox(
                  height: 38,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    itemBuilder: (context, idx) {
                      final cat = _categories[idx];
                      final isSelected = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(
                            cat,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected 
                                ? (isDark ? AppColors.backgroundDark : Colors.white)
                                : (isDark ? AppColors.textLight : AppColors.textDark),
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: isDark ? AppColors.primaryGold : AppColors.primaryBlue,
                          backgroundColor: isDark ? AppColors.cardDark : Colors.white,
                          borderColor: BorderSide(
                            color: isSelected 
                              ? Colors.transparent 
                              : (isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade300),
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedCategory = cat;
                              });
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          
          // Announcements list
          Expanded(
            child: filteredAnnouncements.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.notifications_off_outlined,
                          size: 64,
                          color: isDark ? AppColors.textMutedLight : AppColors.textMuted,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Tidak ada pengumuman ditemukan',
                          style: TextStyle(
                            color: isDark ? AppColors.textMutedLight : AppColors.textMuted,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: filteredAnnouncements.length,
                    itemBuilder: (context, idx) {
                      final ann = filteredAnnouncements[idx];
                      final isBookmarked = appState.isBookmarked(ann.id);
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Category badge and Bookmark icon
                              Row(
                                mainAxisAlignment: MainAxisAlignment.between,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _getCategoryColor(ann.category).withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      ann.category,
                                      style: TextStyle(
                                        color: _getCategoryColor(ann.category),
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        ann.date,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isDark ? AppColors.textMutedLight : AppColors.textMuted,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        icon: Icon(
                                          isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                                          color: isBookmarked ? AppColors.primaryGold : null,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          appState.toggleBookmark(ann.id);
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              
                              // Announcement Title
                              Text(
                                ann.title,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 8),
                              
                              // Content Preview
                              Text(
                                ann.content,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontSize: 13,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 12),
                              
                              // Read More / Action Button
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Oleh: ${ann.sender}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontStyle: FontStyle.italic,
                                      color: isDark ? AppColors.textMutedLight : AppColors.textMuted,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) => AnnouncementDetailScreen(announcement: ann),
                                        ),
                                      );
                                    },
                                    child: Row(
                                      children: const [
                                        Text('Baca Selengkapnya', style: TextStyle(fontSize: 12, color: AppColors.primaryGold)),
                                        SizedBox(width: 4),
                                        Icon(Icons.arrow_forward, size: 12, color: AppColors.primaryGold),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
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

  Color _getCategoryColor(String cat) {
    switch (cat) {
      case 'Akademik':
        return Colors.blue;
      case 'Kegiatan':
        return Colors.purple;
      case 'Finansial':
        return AppColors.primaryGold;
      case 'Infrastruktur':
        return Colors.teal;
      default:
        return AppColors.primaryBlue;
    }
  }
}

class AnnouncementDetailScreen extends StatelessWidget {
  final Announcement announcement;

  const AnnouncementDetailScreen({super.key, required this.announcement});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pengumuman', style: TextStyle(fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Container(
          width: double.infinity,
          decoration: AppTheme.glassDecoration(context: context),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Badge & Date Row
              Row(
                mainAxisAlignment: MainAxisAlignment.between,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGold.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      announcement.category,
                      style: const TextStyle(
                        color: AppColors.primaryGold,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    announcement.date,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColors.textMutedLight : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Title
              Text(
                announcement.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Divider(height: 32, thickness: 1),
              
              // Content Text
              Text(
                announcement.content,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  height: 1.5,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 32),
              
              // Sender info card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? Colors.black.withOpacity(0.2) : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.campaign, color: AppColors.primaryGold),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pengirim Pengumuman',
                          style: TextStyle(fontSize: 10, color: AppColors.textMuted),
                        ),
                        Text(
                          announcement.sender,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
