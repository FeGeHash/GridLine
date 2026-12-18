import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/pro_provider.dart';
import '../core/services/iap_service.dart';

class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final pro = context.watch<ProProvider>();
    final theme = Theme.of(context);
    return Scaffold(
        appBar: AppBar(title: const Text('GRIDLINE PRO')),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child:
                        ListView(padding: const EdgeInsets.all(20), children: [
                      Icon(pro.isPro ? Icons.verified : Icons.workspace_premium,
                          size: 64, color: theme.colorScheme.primary),
                      const SizedBox(height: 16),
                      Text(pro.isPro ? 'PRO Active' : 'Make the grid yours',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 12),
                      const Text(
                          'Design four custom home widgets, compare drivers, explore past seasons and session results, and filter your news.',
                          textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      if (pro.busy) const LinearProgressIndicator(),
                      if (pro.message != null)
                        Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(pro.message!)),
                      if (pro.isPro) ...[
                        ListTile(
                            leading: const Icon(Icons.check_circle_outline),
                            title: Text(pro.rewardOnly
                                ? 'Points pass through ${DateFormat.yMMMd().add_jm().format(pro.rewards.expires!.toLocal())} • No renewal'
                                : plans[pro.unlockMethod] ??
                                    'Developer preview')),
                        if (!pro.rewardOnly &&
                            !pro.isDevUnlock &&
                            pro.unlockMethod != 'gridline_pro_lifetime')
                          const Text(
                              'Manage or cancel in Google Play → Payments & subscriptions → Subscriptions.')
                      ] else ...[
                        if (pro.products.isEmpty && !pro.busy)
                          const Text(
                              'Plans unavailable. Sign in to Google Play and check that GridLine was installed through Play.'),
                        for (final entry in plans.entries)
                          if (pro.products[entry.key] case final item?)
                            Card(
                                child: ListTile(
                                    contentPadding: const EdgeInsets.all(14),
                                    title: Text(entry.value),
                                    subtitle: Text(entry.key
                                            .endsWith('lifetime')
                                        ? 'One-time purchase'
                                        : 'Renews every ${entry.key.endsWith("monthly") ? "month" : "year"} until canceled'),
                                    trailing: FilledButton(
                                        onPressed: pro.busy || pro.paymentPending
                                            ? null
                                            : () => pro.buy(entry.key),
                                        child: Text(item.price)))),
                        if (pro.products.isNotEmpty)
                          const Text(
                              'Tap a price to review payment in Google Play. You can cancel subscriptions in Google Play.'),
                      ],
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                          onPressed: pro.busy
                              ? null
                              : () => pro.refresh(restore: true),
                          icon: const Icon(Icons.restore),
                          label: const Text('Restore purchases')),
                      if (!pro.busy && !pro.isPro)
                        TextButton(
                            onPressed: () => pro.refresh(),
                            child: const Text('Refresh plans')),
                    ])))));
  }
}
