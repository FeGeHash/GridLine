import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../core/providers/pro_provider.dart';

extension on ProFeature {
  String get label {
    switch (this) {
      case ProFeature.basicStandings: return 'Basic Standings';
      case ProFeature.upcomingRace: return 'Upcoming Race';
      case ProFeature.basicDriverProfiles: return 'Driver Profiles';
      case ProFeature.standardWidgets: return 'Standard Widgets';
      case ProFeature.basicNews: return 'Basic News';
      case ProFeature.advancedStatistics: return 'Advanced Statistics';
      case ProFeature.premiumWidgetDesigns: return 'Premium Widget Designs';
      case ProFeature.unlimitedWidgetCustomization: return 'Unlimited Customization';
      case ProFeature.historicalComparisons: return 'Historical Comparisons';
      case ProFeature.advancedNotifications: return 'Advanced Notifications';
      case ProFeature.adFreeExperience: return 'Ad-Free Experience';
      case ProFeature.raceWeekendPro: return 'Race Weekend PRO';
      case ProFeature.newsPro: return 'News PRO';
      case ProFeature.customThemes: return 'Custom Themes';
      case ProFeature.driverComparison: return 'Driver Comparison';
    }
  }

  String get description {
    switch (this) {
      case ProFeature.basicStandings: return 'Live driver & constructor standings';
      case ProFeature.upcomingRace: return 'Next race countdown and info';
      case ProFeature.basicDriverProfiles: return 'Driver numbers, teams, and points';
      case ProFeature.standardWidgets: return 'Home screen widgets';
      case ProFeature.basicNews: return 'F1 news from official sources';
      case ProFeature.advancedStatistics: return 'Qualifying vs race pace, head-to-head stats, career analytics';
      case ProFeature.premiumWidgetDesigns: return 'Exclusive premium widget layouts';
      case ProFeature.unlimitedWidgetCustomization: return 'Custom colors, backgrounds, layouts';
      case ProFeature.historicalComparisons: return 'Previous seasons, cross-year comparisons';
      case ProFeature.advancedNotifications: return 'Session reminders, personalized alerts';
      case ProFeature.adFreeExperience: return 'Clean experience without any ads';
      case ProFeature.raceWeekendPro: return 'Full weekend schedule, session results, personalized countdowns';
      case ProFeature.newsPro: return 'Bookmarks, advanced filters, driver/team news';
      case ProFeature.customThemes: return 'Custom gradients, typography, accent colors';
      case ProFeature.driverComparison: return 'Compare any two drivers side-by-side';
    }
  }

