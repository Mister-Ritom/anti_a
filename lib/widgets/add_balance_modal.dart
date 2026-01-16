import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/firestore_service.dart';
import '../services/analytics_service.dart';
import '../services/preferences_service.dart';
import '../theme/app_theme.dart';
import '../screens/add_transaction_screen.dart';

class AddBalanceModal extends StatelessWidget {
  const AddBalanceModal({super.key});

  @override
  Widget build(BuildContext context) {
    final themeColors = Theme.of(context).extension<AppColorsExtension>()!;
    
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Manage Wallet',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 32),
          
          _ActionTile(
            title: 'Add Funds',
            subtitle: 'Deposit money to your wallet',
            icon: Icons.account_balance_wallet,
            color: Colors.greenAccent,
            themeColors: themeColors,
            onTap: () async {
              Navigator.pop(context);
              _showAddFundsDialog(context);
            },
          ),
          const SizedBox(height: 16),
          _ActionTile(
            title: 'Log Transaction',
            subtitle: 'Record an expense or resisted impulse',
            icon: Icons.receipt_long,
            color: themeColors.accentColor, // Use theme accent
            themeColors: themeColors,
            onTap: () async {
              final navigator = Navigator.of(context);
              final result = await navigator.push<bool>(
                MaterialPageRoute(builder: (_) => const AddTransactionScreen(initialIsImpulse: false))
              );
              if (navigator.canPop()) {
                navigator.pop(result);
              }
            },
          ),
        ],
      ),
    );
  }

  void _showAddFundsDialog(BuildContext context) {
    final controller = TextEditingController();
    final themeColors = Theme.of(context).extension<AppColorsExtension>()!;
    final theme = Theme.of(context);

    showDialog(
      context: context, 
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent, // Transparent to use NeonCard or custom container
        insetPadding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: themeColors.glassBorder),
            boxShadow: [
              BoxShadow(
                color: themeColors.accentColor.withValues(alpha: 0.1),
                blurRadius: 20,
              )
            ]
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
             mainAxisSize: MainAxisSize.min,
             children: [
               Icon(Icons.account_balance_wallet, color: themeColors.accentColor, size: 40),
               const SizedBox(height: 16),
               const Text('Add Funds', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
               const SizedBox(height: 24),
               
               TextField(
                controller: controller,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: Colors.white, fontSize: 18),
                decoration: InputDecoration(
                  prefixText: '${context.watch<PreferencesService>().currency} ',
                  prefixStyle: TextStyle(color: themeColors.accentColor, fontSize: 18),
                  labelText: 'Amount',
                  labelStyle: const TextStyle(color: Colors.grey),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: themeColors.glassBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: themeColors.accentColor),
                  ),
                  filled: true,
                  fillColor: themeColors.subtleCardColor,
                ),
              ),
              const SizedBox(height: 32),
              
              Row(
                children: [
                   Expanded(
                     child: TextButton(
                       onPressed: () => Navigator.pop(ctx),
                       child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                     ),
                   ),
                   const SizedBox(width: 16),
                   Expanded(
                     child: ElevatedButton(
                        onPressed: () {
                          final val = double.tryParse(controller.text);
                          if (val != null) {
                            ctx.read<FirestoreService>().addTransaction(
                              amount: val, 
                              category: 'Deposit', 
                              isIncome: true
                            );
                            ctx.read<AnalyticsService>().logEvent(
                              name: 'add_funds', 
                              parameters: {'amount': val}
                            );
                          }
                          Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: themeColors.accentColor,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Add Funds', style: TextStyle(fontWeight: FontWeight.bold)),
                     ),
                   ),
                ],
              )
             ],
          ),
        ),
      )
    );
  }
}

class _ActionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final AppColorsExtension themeColors;

  const _ActionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    required this.themeColors,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: themeColors.subtleCardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: themeColors.glassBorder),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
