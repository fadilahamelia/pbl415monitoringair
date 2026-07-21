import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../dashboard/data/models/dashboard_overview.dart';
import '../../../dashboard/data/services/dashboard_api_service.dart';

class TDSDetailScreen extends StatefulWidget {
  const TDSDetailScreen({super.key});

  @override
  State<TDSDetailScreen> createState() => _TDSDetailScreenState();
}

class _TDSDetailScreenState extends State<TDSDetailScreen> {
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
    final metric = _overview?.latest.metrics['tds'];
    final bool isOnline = _overview?.device.online ?? false;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : AppColors.primaryBlue,
        elevation: 0,
        title: const Text('TDS Sensor Details', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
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
                  _buildStatsRow(metric, isDark),
                  const SizedBox(height: 16),
                  _buildThresholdInfo(isDark),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildMainCard(MetricSnapshot? metric, bool isOnline, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('TOTAL DISSOLVED SOLIDS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1.2)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (isOnline ? AppColors.accentGreen : AppColors.dangerRed).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(isOnline ? 'LIVE' : 'OFFLINE', style: TextStyle(color: isOnline ? AppColors.accentGreen : AppColors.dangerRed, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            metric?.value.toStringAsFixed(0) ?? '--',
            style: TextStyle(fontSize: 72, fontWeight: FontWeight.w900, color: isDark ? Colors.white : AppColors.primaryBlue),
          ),
          const Text('ppm', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getStatusColor(metric?.statusLevel).withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline, color: _getStatusColor(metric?.statusLevel), size: 20),
                const SizedBox(width: 12),
                Text(
                  'Status Air: ${metric?.status ?? "Unknown"}',
                  style: TextStyle(fontWeight: FontWeight.bold, color: _getStatusColor(metric?.statusLevel)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(MetricSnapshot? metric, bool isDark) {
    return Row(
      children: [
        Expanded(child: _StatBox(label: 'TREN', value: metric?.trend ?? '--', isDark: isDark)),
        const SizedBox(width: 12),
        Expanded(child: _StatBox(label: 'LEVEL', value: metric?.statusLevel.toUpperCase() ?? '--', isDark: isDark)),
      ],
    );
  }

  Widget _buildThresholdInfo(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        children: [
          _ThresholdLine(label: 'Baik (Aman Diminum)', value: '< 300 ppm', color: AppColors.accentGreen),
          SizedBox(height: 12),
          _ThresholdLine(label: 'Sedang', value: '300 - 350 ppm', color: AppColors.warningOrange),
          SizedBox(height: 12),
          _ThresholdLine(label: 'Tinggi (Bahaya)', value: '> 350 ppm', color: AppColors.dangerRed),
        ],
      ),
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

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;
  const _StatBox({required this.label, required this.value, required this.isDark});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: isDark ? const Color(0xFF1E1E1E) : Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.textPrimary)),
        ],
      ),
    );
  }
}

class _ThresholdLine extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _ThresholdLine({required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
