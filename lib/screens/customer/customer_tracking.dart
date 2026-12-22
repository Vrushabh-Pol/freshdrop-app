import 'package:material_ui/material_ui.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../widgets/call_screen.dart';
import '../../widgets/road_map_widget.dart';

class CustomerTrackingScreen extends StatelessWidget {
  final AppState state;
  const CustomerTrackingScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state;
    final active = s.orders.isNotEmpty ? s.orders.first : null;
    final step = active == null
        ? 0
        : (active.status == 'delivered'
            ? 3
            : active.status == 'out_for_delivery'
                ? 2
                : active.status == 'confirmed'
                    ? 1
                    : 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Live Track, Wallet & Jars')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
        children: [
          if (active != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Order #${active.orderNo}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: FDColors.navy)),
                              Text('${active.riderName} (${active.riderVehicle}) · 🔒 Phone Hidden', style: const TextStyle(fontSize: 12, color: FDColors.muted)),
                            ],
                          ),
                        ),
                        statusPill(active.status),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // 4-stage progress bar
                    Row(
                      children: ['Placed', 'Confirmed', 'On Way', 'Delivered'].asMap().entries.map((e) {
                        final on = e.key <= step;
                        return Expanded(
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 13,
                                backgroundColor: on ? FDColors.green : FDColors.line,
                                child: Icon(Icons.check, size: 14, color: on ? Colors.white : FDColors.muted),
                              ),
                              const SizedBox(height: 4),
                              Text(e.value, style: TextStyle(fontSize: 10.5, fontWeight: on ? FontWeight.w700 : FontWeight.w500)),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    ExactRoadMap(
                      from: active.riderLatLng,
                      to: active.destLatLng,
                      fromLabel: active.riderName,
                      toLabel: active.address,
                      height: 250,
                      onDriverMoved: (ll) => active.riderLatLng = ll,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: FDColors.green),
                            onPressed: () => s.calls.startCall(
                              targetName: '${active.riderName} (Partner)',
                              referenceLabel: '#${active.orderNo}',
                              kind: 'order',
                              targetRefId: active.id,
                              callerRole: 'customer',
                            ),
                            icon: const Icon(Icons.call_rounded, size: 18),
                            label: const Text('In-App Call'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => showMaskedChatSheet(
                              context: context,
                              state: s,
                              chatKey: 'order:${active.id}',
                              peerName: active.riderName,
                              myRole: 'customer',
                            ),
                            icon: const Icon(Icons.chat_rounded, size: 18),
                            label: const Text('Masked Chat'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: FDColors.soft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Share 4-Digit Delivery OTP:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          Text(active.otp, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 4, color: FDColors.navy)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () async {
                          final picked = await showModalBottomSheet<String>(
                            context: context,
                            builder: (ctx) => Column(
                              mainAxisSize: MainAxisSize.min,
                              children: ['Morning 7-10 AM', 'Afternoon 12-3 PM', 'Evening 5-8 PM']
                                  .map((sl) => ListTile(title: Text(sl), onTap: () => Navigator.pop(ctx, sl)))
                                  .toList(),
                            ),
                          );
                          if (picked != null && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Rescheduled to $picked')));
                          }
                        },
                        icon: const Icon(Icons.schedule_rounded, size: 16),
                        label: const Text('Reschedule Slot'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Wallet Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(gradient: FDColors.brandGrad, borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Prepaid Digital Wallet', style: TextStyle(color: Colors.white70, fontSize: 13)),
                Text('₹${s.walletBalance.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [200, 500, 1000, 2000].map((amt) => ActionChip(
                        backgroundColor: Colors.white,
                        label: Text('+₹$amt', style: const TextStyle(color: FDColors.navy, fontWeight: FontWeight.w700)),
                        onPressed: () {
                          s.addWallet(amt.toDouble());
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added ₹$amt to wallet!')));
                        },
                      )).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Empty Jar Passbook Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 22,
                    backgroundColor: Color(0xFFE6F7ED),
                    child: Icon(Icons.recycling_rounded, color: FDColors.green),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Empty 20L Jar Passbook · ${s.jarsHeld} held', style: const TextStyle(fontWeight: FontWeight.w800)),
                        Text('Refundable deposit held: ₹${s.jarsHeld * 150}', style: const TextStyle(fontSize: 12, color: FDColors.muted)),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Empty jar pickup requested!'))),
                    child: const Text('Pickup'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text('Recent Orders', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: FDColors.navy)),
          const SizedBox(height: 8),
          ...s.orders.map((o) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text('#${o.orderNo} · ₹${o.total.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${o.itemsSummary}\n${o.date} · ${o.slot}'),
                  isThreeLine: true,
                  trailing: statusPill(o.status),
                ),
              )),
        ],
      ),
    );
  }
}
