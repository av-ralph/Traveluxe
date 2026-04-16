import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hotel_booking/providers/settings_provider.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:hotel_booking/l10n/app_localizations.dart';
import 'package:hotel_booking/utils/responsive.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDesktop = Responsive.isDesktop(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: Text(
          l10n.settings.toUpperCase(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
            color: theme.textTheme.displayLarge?.color,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: theme.textTheme.displayLarge?.color),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isDesktop ? 600 : double.infinity),
          child: Consumer<SettingsProvider>(
            builder: (context, provider, child) {
              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                physics: const BouncingScrollPhysics(),
                children: [
                  _buildSectionHeader(context, l10n.preferences),
                  _buildToggleTile(
                    context: context,
                    title: l10n.pushNotifications,
                    subtitle: l10n.pushNotificationsSubtitle,
                    value: provider.notificationsEnabled,
                    onChanged: provider.setNotificationsEnabled,
                    icon: Icons.notifications_active_rounded,
                  ),
                  _buildToggleTile(
                    context: context,
                    title: l10n.darkMode,
                    subtitle: l10n.darkModeSubtitle,
                    value: provider.darkMode,
                    onChanged: provider.setDarkMode,
                    icon: Icons.dark_mode_rounded,
                  ),
                  const SizedBox(height: 32),
                  _buildSectionHeader(context, l10n.appInfo),
                  _buildSelectionTile(
                    context: context,
                    title: l10n.language,
                    subtitle: provider.language,
                    icon: Icons.translate_rounded,
                    onTap: () => _showLanguagePicker(context, provider, l10n),
                  ),
                  _buildSelectionTile(
                    context: context,
                    title: l10n.privacyPolicy,
                    icon: Icons.shield_rounded,
                    onTap: () {},
                  ),
                  _buildSelectionTile(
                    context: context,
                    title: l10n.termsOfService,
                    icon: Icons.article_rounded,
                    onTap: () {},
                  ),
                  const SizedBox(height: 40),
                  Center(
                    child: Text(
                      'Version 1.0.0',
                      style: TextStyle(
                        color: theme.brightness == Brightness.dark 
                            ? AppTheme.darkTextSecondary.withOpacity(0.5) 
                            : Colors.grey.shade400,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 16),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: AppTheme.accentColor,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildToggleTile({
    required BuildContext context,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SwitchListTile(
        secondary: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.dark 
                ? Colors.white.withOpacity(0.05) 
                : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon, 
            color: theme.brightness == Brightness.dark ? AppTheme.accentColor : Colors.black, 
            size: 22
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: theme.textTheme.bodyLarge?.color,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: theme.brightness == Brightness.dark 
                ? AppTheme.darkTextSecondary 
                : Colors.grey.shade500,
            height: 1.4,
          ),
        ),
        value: value,
        onChanged: onChanged,
        activeColor: AppTheme.accentColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  Widget _buildSelectionTile({
    required BuildContext context,
    required String title,
    String? subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.dark 
                ? Colors.white.withOpacity(0.05) 
                : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon, 
            color: theme.brightness == Brightness.dark ? AppTheme.accentColor : Colors.black, 
            size: 22
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: theme.textTheme.bodyLarge?.color,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.brightness == Brightness.dark 
                      ? AppTheme.darkTextSecondary 
                      : Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              )
            : null,
        trailing: Icon(
          Icons.chevron_right_rounded,
          size: 22,
          color: theme.brightness == Brightness.dark 
              ? AppTheme.darkTextSecondary.withOpacity(0.3) 
              : Colors.grey.shade400,
        ),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, SettingsProvider provider, AppLocalizations l10n) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: const EdgeInsets.only(top: 12, bottom: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.brightness == Brightness.dark 
                      ? Colors.white.withOpacity(0.1) 
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.selectLanguage,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: theme.textTheme.displayLarge?.color,
                ),
              ),
              const SizedBox(height: 16),
              ...[l10n.english, l10n.spanish, l10n.tagalog].map((lang) {
                final languageName = _getLanguageFromLocalized(lang, l10n);
                final isSelected = provider.language == languageName;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 32),
                  title: Text(
                    lang,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? AppTheme.accentColor : theme.textTheme.bodyLarge?.color,
                      fontSize: 16,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle_rounded, color: AppTheme.accentColor)
                      : null,
                  onTap: () {
                    provider.setLanguage(languageName);
                    Navigator.pop(context);
                  },
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  String _getLanguageFromLocalized(String localizedLang, AppLocalizations l10n) {
    if (localizedLang == l10n.english) return 'English';
    if (localizedLang == l10n.spanish) return 'Spanish';
    if (localizedLang == l10n.tagalog) return 'Tagalog';
    return 'English';
  }
}