  IconData get icon {
    switch (this) {
      case ProFeature.basicStandings: return Icons.leaderboard;
      case ProFeature.upcomingRace: return Icons.event;
      case ProFeature.basicDriverProfiles: return Icons.person;
      case ProFeature.standardWidgets: return Icons.widgets;
      case ProFeature.basicNews: return Icons.article;
      case ProFeature.advancedStatistics: return Icons.analytics;
      case ProFeature.premiumWidgetDesigns: return Icons.auto_awesome;
      case ProFeature.unlimitedWidgetCustomization: return Icons.palette;
      case ProFeature.historicalComparisons: return Icons.history;
      case ProFeature.advancedNotifications: return Icons.notifications_active;
      case ProFeature.adFreeExperience: return Icons.block;
      case ProFeature.raceWeekendPro: return Icons.schedule;
      case ProFeature.newsPro: return Icons.bookmark;
      case ProFeature.customThemes: return Icons.color_lens;
      case ProFeature.driverComparison: return Icons.compare_arrows;
    }
  }
}

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  String? _selectedPlan;
  bool _isProcessing = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final proProvider = context.watch<ProProvider>();
    final iap = proProvider.iap;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  theme.colorScheme.surface,
                  theme.colorScheme.surface.withValues(alpha: 0.95),
                  Colors.black,
                ],
              ),
            ),
          ),
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    theme.colorScheme.primary.withValues(alpha: 0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    (theme.colorScheme.tertiary ?? theme.colorScheme.primary)
                        .withValues(alpha: 0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.close,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const Spacer(),
                      Text(
                        'GRIDLINE PRO',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: [
                      const SizedBox(height: 16),
                      // Premium badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              theme.colorScheme.primary,
                              theme.colorScheme.tertiary ?? theme.colorScheme.primary,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.star, color: Colors.white, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'PREMIUM',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Unlock the Full\nF1 Experience',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: theme.colorScheme.onSurface,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Advanced stats, premium widgets, exclusive features.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 28),
                      // Pricing plans
                      _SectionHeader(
                          label: 'CHOOSE YOUR PLAN', icon: Icons.credit_card, color: theme.colorScheme.primary),
                      const SizedBox(height: 12),
                      if (iap.monthlyProduct != null)
                        _PlanCard(
                          product: iap.monthlyProduct!,
                          isSelected: _selectedPlan == 'monthly',
                          label: 'Monthly',
                          subtitle: 'Cancel anytime',
                          badge: null,
                          onTap: () => setState(() => _selectedPlan = 'monthly'),
                          theme: theme,
                        ),
                      if (iap.yearlyProduct != null)
                        _PlanCard(
                          product: iap.yearlyProduct!,
                          isSelected: _selectedPlan == 'yearly',
                          label: 'Yearly',
                          subtitle: 'Best value — Save 40%',
                          badge: 'BEST VALUE',
                          onTap: () => setState(() => _selectedPlan = 'yearly'),
                          theme: theme,
                        ),
                      if (iap.lifetimeProduct != null)
                        _PlanCard(
                          product: iap.lifetimeProduct!,
                          isSelected: _selectedPlan == 'lifetime',
                          label: 'Lifetime',
                          subtitle: 'One-time payment',
                          badge: 'PRO',
                          onTap: () => setState(() => _selectedPlan = 'lifetime'),
                          theme: theme,
                        ),
                      const SizedBox(height: 20),
                      // Error message
                      if (_error != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: theme.colorScheme.error.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            _error!,
                            style: TextStyle(color: theme.colorScheme.error, fontSize: 13),
                          ),
                        ),
                      // Feature list
                      _SectionHeader(label: 'INCLUDED IN PRO', icon: Icons.star, color: theme.colorScheme.primary),
                      const SizedBox(height: 12),
                      ...ProFeature.values
                          .where((f) => !f.freeFeatures)
                          .take(6)
                          .map((f) => _FeatureRow(feature: f, theme: theme)),
                      const SizedBox(height: 20),
                      // Subscribe button
                      if (!proProvider.isPro)
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _selectedPlan == null || _isProcessing
                                ? null
                                : _subscribe,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.colorScheme.primary,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor:
                                  theme.colorScheme.primary.withValues(alpha: 0.3),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            child: _isProcessing
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    'SUBSCRIBE',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 2,
                                    ),
                                  ),
                          ),
                        ),
                      if (proProvider.isPro)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: theme.colorScheme.primary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle,
                                  color: theme.colorScheme.primary, size: 24),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'PRO Active',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                    Text(
                                      proProvider.unlockDate != null
                                          ? 'Since ${_formatDate(proProvider.unlockDate!)}'
                                          : 'Active',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () async {
                                  await proProvider.lockPro();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('PRO disabled')),
                                    );
                                  }
                                },
                                child: Text(
                                  'Disable',
                                  style: TextStyle(
                                    color: theme.colorScheme.error,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 20),
                      // Restore purchases
                      TextButton.icon(
                        onPressed: () async {
                          await iap.restorePurchases();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Checking for previous purchases...'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                        icon: Icon(Icons.restore, size: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
                        label: Text(
                          'Restore Purchases',
                          style: TextStyle(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Legal
                      Text(
                        'Subscriptions auto-renew unless cancelled 24h before the end of the period. '
                        'Manage in your Google Play settings. By subscribing you agree to our Terms of Service.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _subscribe() async {
    final proProvider = context.read<ProProvider>();
    final iap = proProvider.iap;

    setState(() {
      _isProcessing = true;
      _error = null;
    });

    try {
      bool success = false;
      switch (_selectedPlan) {
        case 'monthly':
          success = await iap.purchaseMonthly();
          break;
        case 'yearly':
          success = await iap.purchaseYearly();
          break;
        case 'lifetime':
          success = await iap.purchaseLifetime();
          break;
      }

      if (!success && context.mounted) {
        setState(() {
          _error = 'Failed to start purchase. Please try again.';
        });
      }
    } catch (e) {
      if (context.mounted) {
        setState(() {
          _error = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _FeatureRow extends StatelessWidget {
  final ProFeature feature;
  final ThemeData theme;

  const _FeatureRow({required this.feature, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              feature.icon,
              color: theme.colorScheme.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  feature.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.check_circle, size: 18, color: theme.colorScheme.primary),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _SectionHeader({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: color,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Divider(height: 1, color: color.withValues(alpha: 0.3))),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  final ProductDetails product;
  final bool isSelected;
  final String label;
  final String subtitle;
  final String? badge;
  final VoidCallback onTap;
  final ThemeData theme;

  const _PlanCard({
    required this.product,
    required this.isSelected,
    required this.label,
    required this.subtitle,
    this.badge,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.1)
              : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary.withValues(alpha: 0.5)
                : theme.colorScheme.outline.withValues(alpha: 0.15),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(alpha: 0.15),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            // Radio
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface.withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            // Label
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [theme.colorScheme.primary, theme.colorScheme.tertiary ?? theme.colorScheme.primary],
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            badge!,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            // Price
            Text(
              product.price,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
