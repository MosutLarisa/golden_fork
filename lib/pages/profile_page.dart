// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart'; // PACHETUL NOU
import '../common/app_theme.dart';
import '../common/app_strings.dart';
import '../utils/favorite_service.dart';
import '../utils/theme_manager.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _favoritesCount = 0;
  bool _isDarkMode = themeManager.themeMode == ThemeMode.dark;

  File? _profileImage;

  @override
  void initState() {
    super.initState();
    _loadUserStats();
    _loadProfileImage(); // Încărcăm poza salvată la deschiderea paginii
  }

  // FUNCȚIE NOUĂ: Citește poza salvată din memoria telefonului
  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final imagePath = prefs.getString('profile_image_path');

    // Verificăm dacă există un drum salvat și dacă fișierul încă mai există fizic în telefon
    if (imagePath != null && File(imagePath).existsSync()) {
      if (mounted) {
        setState(() {
          _profileImage = File(imagePath);
        });
      }
    }
  }

  // FUNCȚIE ACTUALIZATĂ: Alege poza și o salvează permanent
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });

      // Salvăm adresa pozei în memoria permanentă a aplicației
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_path', pickedFile.path);
    }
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
    themeManager.toggleTheme(value);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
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
            _ProfileHeader(
              email: user?.email,
              profileImage: _profileImage,
              onImageTap: _pickImage,
            ),
            const SizedBox(height: 30),
            _StatsBoard(favoritesCount: _favoritesCount),
            const SizedBox(height: 35),
            _SettingsSection(
              isDarkMode: _isDarkMode,
              onDarkModeChanged: _toggleDarkMode,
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

// ============================================================================
// WIDGET-URILE EXTRASE ȘI MODERNIZATE
// ============================================================================

class _ProfileHeader extends StatelessWidget {
  final String? email;
  final File? profileImage;
  final VoidCallback onImageTap;

  const _ProfileHeader({
    required this.email,
    required this.profileImage,
    required this.onImageTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Avatarul cu funcție de schimbare a pozei
        GestureDetector(
          onTap: onImageTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.primary, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.2),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 55, // Puțin mai mare pentru a arăta mai bine
                  backgroundColor: Colors.grey.shade200,
                  // Dacă avem poză o afișăm, altfel punem iconița standard
                  backgroundImage: profileImage != null
                      ? FileImage(profileImage!)
                      : null,
                  child: profileImage == null
                      ? const Icon(Icons.person, size: 55, color: Colors.grey)
                      : null,
                ),
              ),
              // Butonul mic cu camera foto (arată că poate fi editat)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      width: 3,
                    ),
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Email-ul utilizatorului (fără insignă)
        Text(
          email ?? AppStrings.guestUser,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        const Text(
          "Membru Golden Fork",
          style: TextStyle(fontSize: 14, color: Colors.grey),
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
        color: Theme.of(context).cardColor,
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
  final ValueChanged<bool> onDarkModeChanged;

  const _SettingsSection({
    required this.isDarkMode,
    required this.onDarkModeChanged,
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
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
            ],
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

              // ADĂUGARE NOUĂ: Butoane utile pentru un profil complet
              ListTile(
                leading: const Icon(
                  Icons.help_outline_rounded,
                  color: AppTheme.primary,
                ),
                title: const Text(
                  "Ajutor și Suport",
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: Colors.grey,
                ),
                onTap: () {
                  // Aici poți adăuga un dialog sau o pagină viitoare
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "Secțiunea de suport va fi disponibilă curând.",
                      ),
                    ),
                  );
                },
              ),
              const Divider(height: 1, indent: 20, endIndent: 20),

              ListTile(
                leading: const Icon(
                  Icons.info_outline_rounded,
                  color: AppTheme.primary,
                ),
                title: const Text(
                  "Despre aplicație",
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: Colors.grey,
                ),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: "Golden Fork",
                    applicationVersion: "1.0.0",
                    applicationLegalese:
                        "© 2024 Golden Fork. Toate drepturile rezervate.",
                    applicationIcon: const Icon(
                      Icons.restaurant,
                      size: 40,
                      color: AppTheme.primary,
                    ),
                  );
                },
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
