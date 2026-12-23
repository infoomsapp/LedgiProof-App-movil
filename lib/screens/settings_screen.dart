import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart' show themeController;
import '../services/delete_account_link.dart';
import '../services/workspace_service.dart';
import '../theme/app_theme.dart';
import '../widgets/lp_logo.dart';

/// Settings: appearance, who you are signed in as, and which workspace this
/// session is pointed at.
class SettingsScreen extends StatefulWidget {
  final Workspace workspace;
  const SettingsScreen({super.key, required this.workspace});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // The LedgiProof ID (profiles.lp_user_code): signs in in place of the email.
  String? _userId;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    final uid = Supabase.instance.client.auth.currentUser?.id;
    if (uid == null) return;
    try {
      final row = await Supabase.instance.client
          .from('profiles').select('lp_user_code').eq('id', uid).maybeSingle();
      if (mounted) setState(() => _userId = row?['lp_user_code'] as String?);
    } catch (_) {/* the row just stays hidden */}
  }

  @override
  Widget build(BuildContext context) {
    final email = Supabase.instance.client.auth.currentUser?.email ?? '—';

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Settings',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        children: [
          Center(child: LpLogo(height: 84)),
          const SizedBox(height: 20),
          const _GroupTitle('Appearance'),
          _ThemeOption(
            icon: Icons.brightness_auto_outlined,
            label: 'Match my phone',
            mode: LpThemeMode.system,
            onPick: _pick,
          ),
          _ThemeOption(
            icon: Icons.light_mode_outlined,
            label: 'Light',
            mode: LpThemeMode.light,
            onPick: _pick,
          ),
          _ThemeOption(
            icon: Icons.dark_mode_outlined,
            label: 'Dark',
            mode: LpThemeMode.dark,
            onPick: _pick,
          ),
          const _GroupRule(),
          const _GroupTitle('Account'),
          _InfoRow(icon: Icons.mail_outline, label: 'Signed in as', value: email),
          if (_userId != null)
            _InfoRow(icon: Icons.fingerprint, label: 'User ID', value: _userId!),
          _InfoRow(
              icon: Icons.apartment_outlined,
              label: 'Workspace',
              value: widget.workspace.orgName),
          _InfoRow(
              icon: Icons.badge_outlined,
              label: 'Your role',
              value: widget.workspace.role),
          const _GroupRule(),
          _ActionRow(
            icon: Icons.logout,
            label: 'Sign out',
            color: AppColors.ink,
            onTap: () => Supabase.instance.client.auth.signOut(),
          ),
          _ActionRow(
            icon: Icons.delete_outline,
            label: 'Delete account',
            color: AppColors.red,
            opensBrowser: true,
            onTap: () => openDeleteAccount(context),
          ),
        ],
      ),
    );
  }

  Future<void> _pick(LpThemeMode mode) async {
    await themeController.setMode(mode);
    if (mounted) setState(() {});
  }
}

class _ThemeOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final LpThemeMode mode;
  final Future<void> Function(LpThemeMode) onPick;

  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.mode,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final selected = themeController.mode == mode;
    return InkWell(
      onTap: () => onPick(mode),
      child: Padding(
        padding: _rowPadding,
        child: Row(
          children: [
            Icon(icon,
                size: 20,
                color: selected ? AppColors.primary : AppColors.inkMuted),
            const SizedBox(width: 16),
            Text(label,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? AppColors.primary : AppColors.ink,
                )),
            const Spacer(),
            if (selected)
              Icon(Icons.check_circle, size: 20, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: _rowPadding,
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.inkMuted),
          const SizedBox(width: 16),
          Text(label,
              style: TextStyle(fontSize: 14.5, color: AppColors.inkMuted)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool opensBrowser;
  final VoidCallback onTap;

  const _ActionRow({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.opensBrowser = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: _rowPadding,
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 16),
            Text(label,
                style: TextStyle(
                    fontSize: 14.5, fontWeight: FontWeight.w500, color: color)),
            const Spacer(),
            if (opensBrowser)
              Icon(Icons.open_in_new, size: 16, color: AppColors.inkMuted),
          ],
        ),
      ),
    );
  }
}

/// Every row is at least 48 high, the minimum comfortable touch target.
const _rowPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 14);

class _GroupTitle extends StatelessWidget {
  final String text;
  const _GroupTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.inkMuted,
        ),
      ),
    );
  }
}

/// The one line on the page: it separates groups, never single rows.
class _GroupRule extends StatelessWidget {
  const _GroupRule();

  @override
  Widget build(BuildContext context) =>
      Divider(height: 25, thickness: 1, color: AppColors.border);
}
