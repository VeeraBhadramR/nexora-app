import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ring_provider.dart';

class RingScreen extends ConsumerWidget {
  const RingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final state = ref.watch(ringProvider);
    final notifier = ref.read(ringProvider.notifier);

    ref.listen<RingState>(ringProvider, (_, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!), backgroundColor: cs.error),
        );
      }
    });

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        title: Text('NEXORA Ring',
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 0.5)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Connection status card
            _StatusCard(state: state, cs: cs, tt: tt, notifier: notifier),
            const SizedBox(height: 24),

            // Gesture log
            if (state.status == RingStatus.connected) ...[
              _GestureCard(state: state, cs: cs, tt: tt),
              const SizedBox(height: 24),
            ],

            // Scan results
            if (state.status == RingStatus.scanning ||
                state.scanResults.isNotEmpty) ...[
              Row(
                children: [
                  Text('Nearby Devices',
                      style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(width: 8),
                  if (state.status == RingStatus.scanning)
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: cs.primary),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: state.scanResults.isEmpty
                    ? Center(
                        child: Text('Scanning…',
                            style: tt.bodyMedium
                                ?.copyWith(color: cs.onSurfaceVariant)),
                      )
                    : ListView.separated(
                        itemCount: state.scanResults.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final r = state.scanResults[i];
                          return _DeviceTile(
                            result: r,
                            cs: cs,
                            tt: tt,
                            onConnect: () => notifier.connect(r.device),
                            isConnecting:
                                state.status == RingStatus.connecting,
                          );
                        },
                      ),
              ),
            ] else if (state.status == RingStatus.connected)
              const Spacer(),

            // Scan / disconnect button
            const SizedBox(height: 12),
            if (state.status == RingStatus.connected)
              OutlinedButton.icon(
                onPressed: notifier.disconnect,
                icon: const Icon(Icons.bluetooth_disabled_rounded),
                label: const Text('Disconnect Ring'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  foregroundColor: cs.error,
                  side: BorderSide(color: cs.error.withValues(alpha: 0.5)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              )
            else
              FilledButton.icon(
                onPressed: state.status == RingStatus.scanning
                    ? notifier.stopScan
                    : state.status == RingStatus.connecting
                        ? null
                        : notifier.startScan,
                icon: Icon(state.status == RingStatus.scanning
                    ? Icons.stop_rounded
                    : Icons.search_rounded),
                label: Text(state.status == RingStatus.scanning
                    ? 'Stop Scan'
                    : state.status == RingStatus.connecting
                        ? 'Connecting…'
                        : 'Scan for Ring'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final RingState state;
  final ColorScheme cs;
  final TextTheme tt;
  final RingNotifier notifier;

  const _StatusCard(
      {required this.state,
      required this.cs,
      required this.tt,
      required this.notifier});

  @override
  Widget build(BuildContext context) {
    final isConnected = state.status == RingStatus.connected;
    final color = isConnected ? Colors.green.shade600 : cs.onSurfaceVariant;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isConnected
            ? Colors.green.shade50.withValues(alpha: 0.6)
            : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isConnected
              ? Colors.green.shade200
              : cs.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isConnected
                  ? Colors.green.shade100
                  : cs.surfaceContainerHighest,
            ),
            child: Icon(
              isConnected
                  ? Icons.bluetooth_connected_rounded
                  : Icons.bluetooth_searching_rounded,
              color: color,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isConnected
                      ? state.connectedDevice!.platformName
                      : 'No Ring Connected',
                  style: tt.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700, color: color),
                ),
                const SizedBox(height: 2),
                Text(
                  isConnected
                      ? 'Connected${state.batteryLevel != null ? ' · 🔋 ${state.batteryLevel}%' : ''}'
                      : 'Tap Scan to find your ring',
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GestureCard extends StatelessWidget {
  final RingState state;
  final ColorScheme cs;
  final TextTheme tt;

  const _GestureCard(
      {required this.state, required this.cs, required this.tt});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.touch_app_rounded, size: 18, color: cs.primary),
              const SizedBox(width: 8),
              Text('Gesture Events',
                  style: tt.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700, color: cs.primary)),
            ],
          ),
          const SizedBox(height: 12),
          state.lastGesture == null
              ? Text('Waiting for ring gesture…',
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant))
              : Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: cs.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(state.lastGesture!,
                          style: tt.bodyMedium?.copyWith(
                              color: cs.onPrimary,
                              fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(width: 10),
                    Text('detected', style: tt.bodySmall),
                  ],
                ),
          const SizedBox(height: 10),
          Text('Single Tap · Double Tap · Long Press · Triple Tap',
              style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  final ScanResult result;
  final ColorScheme cs;
  final TextTheme tt;
  final VoidCallback onConnect;
  final bool isConnecting;

  const _DeviceTile({
    required this.result,
    required this.cs,
    required this.tt,
    required this.onConnect,
    required this.isConnecting,
  });

  @override
  Widget build(BuildContext context) {
    final name = result.device.platformName;
    final rssi = result.rssi;
    final signal = rssi > -60
        ? Icons.signal_wifi_4_bar_rounded
        : rssi > -80
            ? Icons.network_wifi_2_bar_rounded
            : Icons.signal_wifi_0_bar_rounded;

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: cs.primaryContainer,
          child: Icon(Icons.ring_volume_rounded, color: cs.primary, size: 20),
        ),
        title: Text(name,
            style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Row(
          children: [
            Icon(signal, size: 14, color: cs.onSurfaceVariant),
            const SizedBox(width: 4),
            Text('$rssi dBm',
                style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant)),
          ],
        ),
        trailing: FilledButton.tonal(
          onPressed: isConnecting ? null : onConnect,
          style: FilledButton.styleFrom(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: Text(isConnecting ? '…' : 'Connect',
              style: const TextStyle(fontSize: 13)),
        ),
      ),
    );
  }
}
