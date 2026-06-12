import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/premium_lottie_widget.dart';
import '../../widgets/animated_illustrations.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({Key? key}) : super(key: key);

  void _showGstDetailsDialog(BuildContext context, WidgetRef ref, UserModel? user) {
    final companyController = TextEditingController(text: user?.companyName ?? '');
    final gstController = TextEditingController(text: user?.gstNumber ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('GST & Business Settings'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: companyController,
                decoration: const InputDecoration(labelText: 'Company/Business Name'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: gstController,
                decoration: const InputDecoration(labelText: 'GSTIN Number'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (user != null) {
                  final updated = user.copyWith(
                    isEnterprise: companyController.text.isNotEmpty,
                    companyName: companyController.text,
                    gstNumber: gstController.text,
                  );
                  await ref.read(authProvider.notifier).updateProfile(updated);
                  if (context.mounted) {
                    context.pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Business profiles updated!')),
                    );
                  }
                }
              },
              child: const Text('Save Details'),
            ),
          ],
        );
      },
    );
  }

  void _showReferEarnDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Refer & Earn \$25'),
        content: const Text(
          'Share your referral code MOVEX-REFER with friends. Get \$25 wallet credits once they complete their first logistics shift!',
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Share Code'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Account'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 100.0),
          children: [
            // Profile Header Panel
            GlassCard(
              blur: 10,
              opacity: isDark ? 0.2 : 0.04,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundImage: NetworkImage(
                      user?.avatarUrl ?? 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=200',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'User Profile',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?.phone ?? '+1 (555) 000-0000',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        if (user?.isEnterprise ?? false) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.successColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              user?.companyName ?? 'Enterprise Partner',
                              style: const TextStyle(color: AppTheme.successColor, fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 70,
                    height: 70,
                    child: PremiumLottieWidget(
                      lottieUrl: 'https://assets5.lottiefiles.com/packages/lf20_mbye4mxo.json', // Security/shield concentric pulse
                      fallback: const ProfilePremiumIllustration(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Settings Categories
            const Text('General Settings', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            // Edit Profile / Business Settings
            _buildSettingTile(
              Icons.business,
              'GST & Business Profile',
              'Configure business invoices and GSTIN',
              () => _showGstDetailsDialog(context, ref, user),
            ),
            
            // Dark Mode toggle
            ListTile(
              leading: Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: AppTheme.primaryColor),
              title: const Text('Dark Theme Mode', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              subtitle: const Text('Toggle between day and night styles', style: TextStyle(fontSize: 11)),
              trailing: Switch(
                value: isDark,
                activeColor: AppTheme.primaryColor,
                onChanged: (_) => ref.read(themeProvider.notifier).toggleTheme(),
              ),
            ),

            _buildSettingTile(
              Icons.share,
              'Refer & Earn',
              'Invite colleagues and earn moving credits',
              () => _showReferEarnDialog(context),
            ),

            const Divider(height: 32),
            const Text('Information & Legals', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            _buildSettingTile(
              Icons.support_agent,
              'Help & Direct Support',
              'Chat with customer support agents',
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Starting live support chat session...')),
                );
              },
            ),

            _buildSettingTile(
              Icons.privacy_tip_outlined,
              'Privacy Policy',
              'View terms of relocation insurance & policy documentation',
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Opening MoveX Relocation policy...')),
                );
              },
            ),

            // Logout Button
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.dangerColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) {
                  context.go('/welcome');
                }
              },
              icon: const Icon(Icons.logout),
              label: const Text('Log Out Account'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppTheme.primaryColor),
      title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
      trailing: const Icon(Icons.chevron_right, size: 18),
    );
  }
}
