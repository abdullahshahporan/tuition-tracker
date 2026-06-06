import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/theme_provider.dart';
import '../services/backup_service.dart';
import 'auth_screen.dart';
import 'backup_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.watch<LocaleProvider>().l10n;
    final auth = context.watch<AuthProvider>();
    final locale = context.watch<LocaleProvider>();
    final theme = context.watch<ThemeProvider>();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF000000), Color(0xFF000000)]
                : const [Color(0xFFFAFAF9), Color(0xFFF5F5F4)],
          ),
        ),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            // ── Header ──
            SliverAppBar(
              expandedHeight: 140,
              floating: false,
              pinned: true,
              elevation: 0,
              backgroundColor: Colors.transparent,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? const [
                              Color(0xFF1A1A1A),
                              Color(0xFF121212),
                              Color(0xFF1A1A1A)
                            ]
                          : const [
                              Color(0xFF78716C),
                              Color(0xFF57534E),
                              Color(0xFF44403C)
                            ],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.person_rounded,
                                    color: Colors.white, size: 32),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.get('profile'),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      l10n.get('app_settings'),
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const SizedBox(height: 16),

                    // ── User Info Card ──
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF141414) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color:
                                Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: isDark
                                    ? ThemeProvider.primaryGradientDark
                                    : ThemeProvider.primaryGradientLight,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              auth.isGuest ? Icons.person_outline : Icons.person,
                              size: 36,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  auth.isGuest
                                      ? l10n.get('guest')
                                      : auth.currentUser?.email ?? '',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? Colors.white
                                        : const Color(0xFF1C1917),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: auth.isGuest
                                        ? ThemeProvider.secondaryLight
                                            .withValues(alpha: 0.15)
                                        : ThemeProvider.primaryLight
                                            .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    auth.isGuest
                                        ? l10n.get('guest')
                                        : l10n.get('signed_in'),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: auth.isGuest
                                          ? ThemeProvider.secondaryLight
                                          : ThemeProvider.primaryLight,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── App Settings ──
                    _buildSectionHeader(l10n.get('app_settings'), isDark),
                    const SizedBox(height: 12),

                    // Theme
                    _buildSettingCard(
                      isDark: isDark,
                      icon: Icons.palette_outlined,
                      iconColor: ThemeProvider.primaryLight,
                      title: l10n.get('theme'),
                      trailing: SegmentedButton<ThemeMode>(
                        segments: [
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: const Icon(Icons.light_mode, size: 18),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: const Icon(Icons.dark_mode, size: 18),
                          ),
                        ],
                        selected: {theme.themeMode},
                        onSelectionChanged: (s) => theme.setThemeMode(s.first),
                        style: ButtonStyle(
                          visualDensity: VisualDensity.compact,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Language
                    _buildSettingCard(
                      isDark: isDark,
                      icon: Icons.translate,
                      iconColor: ThemeProvider.secondaryLight,
                      title: l10n.get('language'),
                      trailing: SegmentedButton<String>(
                        segments: [
                          ButtonSegment(
                            value: 'en',
                            label: Text(l10n.get('english'),
                                style: const TextStyle(fontSize: 13)),
                          ),
                          ButtonSegment(
                            value: 'bn',
                            label: Text(l10n.get('bangla'),
                                style: const TextStyle(fontSize: 13)),
                          ),
                        ],
                        selected: {locale.locale},
                        onSelectionChanged: (s) => locale.setLocale(s.first),
                        style: ButtonStyle(
                          visualDensity: VisualDensity.compact,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── Data Management ──
                    _buildSectionHeader(l10n.get('data_management'), isDark),
                    const SizedBox(height: 12),

                    // Backup & Restore (WhatsApp-style)
                    _buildBackupPreviewCard(
                      context: context,
                      isDark: isDark,
                      l10n: l10n,
                      auth: auth,
                    ),

                    const SizedBox(height: 10),

                    const SizedBox(height: 24),

                    // ── About ──
                    _buildSectionHeader(l10n.get('about'), isDark),
                    const SizedBox(height: 12),
                    _buildSettingCard(
                      isDark: isDark,
                      icon: Icons.info_outline,
                      iconColor: const Color(0xFF78716C),
                      title: l10n.get('app_title'),
                      trailing: Text(
                        l10n.get('version'),
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFFA8A29E)
                              : const Color(0xFF78716C),
                          fontSize: 13,
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // ── Sign Out / Sign In ──
                    if (auth.isGuest)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isDark
                                ? ThemeProvider.primaryGradientDark
                                : ThemeProvider.primaryGradientLight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: (isDark
                                      ? ThemeProvider.primaryDark
                                      : ThemeProvider.primaryLight)
                                  .withValues(alpha: 0.3),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.cloud_off_rounded,
                                color: Colors.white70, size: 36),
                            const SizedBox(height: 12),
                            Text(
                              l10n.get('guest_no_backup'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.of(context).pushAndRemoveUntil(
                                    MaterialPageRoute(
                                        builder: (_) => const AuthScreen()),
                                    (_) => false,
                                  );
                                },
                                icon: const Icon(Icons.login_rounded),
                                label: Text(
                                  l10n.get('sign_in_sign_up'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: isDark
                                      ? ThemeProvider.primaryDark
                                      : ThemeProvider.primaryLight,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton.icon(
                          onPressed: () => _signOut(context),
                          icon: const Icon(Icons.logout,
                              color: Color(0xFFDC2626)),
                          label: Text(
                            l10n.get('sign_out'),
                            style: const TextStyle(
                              color: Color(0xFFDC2626),
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                                color: Color(0xFFDC2626), width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackupPreviewCard({
    required BuildContext context,
    required bool isDark,
    required dynamic l10n,
    required AuthProvider auth,
  }) {
    final isGuest = auth.isGuest;
    final freq = BackupService.getFrequency();
    final lastBackup = BackupService.getLastAutoBackup();

    return Material(
      color: isDark ? const Color(0xFF141414) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: isGuest
            ? null
            : () {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => const BackupScreen(),
                    transitionsBuilder: (_, anim, __, child) {
                      return SlideTransition(
                        position:
                            Tween(begin: const Offset(1, 0), end: Offset.zero)
                                .chain(
                                    CurveTween(curve: Curves.easeInOutCubic))
                                .animate(anim),
                        child: FadeTransition(opacity: anim, child: child),
                      );
                    },
                    transitionDuration: const Duration(milliseconds: 400),
                  ),
                );
              },
        borderRadius: BorderRadius.circular(16),
        splashColor: const Color(0xFF8B5CF6).withValues(alpha: 0.08),
        child: Opacity(
          opacity: isGuest ? 0.5 : 1.0,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color:
                      Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isGuest
                          ? [
                              const Color(0xFF8B5CF6).withValues(alpha: 0.3),
                              const Color(0xFF7C3AED).withValues(alpha: 0.3),
                            ]
                          : const [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.cloud_sync_rounded,
                      color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.get('backup_restore'),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF1C1917),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isGuest
                            ? l10n.get('guest_no_backup')
                            : lastBackup != null
                                ? '${l10n.get('last_backup')}: ${_shortDate(lastBackup)} • ${l10n.get(BackupService.frequencyLabel(freq))}'
                                : l10n.get('no_backup_found'),
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? const Color(0xFFA8A29E)
                              : const Color(0xFF78716C),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (!isGuest)
                  Icon(Icons.chevron_right,
                      color: isDark
                          ? const Color(0xFF3A3A3A)
                          : const Color(0xFFD6D3D1)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _shortDate(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    return '${time.day}/${time.month}/${time.year}';
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: isDark ? const Color(0xFFA8A29E) : const Color(0xFF78716C),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSettingCard({
    required bool isDark,
    required IconData icon,
    required Color iconColor,
    required String title,
    required Widget trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141414) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: isDark ? Colors.white : const Color(0xFF1C1917),
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  void _signOut(BuildContext context) async {
    final l10n = context.read<LocaleProvider>().l10n;
    // Capture provider before async gap
    final authProvider = context.read<AuthProvider>();
    final navigator = Navigator.of(context);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.get('sign_out')),
        content: Text(l10n.get('confirm_sign_out')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.get('cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.get('sign_out')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await authProvider.signOut();
      if (context.mounted) {
        navigator.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AuthScreen()),
          (_) => false,
        );
      }
    }
  }
}
