import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/pro_provider.dart';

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
    final pro = context.watch<ProProvider>();
    return Scaffold(
      body: Stack(children: [
        Container(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [theme.colorScheme.surface, theme.colorScheme.surface.withValues(alpha: 0.95), Colors.black],
        ))),
        Positioned(top: -100, right: -100, child: Container(width: 300, height: 300, decoration: BoxDecoration(
          shape: BoxShape.circle, gradient: RadialGradient(colors: [theme.colorScheme.primary.withValues(alpha: 0.15), Colors.transparent])))),
        SafeArea(child: Column(children: [
          Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), child: Row(children: [
            IconButton(icon: Icon(Icons.close, color: theme.colorScheme.onSurface.withValues(alpha: 0.7)), onPressed: () => Navigator.pop(context)),
            const Spacer(),
            Text('GRIDLINE PRO', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2, color: theme.colorScheme.primary)),
            const Spacer(), const SizedBox(width: 48),
          ])),
          Expanded(child: ListView(physics: const BouncingScrollPhysics(), padding: const EdgeInsets.symmetric(horizontal: 24), children: [
            const SizedBox(height: 16),
            Container(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), decoration: BoxDecoration(
              gradient: LinearGradient(colors: [theme.colorScheme.primary, theme.colorScheme.tertiary ?? theme.colorScheme.primary]),
              borderRadius: BorderRadius.circular(30)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.star, color: Colors.white, size: 18), const SizedBox(width: 8),
                const Text('PREMIUM', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
              ])),
            const SizedBox(height: 24),
            const Text('Unlock the Full\nF1 Experience', textAlign: TextAlign.center, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, height: 1.1)),
            const SizedBox(height: 12),
            Text('Advanced stats, premium widgets, exclusive features.', textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurface.withValues(alpha: 0.6), height: 1.5)),
            const SizedBox(height: 28),
            _SectionHeader(label: 'CHOOSE YOUR PLAN', icon: Icons.credit_card, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            _Plan(planId: 'monthly', price: '\$2.99/mo', label: 'Monthly', subtitle: 'Cancel anytime',
              isSelected: _selectedPlan == 'monthly', badge: null, onTap: () => setState(() => _selectedPlan = 'monthly'), theme: theme),
            _Plan(planId: 'yearly', price: '\$19.99/yr', label: 'Yearly', subtitle: 'Best value — Save 40%',
              isSelected: _selectedPlan == 'yearly', badge: 'BEST VALUE', onTap: () => setState(() => _selectedPlan = 'yearly'), theme: theme),
            _Plan(planId: 'lifetime', price: '\$49.99', label: 'Lifetime', subtitle: 'One-time payment',
              isSelected: _selectedPlan == 'lifetime', badge: 'PRO', onTap: () => setState(() => _selectedPlan = 'lifetime'), theme: theme),
            const SizedBox(height: 20),
            if (_error != null) Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(
              color: theme.colorScheme.error.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.error.withValues(alpha: 0.3))),
              child: Text(_error!, style: TextStyle(color: theme.colorScheme.error, fontSize: 13))),
            _SectionHeader(label: 'INCLUDED IN PRO', icon: Icons.star, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            _FeatureRow(feature: ProFeature.newsPro, theme: theme),
            ...ProFeature.values.where((f) => !f.freeFeatures).take(6).map((f) => _FeatureRow(feature: f, theme: theme)),
            const SizedBox(height: 20),
            if (!pro.isPro) SizedBox(width: double.infinity, height: 56, child: ElevatedButton(
              onPressed: _selectedPlan == null || _isProcessing ? null : _activatePro,
              style: ElevatedButton.styleFrom(backgroundColor: theme.colorScheme.primary, foregroundColor: Colors.white,
                disabledBackgroundColor: theme.colorScheme.primary.withValues(alpha: 0.3),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              child: _isProcessing
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('SUBSCRIBE', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2)))),
            if (pro.isPro) Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.3))),
              child: Row(children: [
                Icon(Icons.check_circle, color: theme.colorScheme.primary, size: 24), const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('PRO Active', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                  Text(pro.unlockDate != null ? 'Since ${pro.unlockDate!.day}/${pro.unlockDate!.month}/${pro.unlockDate!.year}' : 'Active',
                    style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
                ])),
                TextButton(onPressed: () async { await pro.lockPro(); if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PRO disabled'))); },
                  child: Text('Disable', style: TextStyle(color: theme.colorScheme.error, fontSize: 12, fontWeight: FontWeight.w600))),
              ])),
            const SizedBox(height: 20),
            Text('GRIDLINE PRO coming soon on Google Play & App Store.\nUse debug unlock in Settings to test PRO features.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurface.withValues(alpha: 0.4), height: 1.5)),
            const SizedBox(height: 100),
          ])),
        ])),
      ]),
    );
  }

  Future<void> _activatePro() async {
    setState(() { _isProcessing = true; _error = null; });
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) setState(() {
      _isProcessing = false;
      _error = 'Subscriptions coming soon on Google Play & App Store. Use debug unlock in Settings to test PRO features.';
    });
  }
}

