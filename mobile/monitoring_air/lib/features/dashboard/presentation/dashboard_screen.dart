import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/metric_card.dart';
import '../../../routes/app_routes.dart';
import '../data/models/dashboard_overview.dart';
import '../data/services/dashboard_api_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DashboardApiService _apiService = const DashboardApiService();
  late Future<DashboardOverview> _overviewFuture;
  String _selectedPeriod = '24h';

  @override
  void initState() {
    super.initState();
    _overviewFuture = _loadOverview();
  }

  Future<DashboardOverview> _loadOverview() {
    return _apiService.fetchDashboardOverview(_selectedPeriod);
  }

  void _setPeriod(String period) {
    setState(() {
      _selectedPeriod = period;
      _overviewFuture = _loadOverview();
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppStrings.appName,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
            Text(
              'Monitoring Kualitas Air Real-Time',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.accentGreen.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.accentGreen,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  AppStrings.live,
                  style: TextStyle(
                    color: AppColors.accentGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined,
                color: AppColors.white),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.navAlert);
            },
          ),
        ],
      ),
      body: FutureBuilder<DashboardOverview>(
        future: _overviewFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: isDark ? Colors.white : AppColors.primaryBlue),
            );
          }

          if (snapshot.hasError || snapshot.data == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.cloud_off_outlined,
                      size: 56,
                      color: isDark ? Colors.white54 : AppColors.textSecondary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Gagal memuat data dari backend',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error?.toString() ?? 'Data is null',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: isDark ? Colors.white38 : AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _overviewFuture = _loadOverview();
                        });
                      },
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final overview = snapshot.data!;
          final latest = overview.latest;
          final warning = latest.warning;
          final turbidity = latest.metrics['turbidity']!;
          final ph = latest.metrics['ph']!;
          final tds = latest.metrics['tds']!;
          final temperature = latest.metrics['temperature']!;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.warningOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.warningOrange.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.warningOrange,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              warning.title,
                              style: TextStyle(
                                color: isDark ? Colors.white : AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              warning.subtitle,
                              style: const TextStyle(
                                color: AppColors.warningOrange,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppStrings.currentCondition,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        latest.updatedLabel,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white54 : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  child: Text(
                    latest.currentCondition,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white70 : AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.3,
                    children: [
                      MetricCard(
                        title: AppStrings.turbidity,
                        value: turbidity.value.toStringAsFixed(1),
                        unit: turbidity.unit,
                        status: turbidity.status,
                        statusColor: _statusColor(turbidity.statusLevel),
                        icon: Icons.water_drop_outlined,
                        trend: turbidity.trend,
                        trendUp: turbidity.trendUp,
                      ),
                      MetricCard(
                        title: AppStrings.pH,
                        value: ph.value.toStringAsFixed(1),
                        unit: ph.unit,
                        status: ph.status,
                        statusColor: _statusColor(ph.statusLevel),
                        icon: Icons.science_outlined,
                        trend: ph.trend,
                        trendUp: ph.trendUp,
                      ),
                      MetricCard(
                        title: AppStrings.tds,
                        value: tds.value.toStringAsFixed(0),
                        unit: tds.unit,
                        status: tds.status,
                        statusColor: _statusColor(tds.statusLevel),
                        icon: Icons.opacity_outlined,
                        trend: tds.trend,
                        trendUp: tds.trendUp,
                      ),
                      MetricCard(
                        title: AppStrings.temperature,
                        value: temperature.value.toStringAsFixed(1),
                        unit: temperature.unit,
                        status: temperature.status,
                        statusColor: _statusColor(temperature.statusLevel),
                        icon: Icons.thermostat_outlined,
                        trend: temperature.trend,
                        trendUp: temperature.trendUp,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E1E) : AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppStrings.graphTitle,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.refresh, size: 20),
                            color: AppColors.primaryBlue,
                            onPressed: () {
                              setState(() {
                                _overviewFuture = _loadOverview();
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _buildPeriodButton('1h', isSelected: _selectedPeriod == '1h'),
                          _buildPeriodButton('6h', isSelected: _selectedPeriod == '6h'),
                          _buildPeriodButton('24h', isSelected: _selectedPeriod == '24h'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 150,
                        child: LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: false),
                            titlesData: const FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: overview.history
                                    .map((point) => FlSpot(point.x, point.y))
                                    .toList(),
                                isCurved: true,
                                color: AppColors.primaryBlue,
                                barWidth: 3,
                                isStrokeCapRound: true,
                                dotData: const FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: AppColors.primaryBlue.withOpacity(0.1),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding:  const EdgeInsets.symmetric(horizontal: 16),
                  child:  Text(
                    AppStrings.deviceStatus,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E1E) : AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildDeviceItem(overview.device, isDark),
                      Divider(height: 24, color: isDark ? Colors.white10 : null),
                      ...overview.device.sensors.expand((sensor) => [
                            _buildSensorItem(sensor.name, sensor.online, isDark),
                            const SizedBox(height: 12),
                          ]),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Color _statusColor(String statusLevel) {
    switch (statusLevel) {
      case 'warning':
        return AppColors.warningOrange;
      case 'danger':
        return AppColors.dangerRed;
      default:
        return AppColors.accentGreen;
    }
  }

  Widget _buildPeriodButton(String period, {bool isSelected = false}) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: ElevatedButton(
        onPressed: () {
          _setPeriod(period);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? AppColors.primaryBlue : AppColors.gray,
          foregroundColor:
              isSelected ? AppColors.white : AppColors.textSecondary,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
        ),
        child: Text(
          period,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildDeviceItem(DeviceStatus deviceStatus, bool isDark) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primaryBlue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.memory,
            color: AppColors.primaryBlue,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                deviceStatus.name,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                  fontSize: 14,
                ),
              ),
              Text(
                'IP ${deviceStatus.ip}',
                style: TextStyle(
                  color: isDark ? Colors.white54 : AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: (deviceStatus.online ? AppColors.accentGreen : AppColors.dangerRed).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: deviceStatus.online ? AppColors.accentGreen : AppColors.dangerRed,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                deviceStatus.online ? 'ONLINE' : 'OFFLINE',
                style: TextStyle(
                  color: deviceStatus.online ? AppColors.accentGreen : AppColors.dangerRed,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSensorItem(String sensorName, bool isOnline, bool isDark) {
    return Row(
      children: [
        Icon(
          Icons.wifi,
          color: isOnline ? AppColors.accentGreen : AppColors.dangerRed,
          size: 18,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            sensorName,
            style: TextStyle(
              color: isDark ? Colors.white : AppColors.textPrimary,
              fontSize: 14,
            ),
          ),
        ),
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: isOnline ? AppColors.accentGreen : AppColors.dangerRed,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}
