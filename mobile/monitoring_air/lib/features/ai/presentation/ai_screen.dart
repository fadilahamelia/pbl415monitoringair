import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/constants/app_colors.dart';
import '../../../features/dashboard/data/services/dashboard_api_service.dart';
import '../../../core/services/ai_service.dart';
import 'ai_report_detail_screen.dart';

class AIScreen extends StatefulWidget {
  const AIScreen({super.key});

  @override
  State<AIScreen> createState() => _AIScreenState();
}

class _AIScreenState extends State<AIScreen> {
  double probability = 0;
  bool recommend = false;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadPrediction();
  }

  Future<void> loadPrediction() async {
    try {
      // Ambil data sensor terbaru dari DashboardApiService.
      final latest = await DashboardApiService().fetchDashboardOverview("day");

      // Kirim data sensor ke backend AI lewat AIService.
      final result = await AIService().predict(
        turbidity: latest.latestTurbidity,
        ph: latest.latestPh,
        tds: latest.latestTds,
        temperature: latest.latestTemperature,
      );

      setState(() {
        probability = result.probability;
        recommend = result.recommend;
        loading = false;
      });
    } catch (e) {
      // Jika request gagal, hentikan loading agar UI tidak stuck
      // dan biarkan probability/recommend di nilai default.
      setState(() {
        loading = false;
      });
      debugPrint("Gagal memuat prediksi AI: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : AppColors.primaryBlue,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AI Analysis',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
            Text(
              'INTELLIGENT PREDICTIVE MONITORING',
              style: TextStyle(
                fontSize: 10,
                color: AppColors.white.withOpacity(0.8),
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildModelStatusHeader(isDark),
            _buildSummaryCard(),
            _buildPredictionChart(isDark),
            _buildAnomalyWarnings(isDark),
            _buildRecommendationsSection(isDark),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildModelStatusHeader(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: AppColors.primaryBlue.withOpacity(0.05),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: AppColors.primaryBlue, size: 16),
          const SizedBox(width: 8),
          Text(
            'MODEL STATUS:',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.warningOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.warningOrange.withOpacity(0.3)),
            ),
            child: const Text(
              'MODEL READY',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.warningOrange),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryBlue,
            AppColors.primaryBlue.withOpacity(0.85),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "AI Water Quality Analysis",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            "Probability : ${(probability * 100).toStringAsFixed(1)}%",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            recommend
                ? "AI mendeteksi kemungkinan kualitas air memerlukan perhatian."
                : "AI menilai kualitas air masih berada pada kondisi normal.",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionChart(bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white10 : const Color(0xFFF0F4F8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Riwayat Sensor',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 3),
                      FlSpot(1, 3.5),
                      FlSpot(2, 3.2),
                      FlSpot(3, 4.5),
                      FlSpot(4, 5.2),
                      FlSpot(5, 4.8),
                    ],
                    isCurved: true,
                    color: AppColors.primaryBlue,
                    barWidth: 4,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primaryBlue.withOpacity(0.1),
                    ),
                  ),
                  LineChartBarData(
                    spots: const [
                      FlSpot(5, 4.8),
                      FlSpot(6, 4.5),
                      FlSpot(7, 4.0),
                      FlSpot(8, 3.8),
                      FlSpot(9, 3.5),
                      FlSpot(10, 3.2),
                    ],
                    isCurved: true,
                    color: AppColors.primaryBlue.withOpacity(0.3),
                    barWidth: 3,
                    dashArray: const [5, 5],
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildChartLegend(AppColors.primaryBlue, 'Actual', isDark),
              const SizedBox(width: 16),
              _buildChartLegend(AppColors.primaryBlue.withOpacity(0.4), 'Sensor Reading', isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartLegend(Color color, String label, bool isDark) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 4,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isDark ? Colors.white54 : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildAnomalyWarnings(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "AI Detection Result",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 15),
          _buildWarningItem(
            recommend ? "Water Quality Alert" : "Water Quality Normal",
            recommend
                ? "Model Random Forest mendeteksi kemungkinan kualitas air kurang baik."
                : "Tidak ditemukan indikasi kualitas air bermasalah.",
            recommend ? AppColors.dangerRed : AppColors.accentGreen,
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildWarningItem(String title, String desc, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color)),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white60 : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationsSection(bool isDark) {
    final recommendations = recommend
        ? [
            "Periksa filter air.",
            "Bersihkan sensor TDS.",
            "Kalibrasi ulang sensor pH.",
            "Lakukan pengambilan sampel ulang.",
          ]
        : [
            "Kualitas air dalam kondisi normal.",
            "Lanjutkan monitoring secara berkala.",
            "Tidak diperlukan tindakan khusus.",
          ];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recomendations',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...recommendations.asMap().entries.map(
                (e) => _buildRecItem(
                  "${e.key + 1}",
                  e.value,
                  isDark,
                ),
              ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () async {
                final latest = await DashboardApiService().fetchDashboardOverview("day");

                if (!mounted) return;

                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AIReportDetailScreen(
                      probability: probability,
                      recommend: recommend,
                      latest: latest.latest,
                    ),
                  ),
                );
              },
              style: TextButton.styleFrom(
                backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                'Lihat Laporan Detail',
                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecItem(String number, String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(color: AppColors.primaryBlue, shape: BoxShape.circle),
            child: Text(number, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white70 : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}