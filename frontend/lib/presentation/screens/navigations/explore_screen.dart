import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/constant/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../widgets/bottom_navigation.dart';
import '../../../widgets/responsive_content.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 900,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Title
                const Text(
                  'Explore',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryTextColor,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'All services for Sri Lankan farmers',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 20),

                _buildSectionTitle('Plant Health'),
                const SizedBox(height: 10),
                _buildExploreCard(
                  icon: Icons.eco_outlined,
                  iconColor: AppColors.primaryAppColor,
                  iconBgColor: const Color(0xFFE8F5E9),
                  title: 'Plant Disease Checker',
                  subtitle: 'Identify possible diseases from a leaf photo',
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.plantDisease),
                ),
                const SizedBox(height: 20),

                // Knowledge & Advisory Section
                _buildSectionTitle('Knowledge & Advisory'),
                const SizedBox(height: 10),
                _buildExploreCard(
                  icon: Icons.menu_book_outlined,
                  iconColor: const Color(0xFF7B1FA2),
                  iconBgColor: const Color(0xFFF3E5F5),
                  title: 'Knowledge Hub',
                  subtitle: 'Articles and guides for farmers',
                ),
                const SizedBox(height: 10),
                _buildExploreCard(
                  icon: Icons.cloud_outlined,
                  iconColor: const Color(0xFF1976D2),
                  iconBgColor: const Color(0xFFE3F2FD),
                  title: 'Weather & Advisory',
                  subtitle: 'Current weather and seasonal tips',
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.home,
                    arguments: FirebaseAuth.instance.currentUser == null,
                  ),
                ),
                const SizedBox(height: 20),

                // Government & Finance Section
                _buildSectionTitle('Government & Finance'),
                const SizedBox(height: 10),
                _buildExploreCard(
                  icon: Icons.assignment_outlined,
                  iconColor: const Color(0xFF2E7D32),
                  iconBgColor: const Color(0xFFE8F5E9),
                  title: 'Government Schemes',
                  subtitle: 'Subsidies and support programs',
                ),
                const SizedBox(height: 10),
                _buildExploreCard(
                  icon: Icons.trending_up,
                  iconColor: const Color(0xFF1976D2),
                  iconBgColor: const Color(0xFFE3F2FD),
                  title: 'Loans',
                  subtitle: 'Agricultural loan information',
                ),
                const SizedBox(height: 10),
                _buildExploreCard(
                  icon: Icons.security_outlined,
                  iconColor: const Color(0xFFE65100),
                  iconBgColor: const Color(0xFFFBE9E7),
                  title: 'Insurance',
                  subtitle: 'Crop insurance programs',
                ),
                const SizedBox(height: 20),

                // Services Section
                _buildSectionTitle('Services'),
                const SizedBox(height: 10),
                _buildExploreCard(
                  icon: Icons.agriculture_outlined,
                  iconColor: const Color(0xFF5D4037),
                  iconBgColor: const Color(0xFFEFEBE9),
                  title: 'Equipment',
                  subtitle: 'Tractors, pumps and tools',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.market),
                ),
                const SizedBox(height: 10),
                _buildExploreCard(
                  icon: Icons.error_outline,
                  iconColor: const Color(0xFFC62828),
                  iconBgColor: const Color(0xFFFFEBEE),
                  title: 'Report an Issue',
                  subtitle: 'Submit agricultural complaints',
                ),
                const SizedBox(height: 10),
                _buildExploreCard(
                  icon: Icons.people_outlined,
                  iconColor: const Color(0xFF2E7D32),
                  iconBgColor: const Color(0xFFE8F5E9),
                  title: 'Community',
                  subtitle: 'Discuss with fellow farmers',
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.community),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(currentIndex: 1),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: AppColors.primaryTextColor,
      ),
    );
  }

  Widget _buildExploreCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconBgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryTextColor,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        trailing: onTap == null
            ? const Text(
                'Soon',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              )
            : const Icon(Icons.chevron_right, color: Colors.grey),
      ),
    );
  }
}
