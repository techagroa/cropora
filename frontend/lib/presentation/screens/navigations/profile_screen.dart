import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/constant/app_colors.dart';
import '../../../core/constant/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/firebase_auth_error_message.dart';
import '../../../core/services/language_service.dart';
import '../../../core/utils/user_display_name.dart';
import '../../../widgets/bottom_navigation.dart';
import '../../../widgets/responsive_content.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const List<String> _roles = ['Buyer', 'Seller', 'Both'];
  String _selectedRole = 'Both';
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final role = doc.data()?['role'];
      if (mounted && role is String && _roles.contains(role)) {
        setState(() => _selectedRole = role);
      }
    } catch (error) {
      _showMessage('Could not load marketplace role: $error');
    }
  }

  Future<void> _saveUserRole(String role) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage('Sign in to save your marketplace role.');
      return;
    }

    final previousRole = _selectedRole;
    setState(() => _selectedRole = role);
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'role': role,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (error) {
      if (mounted) {
        setState(() => _selectedRole = previousRole);
        _showMessage('Could not save marketplace role: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: LanguageService.instance.currentLanguage,
      builder: (context, selectedLanguage, _) {
        final strings = AppStrings.of(selectedLanguage);

        return Scaffold(
          backgroundColor: const Color(0xFFF4F7F4),
          body: SafeArea(
            child: ResponsiveContent(
              maxWidth: 920,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.profileAndSettings,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildAccountCard(user),
                    const SizedBox(height: 14),

                    // Marketplace Role Card (Buyer / Seller / Both)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(
                                Icons.storefront_outlined,
                                color: AppColors.primaryAppColor,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Marketplace Role',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryTextColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              for (var i = 0; i < _roles.length; i++) ...[
                                if (i > 0) const SizedBox(width: 8),
                                Expanded(child: _buildRoleButton(_roles[i])),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Language Selector Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.language,
                                color: AppColors.primaryAppColor,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                strings.languageSectionTitle,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryTextColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildLanguageButton(
                                  AppLanguage.english,
                                  selectedLanguage,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildLanguageButton(
                                  AppLanguage.sinhala,
                                  selectedLanguage,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildLanguageButton(
                                  AppLanguage.tamil,
                                  selectedLanguage,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // List Settings Options Group Card
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          _buildSettingListTile(
                            icon: Icons.settings_outlined,
                            title: 'Settings',
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.settings,
                            ),
                          ),
                          const Divider(
                            height: 1,
                            indent: 16,
                            endIndent: 16,
                            color: Color(0xFFEEEEEE),
                          ),
                          _buildSettingListTile(
                            icon: Icons.notifications_none_outlined,
                            title: 'Notifications',
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.notifications,
                            ),
                          ),
                          const Divider(
                            height: 1,
                            indent: 16,
                            endIndent: 16,
                            color: Color(0xFFEEEEEE),
                          ),
                          _buildSettingListTile(
                            icon: Icons.assignment_outlined,
                            title: 'Farm Ledger',
                            onTap: () =>
                                Navigator.pushNamed(context, AppRoutes.ledger),
                          ),
                          const Divider(
                            height: 1,
                            indent: 16,
                            endIndent: 16,
                            color: Color(0xFFEEEEEE),
                          ),
                          _buildSettingListTile(
                            icon: Icons.info_outline,
                            title: 'About Cropora',
                            onTap: () => showAboutDialog(
                              context: context,
                              applicationName: 'Cropora',
                              applicationVersion: AppConstants.displayVersion,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Version Tag
                    const Center(
                      child: Text(
                        AppConstants.displayVersion,
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: const CustomBottomNavigationBar(currentIndex: 4),
        );
      },
    );
  }

  Widget _buildAccountCard(User? user) {
    final title = userDisplayName(
      isAuthenticated: user != null,
      displayName: user?.displayName,
      email: user?.email,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.primaryAppColor,
                child: Text(
                  String.fromCharCode(title.runes.first).toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user?.email ?? 'Browsing as guest · $_selectedRole',
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: user == null
                ? ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.login);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryAppColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Sign In / Create Account',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : OutlinedButton(
                    onPressed: _signOut,
                    child: const Text('Sign Out'),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut() async {
    try {
      await _authService.signOut();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
    } on FirebaseException catch (exception) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(FirebaseAuthErrorMessage.fromException(exception)),
          ),
        );
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildRoleButton(String role) {
    final isSelected = _selectedRole == role;
    return InkWell(
      onTap: () => _saveUserRole(role),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE8F5E9) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryAppColor
                : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          role,
          style: TextStyle(
            color: isSelected
                ? AppColors.primaryAppColor
                : AppColors.primaryTextColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageButton(
    AppLanguage language,
    AppLanguage selectedLanguage,
  ) {
    final isSelected = language == selectedLanguage;
    return InkWell(
      onTap: () {
        LanguageService.instance.setLanguage(language);
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE8F5E9) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryAppColor
                : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          language.nativeLabel,
          style: TextStyle(
            color: isSelected
                ? AppColors.primaryAppColor
                : AppColors.primaryTextColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildSettingListTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.primaryTextColor, size: 20),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.primaryTextColor,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }
}
