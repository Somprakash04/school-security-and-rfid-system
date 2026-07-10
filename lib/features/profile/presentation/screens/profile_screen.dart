// lib/features/profile/presentation/screens/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/domain/user_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/shared_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _biometricEnabled = true;
  bool _darkMode         = true;

  Color _roleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:   return AppColors.primary;
      case UserRole.teacher: return AppColors.teacherColor;
      case UserRole.parent:  return AppColors.parentColor;
      case UserRole.student: return AppColors.studentColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is! AuthAuthenticated) return const SizedBox.shrink();
        final user  = state.user;
        final color = _roleColor(user.role);

        return Scaffold(
          backgroundColor: AppColors.bgDeep,
          appBar: AppBar(
            backgroundColor: AppColors.bgDeep,
            title: Text('Profile', style: AppTextStyles.titleLarge),
            leading: const BackIconButton(),
            leadingWidth: 64,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            child: Column(
              children: [

                // ── Hero card ──────────────────────────────
                Container(
                  padding:    const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color:        AppColors.bgCard,
                    borderRadius: BorderRadius.circular(20),
                    border:       Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      // Avatar
                      Container(
                        width:  80, height: 80,
                        decoration: BoxDecoration(
                          color:        color.withValues(alpha: 0.15),
                          shape:        BoxShape.circle,
                          border: Border.all(color: color.withOpacity(0.35), width: 2),
                        ),
                        child: Center(
                          child: Text(
                            user.name.split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join(),
                            style: AppTextStyles.displayMedium.copyWith(
                              color: color, fontWeight: FontWeight.w800, fontSize: 28,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(user.name,
                        style: AppTextStyles.headlineMedium.copyWith(
                          fontWeight: FontWeight.w800,
                        )),
                      const SizedBox(height: 4),
                      Text(user.email, style: AppTextStyles.bodyMedium),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          StatusChip(label: user.role.label, color: color),
                          const SizedBox(width: 8),
                          StatusChip(
                            label: user.schoolName,
                            color: AppColors.textHint,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Account section ────────────────────────
                _ProfileSection(
                  title: 'Account',
                  tiles: [
                    _ProfileTile(
                      icon:  Icons.person_outline_rounded,
                      label: 'Edit Profile',
                      color: AppColors.primary,
                      onTap: () => _showEditSheet(context, user),
                    ),
                    _ProfileTile(
                      icon:  Icons.lock_outline_rounded,
                      label: 'Change Password',
                      color: AppColors.warning,
                      onTap: () => _showChangePassword(context),
                    ),
                    _ProfileTile(
                      icon:  Icons.phone_outlined,
                      label: user.phone,
                      color: AppColors.info,
                      onTap: () {},
                      trailing: const Icon(Icons.copy_rounded,
                        size: 16, color: AppColors.textHint),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ── Preferences section ────────────────────
                _ProfileSection(
                  title: 'Preferences',
                  tiles: [
                    _SwitchTile(
                      icon:    Icons.fingerprint_rounded,
                      label:   'Biometric Login',
                      color:   AppColors.primary,
                      value:   _biometricEnabled,
                      onChanged: (v) => setState(() => _biometricEnabled = v),
                    ),
                    _SwitchTile(
                      icon:    Icons.dark_mode_rounded,
                      label:   'Dark Mode',
                      color:   AppColors.adminColor,
                      value:   _darkMode,
                      onChanged: (v) => setState(() => _darkMode = v),
                    ),
                    _ProfileTile(
                      icon:  Icons.notifications_outlined,
                      label: 'Notification Settings',
                      color: AppColors.warning,
                      onTap: () {
                        // context.push(RouteNames.notifications + '/settings');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ── Support section ────────────────────────
                _ProfileSection(
                  title: 'Support',
                  tiles: [
                    _ProfileTile(
                      icon:  Icons.help_outline_rounded,
                      label: 'Help & FAQ',
                      color: AppColors.info,
                      onTap: () {},
                    ),
                    _ProfileTile(
                      icon:  Icons.privacy_tip_outlined,
                      label: 'Privacy Policy',
                      color: AppColors.textHint,
                      onTap: () {},
                    ),
                    _ProfileTile(
                      icon:  Icons.info_outline_rounded,
                      label: 'App Version  v1.0.0',
                      color: AppColors.textHint,
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Sign out ───────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmSignOut(context),
                    icon:  const Icon(Icons.logout_rounded,
                      color: AppColors.error, size: 18),
                    label: Text('Sign Out',
                      style: AppTextStyles.buttonText.copyWith(
                        color: AppColors.error,
                      )),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.error.withOpacity(0.4)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Sign Out', style: AppTextStyles.titleLarge),
        content: Text('Are you sure you want to sign out?',
          style: AppTextStyles.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecond)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthBloc>().add(LogoutRequested());
            },
            child: Text('Sign Out',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.error, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _showEditSheet(BuildContext context, UserModel user) {
    final nameCtrl  = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone);
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
          24, 20, 24,
          MediaQuery.of(context).viewInsets.bottom + 32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(child: Container(
              width: 40, height: 4, margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color:        AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            )),
            Text('Edit Profile',
              style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            AppTextField(controller: nameCtrl, label: 'Full Name',
              prefixIcon: const Padding(padding: EdgeInsets.all(14),
                child: Icon(Icons.person_outline_rounded, size: 20,
                  color: AppColors.textHint))),
            const SizedBox(height: 16),
            AppTextField(controller: phoneCtrl, label: 'Phone',
              keyboardType: TextInputType.phone,
              prefixIcon: const Padding(padding: EdgeInsets.all(14),
                child: Icon(Icons.phone_outlined, size: 20,
                  color: AppColors.textHint))),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Save Changes',
              icon:  Icons.save_rounded,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePassword(BuildContext context) {
    final oldCtrl  = TextEditingController();
    final newCtrl  = TextEditingController();
    final confCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgCard,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
          24, 20, 24,
          MediaQuery.of(context).viewInsets.bottom + 32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(child: Container(
              width: 40, height: 4, margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color:        AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            )),
            Text('Change Password',
              style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            AppTextField(controller: oldCtrl, label: 'Current Password',
              obscureText: true,
              prefixIcon: const Padding(padding: EdgeInsets.all(14),
                child: Icon(Icons.lock_outline_rounded, size: 20,
                  color: AppColors.textHint))),
            const SizedBox(height: 16),
            AppTextField(controller: newCtrl, label: 'New Password',
              obscureText: true,
              prefixIcon: const Padding(padding: EdgeInsets.all(14),
                child: Icon(Icons.lock_outline_rounded, size: 20,
                  color: AppColors.textHint))),
            const SizedBox(height: 16),
            AppTextField(controller: confCtrl, label: 'Confirm Password',
              obscureText: true,
              textInputAction: TextInputAction.done,
              prefixIcon: const Padding(padding: EdgeInsets.all(14),
                child: Icon(Icons.lock_outline_rounded, size: 20,
                  color: AppColors.textHint))),
            const SizedBox(height: 24),
            PrimaryButton(
              label:     'Update Password',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final String       title;
  final List<Widget> tiles;
  const _ProfileSection({required this.title, required this.tiles});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(title.toUpperCase(),
            style: AppTextStyles.labelLarge.copyWith(
              color: AppColors.textHint, letterSpacing: 0.1)),
        ),
        Container(
          decoration: BoxDecoration(
            color:        AppColors.bgCard,
            borderRadius: BorderRadius.circular(16),
            border:       Border.all(color: AppColors.border),
          ),
          child: Column(children: List.generate(tiles.length * 2 - 1, (i) {
            if (i.isOdd) return const Divider(height: 1);
            return tiles[i ~/ 2];
          })),
        ),
      ],
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData   icon;
  final String     label;
  final Color      color;
  final VoidCallback onTap;
  final Widget?    trailing;

  const _ProfileTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width:  36, height: 36,
              decoration: BoxDecoration(
                color:        color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: AppTextStyles.titleMedium)),
            trailing ?? const Icon(Icons.chevron_right_rounded,
              size: 18, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String   label;
  final Color    color;
  final bool     value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width:  36, height: 36,
            decoration: BoxDecoration(
              color:        color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: AppTextStyles.titleMedium)),
          Switch.adaptive(
            value:            value,
            onChanged:        onChanged,
            activeColor:      AppColors.primary,
            activeTrackColor: AppColors.primary.withOpacity(0.3),
          ),
        ],
      ),
    );
  }
}
