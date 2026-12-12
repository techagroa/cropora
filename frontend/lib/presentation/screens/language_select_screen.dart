import 'package:flutter/material.dart';

import '../../core/constant/app_colors.dart';
import '../../core/constant/app_images.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/language_service.dart';
import '../../widgets/responsive_content.dart';

class LanguageSelectScreen extends StatelessWidget {
  const LanguageSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final heroHeight = (screenHeight * 0.34).clamp(240.0, 360.0).toDouble();

    return ValueListenableBuilder<AppLanguage>(
      valueListenable: LanguageService.instance.currentLanguage,
      builder: (context, selectedLanguage, _) {
        final strings = AppStrings.of(selectedLanguage);
        final isDesktop = MediaQuery.sizeOf(context).width >= 800;

        return Scaffold(
          backgroundColor: Colors.white,
          body: isDesktop
              ? SafeArea(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          AppImages.farmerField,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const Positioned.fill(
                        child: ColoredBox(color: Color(0x52000000)),
                      ),
                      Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: ResponsiveContent(
                            maxWidth: 560,
                            child: Material(
                              color: Colors.white,
                              elevation: 16,
                              borderRadius: BorderRadius.circular(20),
                              clipBehavior: Clip.antiAlias,
                              child: Padding(
                                padding: const EdgeInsets.all(32),
                                child: _buildWelcomeContent(
                                  context: context,
                                  strings: strings,
                                  selectedLanguage: selectedLanguage,
                                  showBrand: true,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : SafeArea(
                  child: ResponsiveContent(
                    maxWidth: 1100,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: heroHeight,
                            width: double.infinity,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Image.asset(
                                    AppImages.farmerField,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.topCenter,
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 12),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(24),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.08,
                                            ),
                                            blurRadius: 10,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(4),
                                            decoration: const BoxDecoration(
                                              color: AppColors.primaryAppColor,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.eco,
                                              color: Colors.white,
                                              size: 14,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              strings.appTitle,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color:
                                                    AppColors.primaryTextColor,
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: ResponsiveContent(
                              maxWidth: 600,
                              child: _buildWelcomeContent(
                                context: context,
                                strings: strings,
                                selectedLanguage: selectedLanguage,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _buildWelcomeContent({
    required BuildContext context,
    required AppStrings strings,
    required AppLanguage selectedLanguage,
    bool showBrand = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showBrand) ...[
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(
                  color: AppColors.primaryAppColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.eco, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                strings.appTitle,
                style: const TextStyle(
                  color: AppColors.primaryTextColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
        Text(
          strings.heroHeadline,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryTextColor,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          strings.heroSubtitle,
          style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.4),
        ),
        const SizedBox(height: 24),
        Text(
          strings.selectLanguageLabel,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 12),
        _buildLanguageCard(
          language: AppLanguage.english,
          selectedLanguage: selectedLanguage,
          primaryLabel: 'English',
          secondaryLabel: '',
        ),
        const SizedBox(height: 10),
        _buildLanguageCard(
          language: AppLanguage.sinhala,
          selectedLanguage: selectedLanguage,
          primaryLabel: 'සිංහල',
          secondaryLabel: 'Sinhala',
        ),
        const SizedBox(height: 10),
        _buildLanguageCard(
          language: AppLanguage.tamil,
          selectedLanguage: selectedLanguage,
          primaryLabel: 'தமிழ்',
          secondaryLabel: 'Tamil',
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.login);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryAppColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              strings.continueButton,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton(
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.home, arguments: true);
            },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFE0E0E0), width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              strings.continueAsGuestButton,
              style: const TextStyle(
                color: AppColors.primaryTextColor,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildLanguageCard({
    required AppLanguage language,
    required AppLanguage selectedLanguage,
    required String primaryLabel,
    required String secondaryLabel,
  }) {
    final bool isSelected = language == selectedLanguage;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 240;
        return InkWell(
          onTap: () => LanguageService.instance.setLanguage(language),
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            height: 52,
            padding: EdgeInsets.symmetric(horizontal: isCompact ? 8 : 16),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFE8F5E9) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? AppColors.primaryAppColor
                    : const Color(0xFFE0E0E0),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: primaryLabel,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w600,
                            color: AppColors.primaryTextColor,
                          ),
                        ),
                        if (secondaryLabel.isNotEmpty)
                          TextSpan(
                            text: '  $secondaryLabel',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: isCompact ? 6 : 8),
                if (isSelected)
                  Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryAppColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 14,
                    ),
                  )
                else
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.grey.shade400,
                        width: 1.5,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
