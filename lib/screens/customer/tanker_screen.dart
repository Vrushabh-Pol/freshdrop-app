import 'package:material_ui/material_ui.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../widgets/call_screen.dart';
import '../../widgets/road_map_widget.dart';

/// Complete Water Tanker Booking & Exact Road Live Tracking Module (2000L – 12000L).
class TankerScreen extends StatefulWidget {
  final AppState state;
  const TankerScreen({super.key, required this.state});

  @override
  State<TankerScreen> createState() => _TankerScreenState();
}

class _TankerScreenState extends State<TankerScreen> {
  int _selectedTypeIdx = 0;
  String _purpose = 'drinking';
  String _tankType = 'underground';
  double _hoseMeters = 20;
  int _floor = 0;
  bool _urgent = false;
  String _slot = 'Morning 7-10 AM';
  String _pay = 'COD';

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final t = s.tankerTypes[_selectedTypeIdx];
    final est = t.estimateTotal(distanceKm: 6.2, hoseMeters: _hoseMeters.round(), urgent: _urgent);

    return Scaffold(
      appBar: AppBar(title: const Text('Water Tanker Facility 🚛')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
        children: [
          // Active Tanker Live Tracking with Exact OSRM Road Route
          if (s.tankerBookings.isNotEmpty) ...[
            const Text('Active Tanker Live Road Tracking', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: FDColors.navy)),
            const SizedBox(height: 8),
            Builder(builder: (_) {
              final b = s.tankerBookings.first;
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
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
                                Text('#${b.bookingNo} · ${b.tankerName}', style: const TextStyle(fontWeight: FontWeight.w800)),
                                Text('${b.driverName} (${b.vehicleNo}) · 🔒 Number hidden', style: const TextStyle(fontSize: 12, color: FDColors.muted)),
                              ],
                            ),
                          ),
                          statusPill(b.status),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ExactRoadMap(
                        from: b.driverLatLng,
                        to: b.destLatLng,
                        fromLabel: b.driverName,
                        toLabel: b.address,
                        isTanker: true,
                        height: 230,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: FDColors.green),
                              onPressed: () => s.calls.startCall(
                                targetName: '${b.driverName} (Tanker)',
                                referenceLabel: '#${b.bookingNo}',
                                kind: 'tanker',
                                targetRefId: b.id,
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
                                chatKey: 'tanker:${b.id}',
                                peerName: b.driverName,
                                myRole: 'customer',
                              ),
                              icon: const Icon(Icons.chat_rounded, size: 18),
                              label: const Text('Masked Chat'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Text('Tanker Delivery OTP: ${b.otp}  ·  Hose: ${b.hoseMeters}m  ·  ₹${b.total.toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: FDColors.navy)),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],

          const Text('Book a New Water Tanker', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: FDColors.navy)),
          const SizedBox(height: 10),
          SizedBox(
            height: 132,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: s.tankerTypes.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final tt = s.tankerTypes[i];
                final sel = i == _selectedTypeIdx;
                return InkWell(
                  onTap: () => setState(() => _selectedTypeIdx = i),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 172,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: sel ? FDColors.brandGrad : null,
                      color: sel ? null : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: sel ? FDColors.blue : FDColors.line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.local_shipping_rounded, color: sel ? FDColors.yellow : FDColors.blue, size: 26),
                        const SizedBox(height: 6),
                        Text('${tt.capacityLiters} L', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: sel ? Colors.white : FDColors.navy)),
                        Text(tt.category.toUpperCase(), style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: sel ? Colors.white70 : FDColors.muted)),
                        Text('From ₹${tt.basePrice.toStringAsFixed(0)}', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: sel ? FDColors.yellow : FDColors.green)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(t.description, style: const TextStyle(fontSize: 12.5, color: FDColors.muted)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _purpose,
                          decoration: const InputDecoration(labelText: 'Purpose'),
                          items: const [
                            DropdownMenuItem(value: 'drinking', child: Text('Drinking')),
                            DropdownMenuItem(value: 'society', child: Text('Society')),
                            DropdownMenuItem(value: 'domestic', child: Text('Domestic')),
                            DropdownMenuItem(value: 'event', child: Text('Event / Wedding')),
                            DropdownMenuItem(value: 'construction', child: Text('Construction')),
                          ],
                          onChanged: (v) => setState(() => _purpose = v ?? _purpose),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _tankType,
                          decoration: const InputDecoration(labelText: 'Tank Type'),
                          items: const [
                            DropdownMenuItem(value: 'underground', child: Text('Underground')),
                            DropdownMenuItem(value: 'overhead', child: Text('Overhead')),
                            DropdownMenuItem(value: 'both', child: Text('Both')),
                          ],
                          onChanged: (v) => setState(() => _tankType = v ?? _tankType),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Hose Pipe Length: ${_hoseMeters.round()}m (free up to ${t.hoseFreeMeters}m)', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  Slider(
                    value: _hoseMeters,
                    min: 10,
                    max: 100,
                    divisions: 9,
                    label: '${_hoseMeters.round()}m',
                    onChanged: (v) => setState(() => _hoseMeters = v),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _slot,
                          decoration: const InputDecoration(labelText: 'Time Slot'),
                          items: const [
                            DropdownMenuItem(value: 'Morning 7-10 AM', child: Text('Morning 7-10 AM')),
                            DropdownMenuItem(value: 'Afternoon 12-3 PM', child: Text('Afternoon 12-3 PM')),
                            DropdownMenuItem(value: 'Evening 5-8 PM', child: Text('Evening 5-8 PM')),
                          ],
                          onChanged: (v) => setState(() => _slot = v ?? _slot),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 110,
                        child: DropdownButtonFormField<int>(
                          initialValue: _floor,
                          decoration: const InputDecoration(labelText: 'Floor'),
                          items: List.generate(11, (i) => DropdownMenuItem(value: i, child: Text('Floor $i'))),
                          onChanged: (v) => setState(() => _floor = v ?? 0),
                        ),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Urgent Priority Dispatch (+₹${t.urgentFee.toStringAsFixed(0)})', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                    value: _urgent,
                    onChanged: (v) => setState(() => _urgent = v),
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: _pay,
                    decoration: const InputDecoration(labelText: 'Payment Method'),
                    items: const [
                      DropdownMenuItem(value: 'COD', child: Text('Cash on Delivery / UPI QR')),
                      DropdownMenuItem(value: 'WALLET', child: Text('Prepaid Wallet')),
                      DropdownMenuItem(value: 'POSTPAID', child: Text('Society Monthly Postpaid')),
                    ],
                    onChanged: (v) => setState(() => _pay = v ?? _pay),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: FDColors.navy, padding: const EdgeInsets.symmetric(vertical: 14)),
                    onPressed: () {
                      final b = s.bookTanker(
                        type: t,
                        purpose: _purpose,
                        tankType: _tankType,
                        floorLevel: _floor,
                        hoseMeters: _hoseMeters.round(),
                        urgent: _urgent,
                        date: 'Today',
                        slot: _urgent ? 'Express / Urgent' : _slot,
                        paymentMethod: _pay,
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Tanker #${b.bookingNo} booked! Delivery OTP: ${b.otp}')),
                      );
                    },
                    child: Text('Confirm Tanker · Est. ₹${est.toStringAsFixed(0)}'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
