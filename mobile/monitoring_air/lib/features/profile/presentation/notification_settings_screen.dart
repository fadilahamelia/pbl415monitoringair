import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _pushNotifications = true;
  bool _criticalAlerts = true;
  bool _sensorAnomalies = true;
  bool _weeklyReports = false;
  bool _systemUpdates = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F8FC),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Notification Settings',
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('GENERAL'),
            const SizedBox(height: 16),
            _buildSettingsCard([
              _buildSwitchTile(
                'Push Notifications',
                'Receive alerts on your device',
                _pushNotifications,
                (v) => setState(() => _pushNotifications = v),
              ),
            ]),
            const SizedBox(height: 32),
            _buildSectionTitle('SENSOR ALERTS'),
            const SizedBox(height: 16),
            _buildSettingsCard([
              _buildSwitchTile(
                'Critical Alerts',
                'Alerts for dangerous water levels',
                _criticalAlerts,
                (v) => setState(() => _criticalAlerts = v),
              ),
              _buildSwitchTile(
                'Sensor Anomalies',
                'AI detected unusual patterns',
                _sensorAnomalies,
                (v) => setState(() => _sensorAnomalies = v),
              ),
            ]),
            const SizedBox(height: 32),
            _buildSectionTitle('REPORTS & UPDATES'),
            const SizedBox(height: 16),
            _buildSettingsCard([
              _buildSwitchTile(
                'Weekly Reports',
                'Summary of water quality',
                _weeklyReports,
                (v) => setState(() => _weeklyReports = v),
              ),
              _buildSwitchTile(
                'System Updates',
                'New features and maintenance',
                _systemUpdates,
                (v) => setState(() => _systemUpdates = v),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF5F6E7D),
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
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
        children: children.asMap().entries.map((entry) {
          final idx = entry.key;
          final child = entry.value;
          return Column(
            children: [
              child,
              if (idx < children.length - 1)
                const Divider(height: 1, thickness: 1, color: Color(0xFFF5F9FD), indent: 20, endIndent: 20),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2A35),
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF8E99A5),
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primaryBlue,
          ),
        ],
      ),
    );
  }
}
