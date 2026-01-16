import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/preferences_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesService>();
    final themeColors = Theme.of(context).extension<AppColorsExtension>()!;
    
    return Scaffold(
      // Background handled by global theme
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Settings', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _SectionHeader(title: 'Appearance', color: themeColors.accentColor),
          _SettingsTile(
            icon: Icons.dark_mode,
            title: 'Midnight Theme',
            subtitle: prefs.isMidnightTheme ? 'Deep Midnight Enabled' : 'Standard Dark Mode',
            trailing: Switch(
              value: prefs.isMidnightTheme, 
              onChanged: (val) => prefs.setMidnightTheme(val),
              activeTrackColor: themeColors.accentColor,
            ),
            themeColors: themeColors,
          ),
          
          const SizedBox(height: 30),
          _SectionHeader(title: 'Preferences', color: themeColors.accentColor),
          _SettingsTile(
            themeColors: themeColors,
             icon: Icons.currency_exchange,
             title: 'Currency Symbol',
             trailing: DropdownButton<String>(
               dropdownColor: themeColors.subtleCardColor,
               value: prefs.currency,
               underline: const SizedBox(),
               style: const TextStyle(color: Colors.white),
               items: const [
                 DropdownMenuItem(value: '\$', child: Text('\$ USD')),
                 DropdownMenuItem(value: '₹', child: Text('₹ INR')),
                 DropdownMenuItem(value: '€', child: Text('€ EUR')),
                 DropdownMenuItem(value: '£', child: Text('£ GBP')),
               ],
               onChanged: (val) {
                 if(val != null) {
                   prefs.setCurrency(val);
                 }
               },
             ),
          ),
          _SettingsTile(
            themeColors: themeColors,
            icon: Icons.analytics,
            title: 'Share Analytics',
            subtitle: 'Help us improve Anti-A',
            trailing: Switch(
              value: prefs.analyticsEnabled,
              onChanged: (val) {
                prefs.setAnalyticsEnabled(val);
              },
              activeTrackColor: themeColors.accentColor,
            ),
          ),
          
          const SizedBox(height: 30),
          _SectionHeader(title: 'About', color: themeColors.accentColor),
          _SettingsTile(
            themeColors: themeColors,
            icon: Icons.info_outline,
            title: 'Version',
            trailing: const Text('1.0.0 (Beta)', style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Color color;
  const _SectionHeader({required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 5),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: color, 
          fontSize: 12, 
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget trailing;
  final AppColorsExtension themeColors;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.trailing,
    required this.themeColors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: themeColors.subtleCardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: themeColors.glassBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
                if (subtitle != null)
                  Text(subtitle!, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
