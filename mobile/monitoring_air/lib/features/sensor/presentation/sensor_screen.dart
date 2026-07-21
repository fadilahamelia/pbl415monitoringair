import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../dashboard/data/models/dashboard_overview.dart';
import '../../dashboard/data/services/dashboard_api_service.dart';
import './screens/turbidity_detail_screen.dart';
import './screens/temperature_detail_screen.dart';
import './screens/ph_detail_screen.dart';
import './screens/tds_detail_screen.dart';

class SensorScreen extends StatefulWidget {
  const SensorScreen({super.key});

  @override
  State<SensorScreen> createState() => _SensorScreenState();
}

class _SensorScreenState extends State<SensorScreen> {
  final DashboardApiService _apiService = const DashboardApiService();
  late Future<DashboardOverview> _overviewFuture = _apiService.fetchDashboardOverview('24h');

  @override
  void initState() {
    super.initState();
    // Inisialisasi sudah dilakukan di deklarasi variabel
  }

  Future<void> _refreshData() async {
    setState(() {
      _overviewFuture = _apiService.fetchDashboardOverview('24h');
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : AppColors.primaryBlue,
        elevation: 0,
        title: const Text(
          'All Sensor',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.white),
            onPressed: _refreshData,
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: AppColors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: FutureBuilder<DashboardOverview>(
        future: _overviewFuture,
        builder: (context, snapshot) {
          final bool isOffline = snapshot.hasError;
          final bool isLoading = snapshot.connectionState == ConnectionState.waiting;
          final DashboardOverview? overview = snapshot.data;
          final bool deviceOnline = overview?.device.online ?? false;

          return RefreshIndicator(
            onRefresh: _refreshData,
            color: AppColors.primaryBlue,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusHeader(
                    isOffline: isOffline,
                    isLoading: isLoading,
                    deviceOnline: deviceOnline,
                    updatedLabel: overview?.latest.updatedLabel,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 24),
                  
                  // Turbidity
                  _SensorCard(
                    icon: Icons.opacity,
                    title: 'Turbidity',
                    value: isOffline ? '--' : (overview?.latest.metrics['turbidity']?.value.toStringAsFixed(1) ?? '--'),
                    unit: 'NTU',
                    status: isOffline ? 'OFF' : (overview?.latest.metrics['turbidity']?.status ?? 'UNKNOWN'),
                    statusColor: isOffline ? AppColors.textSecondary : _statusColor(overview?.latest.metrics['turbidity']?.statusLevel),
                    isOffline: isOffline,
                    isDark: isDark,
                    onTap: isOffline ? null : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TurbidityDetailScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  
                  // pH Level
                  _SensorCard(
                    icon: Icons.water_drop,
                    title: 'pH Level',
                    value: isOffline ? '--' : (overview?.latest.metrics['ph']?.value.toStringAsFixed(1) ?? '--'),
                    unit: 'PH',
                    status: isOffline ? 'OFF' : (overview?.latest.metrics['ph']?.status ?? 'UNKNOWN'),
                    statusColor: isOffline ? AppColors.textSecondary : _statusColor(overview?.latest.metrics['ph']?.statusLevel),
                    isOffline: isOffline,
                    isDark: isDark,
                    onTap: isOffline ? null : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PhDetailScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  
                  // TDS
                  _SensorCard(
                    icon: Icons.filter_alt,
                    title: 'TDS',
                    value: isOffline ? '--' : (overview?.latest.metrics['tds']?.value.toStringAsFixed(0) ?? '--'),
                    unit: 'PPM',
                    status: isOffline ? 'OFF' : (overview?.latest.metrics['tds']?.status ?? 'UNKNOWN'),
                    statusColor: isOffline ? AppColors.textSecondary : _statusColor(overview?.latest.metrics['tds']?.statusLevel),
                    isOffline: isOffline,
                    isDark: isDark,
                    onTap: isOffline ? null : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TDSDetailScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  
                  // Temperature
                  _SensorCard(
                    icon: Icons.thermostat,
                    title: 'Temperature',
                    value: isOffline ? '--' : (overview?.latest.metrics['temperature']?.value.toStringAsFixed(1) ?? '--'),
                    unit: '°C',
                    status: isOffline ? 'OFF' : (overview?.latest.metrics['temperature']?.status ?? 'UNKNOWN'),
                    statusColor: isOffline ? AppColors.textSecondary : _statusColor(overview?.latest.metrics['temperature']?.statusLevel),
                    isOffline: isOffline,
                    isDark: isDark,
                    onTap: isOffline ? null : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TemperatureDetailScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  
                  _buildInsightCard(isOffline, overview?.latest.currentCondition, isDark),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusHeader({
    required bool isOffline,
    required bool isLoading,
    required bool deviceOnline,
    String? updatedLabel,
    required bool isDark,
  }) {
    final bool showLive = !isOffline && !isLoading && deviceOnline;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: showLive ? AppColors.dangerRed : AppColors.textSecondary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                showLive ? 'LIVE MONITORING' : 'OFFLINE MODE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: showLive ? AppColors.white : (isDark ? Colors.white70 : AppColors.textSecondary),
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              showLive ? 'Real-time Metrics' : 'Sensors Disconnected',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              isOffline ? 'No Connection' : 'Update: ${updatedLabel ?? 'Now'}',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white54 : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: (isOffline ? AppColors.dangerRed : (isLoading ? AppColors.warningOrange : AppColors.accentGreen)).withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                isOffline ? 'OFFLINE' : (isLoading ? 'SYNCING' : 'ONLINE'),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isOffline ? AppColors.dangerRed : (isLoading ? AppColors.warningOrange : AppColors.accentGreen),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInsightCard(bool isOffline, String? condition, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (isOffline ? AppColors.dangerRed : AppColors.warningOrange).withOpacity(0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (isOffline ? AppColors.dangerRed : AppColors.warningOrange).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isOffline ? Icons.cloud_off : Icons.info_outline,
              color: isOffline ? AppColors.dangerRed : AppColors.warningOrange,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOffline ? 'Backend Error' : 'System Insight',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isOffline 
                    ? 'Tidak dapat terhubung ke server. Pastikan backend di localhost:3000 sudah berjalan dan device dalam jaringan yang sama.'
                    : (condition ?? 'Menunggu data dari sensor...'),
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white70 : AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String? statusLevel) {
    switch (statusLevel) {
      case 'warning':
        return AppColors.warningOrange;
      case 'danger':
        return AppColors.dangerRed;
      case 'good':
        return AppColors.accentGreen;
      default:
        return AppColors.textSecondary;
    }
  }
}

class _SensorCard extends StatelessWidget {
  const _SensorCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.unit,
    required this.status,
    required this.statusColor,
    this.onTap,
    required this.isOffline,
    required this.isDark,
  });

  final IconData icon;
  final String title;
  final String value;
  final String unit;
  final String status;
  final Color statusColor;
  final VoidCallback? onTap;
  final bool isOffline;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: isOffline ? 0.7 : 1.0,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: isOffline ? Border.all(color: Colors.grey.withOpacity(0.1)) : null,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isOffline 
                    ? (isDark ? Colors.white10 : AppColors.gray.withOpacity(0.3)) 
                    : (isDark ? const Color(0xFF2C2C2C) : AppColors.lightBlue),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: isOffline 
                    ? (isDark ? Colors.white38 : AppColors.textSecondary) 
                    : (isDark ? Colors.white70 : AppColors.primaryBlue),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.white70 : AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          value,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isOffline 
                              ? (isDark ? Colors.white38 : AppColors.textSecondary) 
                              : (isDark ? Colors.white : AppColors.textPrimary),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          unit,
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white54 : AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Icon(
                    Icons.chevron_right,
                    color: isOffline ? Colors.transparent : (isDark ? Colors.white38 : AppColors.textSecondary),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
