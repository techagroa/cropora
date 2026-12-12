import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/constant/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/ledger_service.dart';
import '../../../core/services/weather_service.dart';
import '../../../core/utils/currency_format.dart';
import '../../../core/utils/user_display_name.dart';
import '../../../widgets/bottom_navigation.dart';
import '../../../widgets/responsive_content.dart';
import '../../../widgets/weather_backdrop.dart';
import '../language_select_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.isGuest = false});

  final bool isGuest;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();
  final LedgerService _ledgerService = LedgerService();
  LiveWeatherData? _weather;
  String? _weatherError;
  bool _isLoadingWeather = true;
  LedgerSummary _ledgerSummary = LedgerSummary.empty;
  int _ledgerEntryCount = 0;
  String? _ledgerLoadError;
  String? _marketplaceSyncError;
  bool _isLoadingLedger = true;

  @override
  void initState() {
    super.initState();
    _loadWeather();
    _loadLedgerSummary();
  }

  @override
  void dispose() {
    _weatherService.dispose();
    super.dispose();
  }

  Future<void> _loadWeather() async {
    setState(() {
      _isLoadingWeather = true;
      _weatherError = null;
    });
    try {
      final live = await _weatherService.fetchCurrentWeather();
      if (mounted) {
        setState(() {
          _weather = live;
          _weatherError = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _weatherError = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingWeather = false);
      }
    }
  }

  Future<void> _loadLedgerSummary() async {
    if (mounted) setState(() => _isLoadingLedger = true);
    Object? syncError;
    try {
      await _ledgerService.syncMarketplaceEntries();
    } catch (error) {
      syncError = error;
    }

    try {
      final entries = await _ledgerService.getEntries();
      if (mounted) {
        setState(() {
          _ledgerSummary = _ledgerService.computeSummary(entries);
          _ledgerEntryCount = entries.length;
          _ledgerLoadError = null;
          _marketplaceSyncError = syncError?.toString();
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _ledgerLoadError = error.toString();
          _marketplaceSyncError = syncError?.toString();
        });
      }
    } finally {
      if (mounted) setState(() => _isLoadingLedger = false);
    }
  }

  Future<void> _refreshDashboard() async {
    await Future.wait([_loadWeather(), _loadLedgerSummary()]);
  }

  String _ledgerAmount(double amount) {
    if (_isLoadingLedger) return '...';
    if (_ledgerLoadError != null) return 'Unavailable';
    return formatLkr(amount);
  }

  String get _ledgerSubtitle {
    if (_isLoadingLedger) return 'Loading your ledger...';
    if (_ledgerLoadError != null) return 'Ledger data is unavailable';
    if (_ledgerEntryCount == 0) return 'No entries recorded yet';
    return 'Across $_ledgerEntryCount recorded entries';
  }

  void _onQuickActionTap(String label) {
    switch (label) {
      case 'Farm Ledger':
        Navigator.pushNamed(context, AppRoutes.ledger);
      case 'Weather':
        _loadWeather();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Refreshing live weather...')),
          );
      case 'Knowledge':
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Agricultural Knowledge Hub is coming soon.'),
            ),
          );
      case 'Marketplace':
        Navigator.pushNamed(context, AppRoutes.market);
    }
  }

  IconData _weatherIconForType(WeatherBackdropType type) {
    switch (type) {
      case WeatherBackdropType.clearDay:
        return Icons.wb_sunny_outlined;
      case WeatherBackdropType.partlyCloudy:
      case WeatherBackdropType.cloudy:
        return Icons.cloud_outlined;
      case WeatherBackdropType.rainy:
        return Icons.grain;
      case WeatherBackdropType.stormy:
        return Icons.thunderstorm_outlined;
      case WeatherBackdropType.night:
        return Icons.nights_stay_outlined;
    }
  }

  String get _headerLocationText {
    final w = _weather;
    if (w == null) {
      return _isLoadingWeather
          ? 'Detecting location...'
          : 'Location unavailable';
    }
    if (w.regionLabel.isEmpty) return w.locationLabel;
    return '${w.locationLabel}, ${w.regionLabel}';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null && !widget.isGuest) {
      return const LanguageSelectScreen();
    }

    final name = user == null
        ? 'Guest'
        : userDisplayName(
            isAuthenticated: true,
            displayName: user.displayName,
            email: user.email,
          );
    final greeting = greetingForHour(DateTime.now().hour);
    final avatarLetter = String.fromCharCode(name.runes.first).toUpperCase();

    final weather = _weather;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 1120,
          child: RefreshIndicator(
            onRefresh: _refreshDashboard,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    '$greeting, $name',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryTextColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Text(
                                  '👋',
                                  style: TextStyle(fontSize: 18),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 14,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 2),
                                Flexible(
                                  child: Text(
                                    _headerLocationText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              AppRoutes.notifications,
                            ),
                            icon: const Icon(
                              Icons.notifications_none_outlined,
                              size: 26,
                            ),
                          ),
                          CircleAvatar(
                            backgroundColor: AppColors.primaryAppColor,
                            radius: 18,
                            child: Text(
                              avatarLetter,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Realtime Weather Card Banner
                  WeatherBackdrop(
                    type:
                        weather?.backdropType ??
                        WeatherBackdropType.partlyCloudy,
                    child: weather != null
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      weather.locationLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      '${weather.temperatureC.round()}°',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 40,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '${weather.conditionText} · Feels like ${weather.feelsLikeC.round()}°',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Icon(
                                    _weatherIconForType(weather.backdropType),
                                    color: Colors.white,
                                    size: 44,
                                  ),
                                  const SizedBox(height: 12),
                                  OutlinedButton(
                                    onPressed: _isLoadingWeather
                                        ? null
                                        : _loadWeather,
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                        color: Colors.white70,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 4,
                                      ),
                                    ),
                                    child: Text(
                                      _isLoadingWeather
                                          ? 'Updating...'
                                          : 'Refresh',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _isLoadingWeather
                                          ? 'Fetching live weather...'
                                          : 'Live weather unavailable',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _isLoadingWeather
                                          ? 'Checking GPS location & forecast'
                                          : (_weatherError ??
                                                'Enable location & network to view weather'),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              _isLoadingWeather
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    )
                                  : OutlinedButton(
                                      onPressed: _loadWeather,
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(
                                          color: Colors.white70,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                      ),
                                      child: const Text(
                                        'Retry',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 20),

                  // Quick Actions
                  const Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildQuickActionItem(
                          icon: Icons.assignment_outlined,
                          iconColor: const Color(0xFF2E7D32),
                          bgColor: const Color(0xFFE8F5E9),
                          label: 'Farm Ledger',
                        ),
                        _buildQuickActionItem(
                          icon: Icons.cloud_outlined,
                          iconColor: const Color(0xFF1976D2),
                          bgColor: const Color(0xFFE3F2FD),
                          label: 'Weather',
                        ),
                        _buildQuickActionItem(
                          icon: Icons.menu_book_outlined,
                          iconColor: const Color(0xFF7B1FA2),
                          bgColor: const Color(0xFFF3E5F5),
                          label: 'Knowledge',
                        ),
                        _buildQuickActionItem(
                          icon: Icons.shopping_bag_outlined,
                          iconColor: const Color(0xFFE65100),
                          bgColor: const Color(0xFFFBE9E7),
                          label: 'Marketplace',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // For Your Farm
                  const Text(
                    'For Your Farm',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Farm Ledger Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Farm Ledger',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryTextColor,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  _ledgerSubtitle,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                            const Icon(Icons.chevron_right, color: Colors.grey),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _buildFinancialBadge(
                                label: 'Income',
                                amount: _ledgerAmount(
                                  _ledgerSummary.totalIncome,
                                ),
                                icon: Icons.trending_up,
                                color: const Color(0xFF2E7D32),
                                bgColor: const Color(0xFFE8F5E9),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildFinancialBadge(
                                label: 'Expenses',
                                amount: _ledgerAmount(
                                  _ledgerSummary.totalExpenses,
                                ),
                                icon: Icons.trending_down,
                                color: const Color(0xFFC62828),
                                bgColor: const Color(0xFFFFEBEE),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildFinancialBadge(
                                label: 'Balance',
                                amount: _ledgerAmount(_ledgerSummary.balance),
                                icon: null,
                                color: const Color(0xFF2E7D32),
                                bgColor: const Color(0xFFE8F5E9),
                              ),
                            ),
                          ],
                        ),
                        if (_ledgerLoadError != null ||
                            _marketplaceSyncError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Tooltip(
                              message:
                                  _ledgerLoadError ?? _marketplaceSyncError!,
                              child: Text(
                                _ledgerLoadError != null
                                    ? 'Could not load your ledger summary.'
                                    : 'Marketplace transactions may not be up to date.',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.deepOrange,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Seasonal Advisory Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Seasonal Advisory',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryTextColor,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Personalized guidance will appear when crop and season details are available.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.grey),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Explore Services
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Explore Services',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryTextColor,
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.explore),
                        child: const Text('See all'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildServiceItem(
                          Icons.article_outlined,
                          'Gov. Schemes',
                        ),
                        _buildServiceItem(Icons.show_chart, 'Loans'),
                        _buildServiceItem(
                          Icons.agriculture_outlined,
                          'Equipment',
                        ),
                        _buildServiceItem(Icons.info_outline, 'Complaints'),
                        _buildServiceItem(
                          Icons.chat_bubble_outline,
                          'Community',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(currentIndex: 0),
    );
  }

  Widget _buildQuickActionItem({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String label,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _onQuickActionTap(label),
          child: SizedBox(
            width: 78,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: iconColor, size: 22),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFinancialBadge({
    required String label,
    required String amount,
    IconData? icon,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 12, color: color),
                const SizedBox(width: 2),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceItem(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.pushNamed(context, AppRoutes.explore),
          child: SizedBox(
            width: 72,
            height: 72,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: const Color(0xFF2E7D32)),
                const SizedBox(height: 4),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