class _Plan extends StatelessWidget {
  final String planId, price, label, subtitle;
  final String? badge;
  final bool isSelected;
  final VoidCallback onTap;
  final ThemeData theme;
  const _Plan({required this.planId, required this.price, required this.label, required this.subtitle,
    required this.isSelected, this.badge, required this.onTap, required this.theme});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSelected ? theme.colorScheme.primary.withValues(alpha: 0.1) : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isSelected ? theme.colorScheme.primary.withValues(alpha: 0.5) : theme.colorScheme.outline.withValues(alpha: 0.15), width: isSelected ? 2 : 1),
        boxShadow: isSelected ? [BoxShadow(color: theme.colorScheme.primary.withValues(alpha: 0.15), blurRadius: 12, spreadRadius: 1)] : null),
      child: Row(children: [
        Container(width: 22, height: 22, decoration: BoxDecoration(shape: BoxShape.circle,
          border: Border.all(color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface.withValues(alpha: 0.3), width: 2)),
          child: isSelected ? Center(child: Container(width: 12, height: 12, decoration: BoxDecoration(shape: BoxShape.circle, color: theme.colorScheme.primary))) : null),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(children: [
            Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            if (badge != null) ...[
              const SizedBox(width: 8),
              Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(gradient: LinearGradient(colors: [theme.colorScheme.primary, theme.colorScheme.tertiary ?? theme.colorScheme.primary]), borderRadius: BorderRadius.circular(4)),
                child: Text(badge!, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1)),
              ),
            ],
          ]),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
        ])),
        Text(price, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
      ])));
  }
}

class _FeatureRow extends StatelessWidget {
  final ProFeature feature; final ThemeData theme;
  const _FeatureRow({required this.feature, required this.theme});
  @override
  Widget build(BuildContext context) {
    return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.15))),
      child: Row(children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: theme.colorScheme.primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
          child: Icon(feature.icon, color: theme.colorScheme.primary, size: 22)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(feature.label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2), Text(feature.description, style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.6), height: 1.3), maxLines: 2, overflow: TextOverflow.ellipsis),
        ])),
        const SizedBox(width: 8), Icon(Icons.check_circle, size: 18, color: theme.colorScheme.primary),
      ]));
  }
}

class _SectionHeader extends StatelessWidget {
  final String label; final IconData icon; final Color color;
  const _SectionHeader({required this.label, required this.icon, required this.color});
  @override
  Widget build(BuildContext context) {
    return Row(children: [Icon(icon, color: color, size: 16), const SizedBox(width: 8),
      Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 2, color: color)),
      const SizedBox(width: 12), Expanded(child: Divider(height: 1, color: color.withValues(alpha: 0.3)))]);
  }
}
