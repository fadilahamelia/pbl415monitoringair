import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../auth/data/services/auth_service.dart';

class AccountInfoScreen extends StatelessWidget {
  const AccountInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().getCurrentUser();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F8FC),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Account Information',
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileSection(user),
            const SizedBox(height: 32),
            _buildSectionTitle('PERSONAL DETAILS'),
            const SizedBox(height: 16),
            _buildInfoCard([
              _InfoItemData(
                label: 'Display Name',
                value: user?.displayName ?? 'Not set',
                icon: Icons.person_outline,
              ),
              _InfoItemData(
                label: 'Email Address',
                value: user?.email ?? 'Not set',
                icon: Icons.email_outlined,
              ),
              _InfoItemData(
                label: 'User ID',
                value: user?.id ?? 'Not set',
                icon: Icons.sd_card_outlined,
              ),
            ]),
            const SizedBox(height: 32),
            _buildSectionTitle('ACCOUNT SECURITY'),
            const SizedBox(height: 16),
            _buildInfoCard([
              _InfoItemData(
                label: 'Account Status',
                value: 'Verified',
                icon: Icons.verified_user_outlined,
                valueColor: AppColors.accentGreen,
              ),
              _InfoItemData(
                label: 'Provider',
                value: 'Google Account',
                icon: Icons.login_outlined,
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection(user) {
    return Center(
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipOval(
              child: user?.photoUrl != null
                  ? Image.network(
                      user!.photoUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.person, size: 50, color: AppColors.primaryBlue),
                    )
                  : const Icon(Icons.person, size: 50, color: AppColors.primaryBlue),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            user?.displayName ?? 'User',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF16212B),
            ),
          ),
          Text(
            user?.email ?? '',
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF5B6875),
            ),
          ),
        ],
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

  Widget _buildInfoCard(List<_InfoItemData> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F7FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(item.icon, color: AppColors.primaryBlue, size: 20),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            style: const TextStyle(
                              color: Color(0xFF8E99A5),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.value,
                            style: TextStyle(
                              color: item.valueColor ?? const Color(0xFF1F2A35),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (idx < items.length - 1)
                const Divider(height: 1, thickness: 1, color: Color(0xFFF5F9FD), indent: 70),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _InfoItemData {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;

  _InfoItemData({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
  });
}
