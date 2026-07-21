import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/theme_manager.dart';
import '../../auth/data/services/auth_service.dart';
import '../../../routes/app_routes.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  final ThemeManager _themeManager = ThemeManager();

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFC23A3A),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await _authService.signOut();
      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leadingWidth: 15,
        leading: const Padding(
          padding: EdgeInsets.only(left: 20),
        ),
        title: Text(
          'Profile',
          style: TextStyle(
            color: isDark ? Colors.white : AppColors.primaryBlue,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.settings_outlined, color: isDark ? Colors.white : AppColors.primaryBlue),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileCard(isDark),
            const SizedBox(height: 28),
            _buildSectionTitle('ACCOUNT SETTINGS', isDark),
            const SizedBox(height: 14),
            _buildMenuCard([
              _MenuItemData(
                icon: Icons.person_outline,
                title: 'Account Information',
                onTap: () => Navigator.pushNamed(context, AppRoutes.accountInfo),
              ),
              _MenuItemData(
                icon: Icons.lock_outline,
                title: 'Change Password',
                onTap: () => Navigator.pushNamed(context, AppRoutes.changePassword),
              ),
              _MenuItemData(
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy Policy',
                onTap: () => Navigator.pushNamed(context, AppRoutes.privacyPolicy),
              ),
            ], isDark),
            const SizedBox(height: 24),
            _buildSectionTitle('APP SETTINGS', isDark),
            const SizedBox(height: 14),
            _buildMenuCard([
              _MenuItemData(
                icon: Icons.language,
                title: 'Language',
                trailing: _buildLanguageChip(),
                onTap: () {
                  // Show language selection dialog
                  showModalBottomSheet(
                    context: context,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    builder: (context) => _buildLanguageBottomSheet(),
                  );
                },
              ),
              _MenuItemData(
                icon: Icons.dark_mode_outlined,
                title: 'Dark Mode',
                trailing: Switch.adaptive(
                  value: _themeManager.isDarkMode,
                  activeColor: AppColors.primaryBlue,
                  onChanged: (value) {
                    _themeManager.toggleTheme(value);
                  },
                ),
                onTap: () {},
              ),
              _MenuItemData(
                icon: Icons.notifications_none,
                title: 'Notification Settings',
                onTap: () => Navigator.pushNamed(context, AppRoutes.notificationSettings),
              ),
            ], isDark),
            const SizedBox(height: 24),
            _buildSectionTitle('HARDWARE & SUPPORT', isDark),
            const SizedBox(height: 14),
            _buildMenuCard([
              _MenuItemData(
                icon: Icons.help_outline,
                title: 'Help Center',
                onTap: () => Navigator.pushNamed(context, AppRoutes.helpCenter),
              ),
              _MenuItemData(
                icon: Icons.info_outline,
                title: 'About HydroSmart',
                onTap: () => Navigator.pushNamed(context, AppRoutes.about),
              ),
            ], isDark),
            const SizedBox(height: 24),
            _buildLogoutButton(),
            const SizedBox(height: 18),
            Center(
              child: Text(
                'VERSION 2.4.0 (STABLE)',
                style: TextStyle(
                  color: isDark ? Colors.white38 : const Color(0xFFB9C4D1),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(bool isDark) {
    final currentUser = _authService.getCurrentUser();
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 30),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : AppColors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : AppColors.primaryBlue.withOpacity(0.10),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: isDark 
                      ? [const Color(0xFF2C2C2C), const Color(0xFF3D3D3D)]
                      : [const Color(0xFFE5F3FF), const Color(0xFFD7EAFE)],
                  ),
                  border: Border.all(color: isDark ? const Color(0xFF333333) : AppColors.white, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: isDark ? Colors.black45 : AppColors.primaryBlue.withOpacity(0.12),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: currentUser?.photoUrl != null
                      ? Image.network(
                          currentUser!.photoUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(Icons.person, size: 48, color: isDark ? Colors.white70 : AppColors.primaryBlue);
                          },
                        )
                      : Icon(Icons.person, size: 48, color: isDark ? Colors.white70 : AppColors.primaryBlue),
                ),
              ),
              Positioned(
                right: 2,
                bottom: 2,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryBlue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified,
                    color: AppColors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            currentUser?.displayName ?? 'User',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : const Color(0xFF16212B),
              height: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            currentUser?.email ?? 'email@example.com',
            style: TextStyle(
              fontSize: 15,
              color: isDark ? Colors.white70 : const Color(0xFF5B6875),
            ),
          ),
          const SizedBox(height: 22),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.accountInfo),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: AppColors.white,
              elevation: 6,
              shadowColor: AppColors.primaryBlue.withOpacity(0.35),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
            ),
            child: const Text(
              'Edit Profile',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Text(
        title,
        style: TextStyle(
          color: isDark ? Colors.white60 : const Color(0xFF5F6E7D),
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.3,
        ),
      ),
    );
  }

  Widget _buildMenuCard(List<_MenuItemData> items, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : AppColors.primaryBlue.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            _buildMenuTile(items[i], isDark),
            if (i != items.length - 1)
              Divider(
                height: 1,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: isDark ? const Color(0xFF333333) : const Color(0xFFF0F4F8),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildMenuTile(_MenuItemData item, bool isDark) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFEAF5FC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(item.icon, color: isDark ? Colors.white70 : AppColors.primaryBlue, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                item.title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white : const Color(0xFF1F2A35),
                ),
              ),
            ),
            if (item.trailing != null) ...[
              item.trailing!,
            ] else ...[
              Icon(
                Icons.chevron_right,
                color: isDark ? Colors.white38 : const Color(0xFF9AA8B5).withOpacity(0.9),
                size: 22,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFD8EBFF),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Text(
        'Indonesian',
        style: TextStyle(
          color: Color(0xFF2F628F),
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildLanguageBottomSheet() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Language',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 24),
          _buildLanguageOption('English', 'US', false),
          _buildLanguageOption('Indonesian', 'ID', true),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildLanguageOption(String label, String code, bool isSelected) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.primaryBlue) : null,
      onTap: () => Navigator.pop(context),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _handleLogout,
        icon: const Icon(Icons.logout, color: Color(0xFFC23A3A)),
        label: const Text(
          'Logout',
          style: TextStyle(
            color: Color(0xFFC23A3A),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFEBC7C7), width: 1.6),
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
    );
  }
}

class _MenuItemData {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback onTap;

  _MenuItemData({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailing,
  });
}
