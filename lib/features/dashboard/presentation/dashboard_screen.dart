import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/presentation/auth_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final user = authState is AuthAuthenticated ? authState.user : null;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: cs.primary, width: 2),
              ),
              child: Center(
                child: Text('N',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: cs.primary,
                    )),
              ),
            ),
            const SizedBox(width: 10),
            Text('NEXORA',
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1.5, color: cs.onSurface)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Logout',
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
        elevation: 0,
        backgroundColor: cs.surface,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hey, ${user?.fullName.split(' ').first ?? 'there'} 👋',
              style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text('Your ring is not paired yet.', style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
            const SizedBox(height: 32),

            // AI Assistant button
            FilledButton.icon(
              onPressed: () => context.push('/assistant'),
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text('Ask NEXORA AI'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 20),

            // Ring status card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cs.primaryContainer.withValues(alpha:0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cs.primary.withValues(alpha:0.2)),
              ),
              child: Column(
                children: [
                  Icon(Icons.bluetooth_searching_rounded, size: 48, color: cs.primary),
                  const SizedBox(height: 12),
                  Text('No Ring Connected',
                      style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text('Tap below to scan for your NEXORA ring',
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/ring'),
                    icon: const Icon(Icons.search),
                    label: const Text('Scan for Ring'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(180, 44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
