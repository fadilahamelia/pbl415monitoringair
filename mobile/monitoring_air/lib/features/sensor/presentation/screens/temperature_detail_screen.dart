import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../dashboard/data/models/dashboard_overview.dart';
import '../../../dashboard/data/services/dashboard_api_service.dart';

class TemperatureDetailScreen extends StatefulWidget {
  const TemperatureDetailScreen({super.key});

  @override
  State<TemperatureDetailScreen> createState() => _TemperatureDetailScreenState();
}

class _TemperatureDetailScreenState extends State<TemperatureDetailScreen> {
  final DashboardApiService _apiService = const DashboardApiService();
  Timer? _timer;
  DashboardOverview? _overview;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _fetchData());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchData() async {
    try {
      final overview = await _apiService.fetchDashboardOverview('24h');
      if (mounted) {
        setState(() {
          _overview = overview;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final metric = _overview?.latest.metrics['temperature'];
    final bool isOnline = _overview?.device.online ?? false;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF44336),
        elevation: 0,
        title: const Text('Temperature Details', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _fetchData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildMainCard(metric, isOnline, isDark),
                  const SizedBox(height: 16),
                  _buildInfoGrid(metric, isDark),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildMainCard(MetricSnapshot? metric, bool isOnline, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.thermostat, color: _getStatusColor(metric?.statusLevel), size: 32),
              const SizedBox(width: 8),
              Text(
                metric?.value.toStringAsFixed(1) ?? '--',
                style: TextStyle(fontSize: 80, fontWeight: FontWeight.w900, color: isDark ? Colors.white : AppColors.textPrimary),
              ),
              Text('°C', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: isDark ? Colors.white54 : AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _getStatusColor(metric?.statusLevel).withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              metric?.status.toUpperCase() ?? 'UNKNOWN',
              style: TextStyle(color: _getStatusColor(metric?.statusLevel), fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoGrid(MetricSnapshot? metric, bool isDark) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _InfoCard(label: 'TREN', value: metric?.trend ?? '--', isDark: isDark),
        _InfoCard(label: 'ALAT', value: _overview?.device.online ?? false ? 'ONLINE' : 'OFFLINE', isDark: isDark),
        _InfoCard(label: 'NORMAL', value: '24-30 °C', isDark: isDark),
        _InfoCard(label: 'UPDATE', value: _overview?.latest.updatedLabel ?? '--', isDark: isDark),
      ],
    );
  }

  Color _getStatusColor(String? level) {
    switch (level) {
      case 'good': return AppColors.accentGreen;
      case 'warning': return AppColors.warningOrange;
      case 'danger': return AppColors.dangerRed;
      default: return AppColors.textSecondary;
    }
  }
}

class _InfoCard extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;
  const _InfoCard({required this.label, required this.value, required this.isDark});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: isDark ? const Color(0xFF1E1E1E) : Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.textPrimary)),
        ],
      ),
    );
  }
}
