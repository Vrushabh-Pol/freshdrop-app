import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../widgets/call_screen.dart';
import '../../widgets/road_map_widget.dart';

/// Delivery Boy App (Jars + Water Tankers) with STRICT Phone Privacy Masking
/// and EXACT OSRM Road Route Navigation!
class RiderAppScreen extends StatefulWidget {
  final AppState state;
  const RiderAppScreen({super.key, required this.state});

  @override
  State<RiderAppScreen> createState() => _RiderAppScreenState();
}

class _RiderAppScreenState extends State<RiderAppScreen> {
  int _tab = 0; // 0: Jar Orders, 1: Tanker Jobs, 2: EOD & Profile

  void _completeOrderDialog(OrderRecord o) {
    final otpCtrl = TextEditingController();
    int empties = o.expectedEmpties;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text('Complete #${o.orderNo}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: otpCtrl,
                maxLength: 4,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Customer 4-Digit OTP (demo: ${o.otp})',
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Empty Jars Collected:', style: TextStyle(fontWeight: FontWeight.w600)),
                  Row(
                    children: [
                      IconButton(onPressed: () => setS(() => empties = (empties - 1).clamp(0, 20)), icon: const Icon(Icons.remove_circle_outline)),
                      Text('$empties', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      IconButton(onPressed: () => setS(() => empties++), icon: const Icon(Icons.add_circle_outline, color: FDColors.green)),
                    ],
                  ),
                ],
              ),
              if (o.due > 0)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: const Color(0xFFFFF5E0), borderRadius: BorderRadius.circular(10)),
                  child: Text('Collect COD / UPI: ₹${o.due.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700, color: FDColors.amber)),
                ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: FDColors.green),
              onPressed: () {
                if (otpCtrl.text.trim() != o.otp) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Incorrect 4-digit OTP!')));
                  return;
                }
                setState(() {
                  o.status = 'delivered';
                  o.emptiesCollected = empties;
                  widget.state.riderEmptiesCollected += empties;
                  if (o.due > 0) widget.state.riderCodInHand += o.due;
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order #${o.orderNo} delivered!')));
              },
              child: const Text('Verify & Complete'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Partner'),
        actions: [
          Row(
            children: [
              Text(s.riderOnline ? 'Online' : 'Off', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: s.riderOnline ? FDColors.green : FDColors.muted)),
              Switch(
                value: s.riderOnline,
                activeThumbColor: FDColors.green,
                onChanged: (v) => setState(() => s.riderOnline = v),
              ),
            ],
          ),
          IconButton(icon: const Icon(Icons.logout_rounded), onPressed: s.logout),
        ],
      ),
      body: _tab == 0
          ? _buildOrders(s)
          : _tab == 1
              ? _buildTankers(s)
              : _buildProfile(s),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.list_alt_rounded), label: 'Jar Orders'),
          NavigationDestination(icon: Icon(Icons.local_shipping_rounded), label: 'Tankers'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Handover'),
        ],
      ),
    );
  }

  Widget _buildOrders(AppState s) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // KPI row
        Row(
          children: [
            _kpi('Pending', '${s.orders.where((o) => o.status != 'delivered').length}', FDColors.blue),
            const SizedBox(width: 8),
            _kpi('Empties', '${s.riderEmptiesCollected}', FDColors.green),
            const SizedBox(width: 8),
            _kpi('COD Cash', '₹${s.riderCodInHand.toStringAsFixed(0)}', FDColors.amber),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: const Color(0xFFE8F2FF), borderRadius: BorderRadius.circular(12)),
          child: const Row(
            children: [
              Icon(Icons.verified_user_rounded, size: 16, color: FDColors.blue),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Privacy Active: Customer mobile numbers are hidden. Use In-App Call or Masked Chat.',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: FDColors.navy),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...s.orders.map((o) => Card(
              margin: const EdgeInsets.only(bottom: 14),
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
                              Text('#${o.orderNo} · ${o.customerName}${o.isExpress ? ' ⚡' : ''}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                              Text('${o.address}\n🔒 Number masked · ${o.slot}', style: const TextStyle(fontSize: 12, color: FDColors.muted)),
                            ],
                          ),
                        ),
                        statusPill(o.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('${o.itemsSummary}  ·  Expect ${o.expectedEmpties} empty  ·  Due: ₹${o.due.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                    const SizedBox(height: 10),
                    if (o.status != 'delivered') ...[
                      ExactRoadMap(
                        from: o.riderLatLng,
                        to: o.destLatLng,
                        fromLabel: 'You (Live GPS)',
                        toLabel: o.customerName,
                        height: 220,
                        onDriverMoved: (ll) => o.riderLatLng = ll,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: FDColors.green, padding: const EdgeInsets.symmetric(vertical: 10)),
                              onPressed: () => s.calls.startCall(
                                targetName: '${o.customerName} (Customer)',
                                referenceLabel: '#${o.orderNo}',
                                kind: 'order',
                                targetRefId: o.id,
                                callerRole: 'rider',
                              ),
                              icon: const Icon(Icons.call_rounded, size: 17),
                              label: const Text('In-App Call', style: TextStyle(fontSize: 12.5)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => showMaskedChatSheet(
                                context: context,
                                state: s,
                                chatKey: 'order:${o.id}',
                                peerName: o.customerName,
                                myRole: 'rider',
                              ),
                              icon: const Icon(Icons.chat_rounded, size: 17),
                              label: const Text('Chat', style: TextStyle(fontSize: 12.5)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            tooltip: 'External Road Navigation',
                            onPressed: () => launchUrl(
                              Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${o.destLatLng.latitude},${o.destLatLng.longitude}'),
                              mode: LaunchMode.externalApplication,
                            ),
                            icon: const Icon(Icons.directions_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: FDColors.navy),
                          onPressed: () => _completeOrderDialog(o),
                          child: const Text('Enter OTP & Complete Delivery'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildTankers(AppState s) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: s.tankerBookings.map((b) => Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('#${b.bookingNo} · ${b.tankerName}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                      statusPill(b.status),
                    ],
                  ),
                  Text('${b.customerName} · ${b.address}\nHose: ${b.hoseMeters}m · Tank: ${b.tankType} · Floor ${b.floorLevel}',
                      style: const TextStyle(fontSize: 12.5, color: FDColors.muted)),
                  const SizedBox(height: 10),
                  ExactRoadMap(
                    from: b.driverLatLng,
                    to: b.destLatLng,
                    fromLabel: 'Tanker Truck',
                    toLabel: b.customerName,
                    isTanker: true,
                    height: 220,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: FDColors.green),
                          onPressed: () => s.calls.startCall(
                            targetName: '${b.customerName} (Customer)',
                            referenceLabel: '#${b.bookingNo}',
                            kind: 'tanker',
                            targetRefId: b.id,
                            callerRole: 'rider',
                          ),
                          icon: const Icon(Icons.call_rounded, size: 17),
                          label: const Text('Call Customer (Masked)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        onPressed: () => showMaskedChatSheet(
                          context: context,
                          state: s,
                          chatKey: 'tanker:${b.id}',
                          peerName: b.customerName,
                          myRole: 'rider',
                        ),
                        icon: const Icon(Icons.chat_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )).toList(),
    );
  }

  Widget _buildProfile(AppState s) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const CircleAvatar(radius: 26, backgroundImage: AssetImage('assets/img/rider-face.png')),
            title: const Text('Rohit Kumar', style: TextStyle(fontWeight: FontWeight.w800)),
            subtitle: const Text('MH12AB1234 · Shivajinagar Zone'),
            trailing: Chip(
              label: Text(s.riderPunchedIn ? 'Punched In' : 'Off Duty', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('End-of-Day Handover Summary', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                const SizedBox(height: 8),
                Text('COD Cash to Deposit: ₹${s.riderCodInHand.toStringAsFixed(0)}', style: const TextStyle(fontSize: 14)),
                Text('Empty Jars to Return to Plant: ${s.riderEmptiesCollected}', style: const TextStyle(fontSize: 14)),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Handover request sent to Admin!'))),
                  child: const Text('Submit EOD Handover to Admin'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: FDColors.red),
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('🆘 SOS Alert & live GPS sent to Admin!'))),
          icon: const Icon(Icons.sos_rounded),
          label: const Text('Emergency SOS / Alert Admin'),
        ),
      ],
    );
  }

  Widget _kpi(String lbl, String val, Color c) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.withValues(alpha: 0.2)),
          ),
          child: Column(
            children: [
              Text(val, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: c)),
              Text(lbl, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
}
