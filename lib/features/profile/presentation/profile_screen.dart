import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:venuemate_app/core/repositories/auth_repository.dart';
import 'package:venuemate_app/core/providers/navigation_provider.dart';
import 'package:venuemate_app/features/auth/providers/auth_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authRepositoryProvider).currentUser;
    const primaryColor = Color(0xFF064E3B);
    
    if (user == null) {
      return Center(
        child: PlatformElevatedButton(
          onPressed: () => context.push('/login'),
          child: const Text('Please Login'),
        ),
      );
    }

    return PlatformScaffold(
      appBar: PlatformAppBar(
        title: Text(
          'My Sanctuary',
          style: GoogleFonts.bodoniModa(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 50,
              backgroundColor: primaryColor.withOpacity(0.1),
              child: const Icon(Icons.person_outline_rounded, size: 50, color: primaryColor),
            ),
            const SizedBox(height: 24),
            Text(
              user.email ?? 'Elite Guest',
              style: GoogleFonts.bodoniModa(fontSize: 22, fontWeight: FontWeight.bold, color: primaryColor),
            ),
            const SizedBox(height: 48),
            _buildActionItem(
              context,
              icon: Icons.history,
              title: 'My Bookings',
              onTap: () => ref.read(mainTabIndexProvider.notifier).setIndex(2),
            ),
            _buildActionItem(
              context,
              icon: Icons.notifications_none,
              title: 'Notifications',
              onTap: () {},
            ),
            _buildActionItem(
              context,
              icon: Icons.security,
              title: 'Account Security',
              onTap: () {},
            ),
            const SizedBox(height: 64),
            SizedBox(
              width: double.infinity,
              child: PlatformElevatedButton(
                onPressed: () async {
                  await ref.read(authControllerProvider.notifier).logout();
                  if (context.mounted) context.go('/');
                },
                material: (_, __) => MaterialElevatedButtonData(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[50],
                    foregroundColor: Colors.red,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                cupertino: (_, __) => CupertinoElevatedButtonData(
                  color: CupertinoColors.systemRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(icon, color: Colors.grey[400]),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.jost(fontWeight: FontWeight.w500),
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.grey[300]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
