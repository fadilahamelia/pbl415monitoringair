import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class NotificationItem {
  final String title;
  final String description;
  final String time;
  final String category;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;

  NotificationItem({
    required this.title,
    required this.description,
    required this.time,
    required this.category,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
  });
}

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  String _selectedTab = 'Semua';
  final TextEditingController _searchController = TextEditingController();

  final List<NotificationItem> _todayNotifications = [
    NotificationItem(
      title: 'TDS Mendekati Batas Atas',
      description: 'Sensor TDS mendeteksi 312 ppm. Mohon pantau baik penampung.',
      time: '14:32',
      category: 'PERINGATAN',
      icon: Icons.warning,
      iconColor: AppColors.white,
      backgroundColor: AppColors.warningOrange,
    ),
    NotificationItem(
      title: 'Kalibrasi Berhasil',
      description: 'Kalibrasi sensor pH pada perangkat ESP32 telah selesai.',
      time: '10:15',
      category: 'SISTEM',
      icon: Icons.check_circle,
      iconColor: AppColors.white,
      backgroundColor: AppColors.accentGreen,
    ),
  ];

  final List<NotificationItem> _yesterdayNotifications = [
    NotificationItem(
      title: 'Update Firmware v1.2.4',
      description: 'Pembaruan sistem tersedia untuk meningkatkan stabilitas koneksi.',
      time: 'Kemarin',
      category: 'SISTEM',
      icon: Icons.info,
      iconColor: AppColors.white,
      backgroundColor: AppColors.primaryBlue,
    ),
  ];

  List<NotificationItem> _getTodayFiltered() {
    return _todayNotifications.where((item) {
      if (_selectedTab != 'Semua') {
        if (_selectedTab == 'Peringatan') {
          if (item.category != 'PERINGATAN') return false;
        } else if (_selectedTab == 'Sistem') {
          if (item.category != 'SISTEM') return false;
        }
      }
      if (_searchController.text.isNotEmpty) {
        if (!item.title.toLowerCase().contains(_searchController.text.toLowerCase())) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  List<NotificationItem> _getYesterdayFiltered() {
    return _yesterdayNotifications.where((item) {
      if (_selectedTab != 'Semua') {
        if (_selectedTab == 'Peringatan') {
          if (item.category != 'PERINGATAN') return false;
        } else if (_selectedTab == 'Sistem') {
          if (item.category != 'SISTEM') return false;
        }
      }
      if (_searchController.text.isNotEmpty) {
        if (!item.title.toLowerCase().contains(_searchController.text.toLowerCase())) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryBlue),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: AppColors.primaryBlue),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {});
                },
                decoration: const InputDecoration(
                  hintText: 'Cari notifikasi...',
                  hintStyle: TextStyle(color: AppColors.textSecondary),
                  prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),

            // Filter Tabs
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildFilterTab('Semua'),
                    const SizedBox(width: 8),
                    _buildFilterTab('Peringatan'),
                    const SizedBox(width: 8),
                    _buildFilterTab('Sistem'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Notifications List
            Builder(
              builder: (context) {
                final todayFiltered = _getTodayFiltered();
                final yesterdayFiltered = _getYesterdayFiltered();
                
                if (todayFiltered.isEmpty && yesterdayFiltered.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.notifications_none,
                            size: 64,
                            color: AppColors.textSecondary.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Tidak ada notifikasi',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColors.textSecondary.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ..._buildNotificationSections(),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTab(String label) {
    final isSelected = _selectedTab == label;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedTab = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryBlue : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: AppColors.primaryBlue.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? AppColors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildNotificationSections() {
    final todayFiltered = _getTodayFiltered();
    final yesterdayFiltered = _getYesterdayFiltered();

    List<Widget> sections = [];

    if (todayFiltered.isNotEmpty) {
      sections.addAll([
        const Text(
          'HARI INI',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 12),
        ...todayFiltered.map((notification) => _buildNotificationItem(notification)),
        const SizedBox(height: 24),
      ]);
    }

    if (yesterdayFiltered.isNotEmpty) {
      sections.addAll([
        const Text(
          'KEMARIN',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: AppColors.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 12),
        ...yesterdayFiltered.map((notification) => _buildNotificationItem(notification)),
      ]);
    }

    return sections;
  }

  Widget _buildNotificationItem(NotificationItem notification) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: notification.backgroundColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              notification.icon,
              color: notification.iconColor,
              size: 20,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  notification.description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(notification.category).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    notification.category,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _getCategoryColor(notification.category),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                notification.time,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'PERINGATAN':
        return AppColors.warningOrange;
      case 'SISTEM':
        return AppColors.primaryBlue;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
