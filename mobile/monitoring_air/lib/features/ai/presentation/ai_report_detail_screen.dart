import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../features/dashboard/data/models/dashboard_overview.dart';

class AIReportDetailScreen extends StatelessWidget {
  final double probability;
  final bool recommend;
  final DashboardLatest latest;

  const AIReportDetailScreen({
    super.key,
    required this.probability,
    required this.recommend,
    required this.latest,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final riskColor = recommend ? AppColors.dangerRed : AppColors.accentGreen;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : AppColors.primaryBlue,
        elevation: 0,
        title: const Text(
          'AI Report Detail',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'AI Water Quality Analysis',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.primaryBlue.withOpacity(0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: riskColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: riskColor.withOpacity(0.25)),
                          ),
                          child: Icon(
                            recommend ? Icons.warning_amber_rounded : Icons.check_circle,
                            color: riskColor,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                recommend
                                    ? 'Kualitas air perlu perhatian'
                                    : 'Kualitas air dalam kondisi normal',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Probability: ${(probability * 100).toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: riskColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      recommend
                          ? 'Model mendeteksi indikasi potensi masalah berdasarkan pola sensor.'
                          : 'Model tidak menemukan indikasi masalah berdasarkan pola sensor.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: isDark ? Colors.white60 : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildSectionTitle(
                isDark,
                'Input Sensor',
                subtitle: 'Nilai yang digunakan untuk inferensi AI',
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildMetricGrid(
                isDark,
                items: [
                  _MetricItem(label: 'Turbidity', value: latest.metrics['turbidity']?.value ?? 0.0, unit: latest.metrics['turbidity']?.unit ?? 'NTU'),
                  _MetricItem(label: 'pH', value: latest.metrics['ph']?.value ?? 0.0, unit: latest.metrics['ph']?.unit ?? ''),
                  _MetricItem(label: 'TDS', value: latest.metrics['tds']?.value ?? 0.0, unit: latest.metrics['tds']?.unit ?? 'ppm'),
                  _MetricItem(label: 'Temperature', value: latest.metrics['temperature']?.value ?? 0.0, unit: latest.metrics['temperature']?.unit ?? '°C'),
                ],
              ),
            ),

            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildSectionTitle(
                isDark,
                'Rekomendasi',
                subtitle: 'Tindakan yang disarankan berdasarkan output model',
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildRecommendations(isDark),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(bool isDark, String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white60 : AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMetricGrid(bool isDark, {required List<_MetricItem> items}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Colors.white10 : const Color(0xFFF0F4F8),
        ),
      ),
      child: GridView.builder(
        itemCount: items.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.15,
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          return _MetricCard(
            isDark: isDark,
            label: item.label,
            value: item.value,
            unit: item.unit,
          );
        },
      ),
    );
  }

  Widget _buildRecommendations(bool isDark) {
    final recommendations = recommend
        ? [
            'Periksa filter air.',
            'Bersihkan sensor TDS.',
            'Kalibrasi ulang sensor pH.',
            'Lakukan pengambilan sampel ulang.',
          ]
        : [
            'Kualitas air dalam kondisi normal.',
            'Lanjutkan monitoring secara berkala.',
            'Tidak diperlukan tindakan khusus.',
          ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Colors.white10 : const Color(0xFFF0F4F8),
        ),
      ),
      child: Column(
        children: recommendations
            .asMap()
            .entries
            .map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${e.key + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        e.value,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: isDark ? Colors.white70 : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final bool isDark;
  final String label;
  final double value;
  final String unit;

  const _MetricCard({
    required this.isDark,
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final valueStr = unit.isNotEmpty
        ? value.toStringAsFixed(2)
        : value.toStringAsFixed(2);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141414) : AppColors.lightBlue,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Colors.white10 : const Color(0xFFE0F0FA),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$valueStr ${unit.isNotEmpty ? unit : ''}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricItem {
  final String label;
  final double value;
  final String unit;

  const _MetricItem({
    required this.label,
    required this.value,
    required this.unit,
  });
}

