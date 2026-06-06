import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/student_provider.dart';
import '../services/backup_service.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _isBackingUp = false;
  bool _isRestoring = false;
  late BackupFrequency _selectedFrequency;
  late bool _wifiOnly;

  @override
  void initState() {
    super.initState();
    _selectedFrequency = BackupService.getFrequency();
    _wifiOnly = BackupService.getWifiOnly();
  }

  Future<void> _backupNow() async {
    setState(() => _isBackingUp = true);
    final auth = context.read<AuthProvider>();
    final l10n = context.read<LocaleProvider>().l10n;

    final success = await auth.backupToCloud();

    if (mounted) {
      setState(() => _isBackingUp = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(success ? Icons.cloud_done : Icons.cloud_off,
                  color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                    l10n.get(success ? 'backup_success' : 'backup_failed')),
              ),
            ],
          ),
          backgroundColor:
              success ? const Color(0xFF10B981) : const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Future<void> _restoreNow() async {
    final l10n = context.read<LocaleProvider>().l10n;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: Color(0xFFD97706), size: 28),
            const SizedBox(width: 12),
            Text(l10n.get('restore_from_cloud')),
          ],
        ),
        content: Text(l10n.get('restore_warning')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.get('cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: ThemeProvider.primaryLight,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.get('restore')),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (confirm != true) return;

    setState(() => _isRestoring = true);
    final auth = context.read<AuthProvider>();

    final success = await auth.restoreFromCloud();

    if (mounted) {
      setState(() => _isRestoring = false);
      if (success) {
        context.read<StudentProvider>().loadStudents();
      }
      final l10n2 = context.read<LocaleProvider>().l10n;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(success ? Icons.cloud_done : Icons.cloud_off,
                  color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                    l10n2.get(success ? 'restore_success' : 'restore_failed')),
              ),
            ],
          ),
          backgroundColor:
              success ? const Color(0xFF10B981) : const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.watch<LocaleProvider>().l10n;
    final auth = context.watch<AuthProvider>();
    final teal = isDark ? ThemeProvider.primaryDark : ThemeProvider.primaryLight;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF000000) : const Color(0xFFFAFAF9),
      appBar: AppBar(
        title: Text(l10n.get('backup_restore')),
        backgroundColor: teal,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const SizedBox(height: 6),

          // Back Up button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: (_isBackingUp || auth.isBusy) ? null : _backupNow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: teal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: _isBackingUp
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        l10n.get('backup_now').toUpperCase(),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            letterSpacing: 0.8),
                      ),
              ),
            ),
          ),

          _buildDivider(isDark),

          // Settings
          _buildSettingItem(
            isDark: isDark,
            icon: Icons.cloud_upload_outlined,
            iconColor: const Color(0xFF8B5CF6),
            title: l10n.get('auto_backup_frequency'),
            subtitle:
                l10n.get(BackupService.frequencyLabel(_selectedFrequency)),
            onTap: () => _showFrequencyPicker(isDark, l10n),
          ),

          _buildSettingItem(
            isDark: isDark,
            icon: Icons.account_circle_outlined,
            iconColor: const Color(0xFF10B981),
            title: l10n.get('backup_account'),
            subtitle: auth.currentUser?.email ?? '',
          ),

          _buildDivider(isDark),

          // Wi-Fi Toggle
          _buildToggleItem(
            isDark: isDark,
            icon: Icons.wifi_rounded,
            iconColor: const Color(0xFF06B6D4),
            title: l10n.get('backup_wifi_only'),
            value: _wifiOnly,
            onChanged: (val) async {
              setState(() => _wifiOnly = val);
              await BackupService.setWifiOnly(val);
            },
          ),

          _buildDivider(isDark),

          // Restore
          _buildSettingItem(
            isDark: isDark,
            icon: Icons.cloud_download_outlined,
            iconColor: const Color(0xFFD97706),
            title: l10n.get('restore_from_cloud'),
            subtitle: l10n.get('restore_desc'),
            onTap: _isRestoring ? null : _restoreNow,
            trailing: _isRestoring
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: teal,
                    ),
                  )
                : null,
          ),

          const SizedBox(height: 24),

          // Encryption notice
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Icon(Icons.lock_outline,
                    size: 14,
                    color: isDark
                        ? const Color(0xFF78716C)
                        : const Color(0xFFA8A29E)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.get('backup_encrypted_notice'),
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? const Color(0xFF78716C)
                          : const Color(0xFFA8A29E),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSettingItem({
    required bool isDark,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return Material(
      color: isDark ? const Color(0xFF141414) : Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 24),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white : const Color(0xFF1C1917),
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? const Color(0xFFA8A29E)
                              : const Color(0xFF78716C),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggleItem({
    required bool isDark,
    required IconData icon,
    required Color iconColor,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      color: isDark ? const Color(0xFF141414) : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white : const Color(0xFF1C1917),
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: ThemeProvider.primaryLight,
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(
      height: 1,
      thickness: 0.5,
      color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE7E5E4),
    );
  }

  void _showFrequencyPicker(bool isDark, dynamic l10n) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF3A3A3A)
                    : const Color(0xFFD6D3D1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.get('auto_backup_frequency'),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1C1917),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            ...BackupFrequency.values.map((freq) {
              final isSelected = _selectedFrequency == freq;
              return ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20),
                leading: Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: isSelected
                      ? ThemeProvider.primaryLight
                      : (isDark
                          ? const Color(0xFF78716C)
                          : const Color(0xFFD6D3D1)),
                ),
                title: Text(
                  l10n.get(BackupService.frequencyLabel(freq)),
                  style: TextStyle(
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.normal,
                    color: isDark ? Colors.white : const Color(0xFF1C1917),
                  ),
                ),
                onTap: () async {
                  setState(() => _selectedFrequency = freq);
                  await BackupService.setFrequency(freq);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              );
            }),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

}
