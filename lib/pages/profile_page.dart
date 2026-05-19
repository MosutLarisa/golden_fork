// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../common/app_theme.dart';
import '../common/app_strings.dart';
import '../utils/favorite_service.dart';
import '../utils/theme_manager.dart'; // Import obligatoriu
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _favoritesCount = 0;
  // Inițializăm starea switch-ului bazându-ne pe setarea actuală a managerului
  bool _isDarkMode = themeManager.themeMode == ThemeMode.dark;
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadUserStats();
  }

  Future<void> _loadUserStats() async {
    final favorites = await FavoriteService.getFavoriteIds();
    if (mounted) {
      setState(() {
        _favoritesCount = favorites.length;
      });
    }
  }

  void _toggleDarkMode(bool value) {
    setState(() {
      _isDarkMode = value;
    });
    // Această linie schimbă tema în toată aplicația
    themeManager.toggleTheme(value);
  }

  void _toggleNotifications(bool value) {
    setState(() => _notificationsEnabled = value);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      // scaffoldBackgroundColor se va schimba automat acum datorită temei
      appBar: AppBar(
        title: const Text(
          AppStrings.profileTitle,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Column(
          children: [
            _ProfileHeader(email: user?.email, favoritesCount: _favoritesCount),
            const SizedBox(height: 30),
            _StatsBoard(favoritesCount: _favoritesCount),
            const SizedBox(height: 35),
            _SettingsSection(
              isDarkMode: _isDarkMode,
              notificationsEnabled: _notificationsEnabled,
              onDarkModeChanged: _toggleDarkMode,
              onNotificationsChanged: _toggleNotifications,
            ),
            const SizedBox(height: 40),
            const _LogoutButton(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

// --- WIDGET-URILE EXTRASE (Rămân la fel ca în Tranșa anterioară, dar se vor adapta la temă) ---

class _ProfileHeader extends StatelessWidget {
  final String? email;
  final int favoritesCount;
  const _ProfileHeader({required this.email, required this.favoritesCount});

  @override
  Widget build(BuildContext context) {
    final bool isMasterchef = favoritesCount >= 5;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isMasterchef ? AppTheme.secondary : AppTheme.primary,
              width: 3,
            ),
          ),
          child: const CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, size: 50, color: Colors.grey),
          ),
        ),
        const SizedBox(height: 15),
        Text(
          email ?? AppStrings.guestUser,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
          decoration: BoxDecoration(
            color: isMasterchef
                ? AppTheme.secondary.withOpacity(0.15)
                : AppTheme.primary.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isMasterchef
                    ? Icons.workspace_premium_rounded
                    : Icons.star_border_rounded,
                color: isMasterchef ? AppTheme.secondary : AppTheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                isMasterchef ? AppStrings.badgeChef : AppStrings.badgeBeginner,
                style: TextStyle(
                  color: isMasterchef ? AppTheme.secondary : AppTheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatsBoard extends StatelessWidget {
  final int favoritesCount;
  const _StatsBoard({required this.favoritesCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: _StatCard(
            title: AppStrings.statsRecipesAdded,
            value: "0",
            icon: Icons.restaurant_menu_rounded,
            color: AppTheme.primary,
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: _StatCard(
            title: AppStrings.statsFavorites,
            value: favoritesCount.toString(),
            icon: Icons.favorite_rounded,
            color: Colors.redAccent,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor, // Se adaptează la temă
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: AppTheme.textLight),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final bool isDarkMode;
  final bool notificationsEnabled;
  final ValueChanged<bool> onDarkModeChanged;
  final ValueChanged<bool> onNotificationsChanged;

  const _SettingsSection({
    required this.isDarkMode,
    required this.notificationsEnabled,
    required this.onDarkModeChanged,
    required this.onNotificationsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          AppStrings.settingsTitle,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              _CustomSwitchTile(
                title: AppStrings.darkMode,
                icon: Icons.dark_mode_outlined,
                value: isDarkMode,
                onChanged: onDarkModeChanged,
              ),
              const Divider(height: 1, indent: 20, endIndent: 20),
              _CustomSwitchTile(
                title: AppStrings.notifications,
                icon: Icons.notifications_active_outlined,
                value: notificationsEnabled,
                onChanged: onNotificationsChanged,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CustomSwitchTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _CustomSwitchTile({
    required this.title,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      secondary: Icon(icon, color: AppTheme.primary),
      value: value,
      activeThumbColor: AppTheme.secondary,
      onChanged: onChanged,
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton();
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: OutlinedButton.icon(
        icon: const Icon(Icons.logout, color: Colors.redAccent),
        label: const Text(
          AppStrings.logoutButton,
          style: TextStyle(
            color: Colors.redAccent,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.redAccent, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        onPressed: () async {
          await FirebaseAuth.instance.signOut();
          if (context.mounted) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const LoginPage()),
              (r) => false,
            );
          }
        },
      ),
    );
  }
}
