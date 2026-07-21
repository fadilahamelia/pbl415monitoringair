import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F8FC),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'About HydroSmart',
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
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Column(
            children: [
              Container(
                width: 120,
                height: 120,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryBlue.withOpacity(0.1),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: const Icon(Icons.water_drop, size: 60, color: AppColors.primaryBlue),
              ),
              const SizedBox(height: 32),
              const Text(
                'HydroSmart IoT',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF16212B),
                ),
              ),
              const Text(
                'Version 2.4.0 (Stable)',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF5B6875),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 48),
              const Text(
                'HydroSmart is an intelligent water monitoring solution that combines IoT sensors with AI analysis to provide real-time insights into water quality. Our mission is to make water monitoring accessible and actionable for everyone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.8,
                  color: Color(0xFF5B6875),
                ),
              ),
              const SizedBox(height: 48),
              _buildInfoRow('Developed by', 'PBL TRPL415'),
              const Divider(height: 32),
              _buildInfoRow('Release Date', 'May 2030'),
              const Divider(height: 32),
              _buildInfoRow('License', 'Commercial License'),
              const SizedBox(height: 48),
              const Text(
                '© 2030 HydroSmart IoT. All rights reserved.',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFFB9C4D1),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF8E99A5),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2A35),
          ),
        ),
      ],
    );
  }
}
