import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F8FC),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Privacy Policy',
          style: TextStyle(
            color: AppColors.primaryBlue,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.primaryBlue, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryBlue.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSection(
                '1. Information We Collect',
                'We collect information to provide better services to all our users. This includes telemetry data from your IoT devices, such as pH levels, turbidity, TDS, and temperature.',
              ),
              const Divider(height: 40),
              _buildSection(
                '2. How We Use Information',
                'We use the information we collect to maintain, protect and improve our services, and to develop new ones. Your sensor data is used to provide real-time monitoring and AI analysis.',
              ),
              const Divider(height: 40),
              _buildSection(
                '3. Information Sharing',
                'We do not share personal information with companies, organizations and individuals outside of HydroSmart unless one of the following circumstances applies: with your consent or for legal reasons.',
              ),
              const Divider(height: 40),
              _buildSection(
                '4. Data Security',
                'We work hard to protect HydroSmart and our users from unauthorized access to or unauthorized alteration, disclosure or destruction of information we hold.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF1F2A35),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          content,
          style: const TextStyle(
            color: Color(0xFF5B6875),
            fontSize: 14,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}
