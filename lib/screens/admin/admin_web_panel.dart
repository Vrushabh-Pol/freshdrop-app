import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';
import '../../widgets/road_map_widget.dart';

/// Complete Responsive Admin Web Panel inside Flutter (Web, Desktop, Tablet & Mobile).
/// Includes KPIs, Charts, Live Fleet + Tanker Exact OSRM Road Route Map,
/// Orders & Tanker Dispatch, Stock/TDS Updater, and Masked Call Privacy Audit Log.
class AdminWebPanel extends StatefulWidget {
  final AppState state;
  const AdminWebPanel({super.key, required this.state});

  @override
  State<AdminWebPanel> createState() => _AdminWebPanelState();
}

class _AdminWebPanelState extends State<AdminWebPanel> {
  int _section = 0; // 0: Dashboard, 1: Fleet Road Map, 2: Orders & Tankers, 3: Inventory & TDS, 4: Call Audit

  static const _items = [
    (Icons.dashboard_rounded, 'Dashboard'),
    (Icons.route_rounded, 'Live Fleet Roads'),
    (Icons.local_shipping_rounded, 'Orders & Tankers'),
    (Icons.water_drop_rounded, 'Stock & TDS'),
    (Icons.verified_user_rounded, 'Call Privacy Log'),
  ];

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final wide = MediaQuery.of(context).size.width >= 900;

    final body = switch (_section) {
      0 => _buildDashboard(s),
      1 => _buildFleetMap(s),
      2 => _buildOrdersAndTankers(s),
      3 => _buildInventoryTds(s),
      _ => _buildCallAudit(s),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text('FreshDrop Admin · ${_items[_section].$2}'),
        actions: [
          IconButton(icon: Icon(s.darkMode ? Icons.light_mode : Icons.dark_mode), onPressed: s.toggleDark),
          IconButton(icon: const Icon(Icons.logout_rounded), onPressed: s.logout),
        ],
      ),
      drawer: wide
          ? null
          : Drawer(
              child: SafeArea(
                child: _sidebarContent(),
              ),
            ),
      body: Row(
        children: [
          if (wide)
            Container(
              width: 240,
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                border: const Border(right: BorderSide(color: FDColors.line)),
              ),
              child: _sidebarContent(),
            ),
          Expanded(child: body),
        ],
      ),
    );
  }

  Widget _sidebarContent() => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Image.asset('assets/img/logo.png', width: 34, height: 34),
                const SizedBox(width: 10),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('FreshDrop', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: FDColors.navy)),
                    Text('Admin Web Panel', style: TextStyle(fontSize: 11, color: FDColors.blue, fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 8),
          ..._items.asMap().entries.map((e) {
            final on = e.key == _section;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                selected: on,
                selectedTileColor: FDColors.blue,
                selectedColor: Colors.white,
                leading: Icon(e.value.$1),
                title: Text(e.value.$2, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                onTap: () {
                  setState(() => _section = e.key);
                  if (Navigator.canPop(context) && MediaQuery.of(context).size.width < 900) {
                    Navigator.pop(context);
                  }
                },
              ),
            );
          }),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.all(14),
            child: Text(
              'Free APK / iOS CI included:\n.github/workflows/build_flutter.yml',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: FDColors.muted),
            ),
          ),
        ],
      );

  Widget _buildDashboard(AppState s) {
    final jarRev = s.orders.fold(0.0, (a, b) => a + b.total);
    final tankerRev = s.tankerBookings.fold(0.0, (a, b) => a + b.total);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _kpiCard('Total Revenue', '₹${(jarRev + tankerRev).toStringAsFixed(0)}', 'Jars + Tankers', FDColors.blue, primary: true),
            _kpiCard('Jar Orders', '${s.orders.length}', 'Active today', FDColors.green),
            _kpiCard('Tanker Bookings', '${s.tankerBookings.length}', '2K–12K Liters', FDColors.amber),
            _kpiCard('RO Plant TDS', '${s.tdsValue} ppm', 'Lab certified', FDColors.navy),
            _kpiCard('Masked Calls', '${s.callAuditLogs.length}', '0 numbers exposed', FDColors.green),
          ],
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Revenue Overview (This Week vs Last Week)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: FDColors.navy)),
                const SizedBox(height: 16),
                SizedBox(
                  height: 220,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: true),
                      titlesData: const FlTitlesData(
                        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: const [FlSpot(0, 3200), FlSpot(1, 4100), FlSpot(2, 3900), FlSpot(3, 5200), FlSpot(4, 6100), FlSpot(5, 5800), FlSpot(6, 7400)],
                          isCurved: true,
                          color: FDColors.blue,
                          barWidth: 3.5,
                          belowBarData: BarAreaData(show: true, color: FDColors.blue.withValues(alpha: 0.14)),
                        ),
                        LineChartBarData(
                          spots: const [FlSpot(0, 2600), FlSpot(1, 3100), FlSpot(2, 3500), FlSpot(3, 4000), FlSpot(4, 4600), FlSpot(5, 4200), FlSpot(6, 5100)],
                          isCurved: true,
                          color: Colors.grey,
                          barWidth: 2,
                          dashArray: [6, 4],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Live Active Delivery — Exact Road Route Preview', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: FDColors.navy)),
                const SizedBox(height: 10),
                if (s.orders.isNotEmpty)
                  ExactRoadMap(
                    from: s.orders.first.riderLatLng,
                    to: s.orders.first.destLatLng,
                    fromLabel: s.orders.first.riderName,
                    toLabel: s.orders.first.customerName,
                    height: 290,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFleetMap(AppState s) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('Exact Road Routes for Active Riders & Tankers (OSRM / OpenStreetMap)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: FDColors.navy)),
        const SizedBox(height: 12),
        if (s.orders.isNotEmpty)
          Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('🛵 Jar Order #${s.orders.first.orderNo} · ${s.orders.first.riderName} → ${s.orders.first.customerName}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  ExactRoadMap(
                    from: s.orders.first.riderLatLng,
                    to: s.orders.first.destLatLng,
                    fromLabel: s.orders.first.riderName,
                    toLabel: s.orders.first.customerName,
                    height: 300,
                  ),
                ],
              ),
            ),
          ),
        if (s.tankerBookings.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('🚛 Tanker #${s.tankerBookings.first.bookingNo} (${s.tankerBookings.first.capacityLiters}L) · ${s.tankerBookings.first.driverName} → ${s.tankerBookings.first.customerName}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  ExactRoadMap(
                    from: s.tankerBookings.first.driverLatLng,
                    to: s.tankerBookings.first.destLatLng,
                    fromLabel: s.tankerBookings.first.driverName,
                    toLabel: s.tankerBookings.first.customerName,
                    isTanker: true,
                    height: 300,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildOrdersAndTankers(AppState s) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('Jar & Bottle Orders', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: FDColors.navy)),
        const SizedBox(height: 8),
        ...s.orders.map((o) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text('#${o.orderNo} · ${o.customerName} · ₹${o.total.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${o.itemsSummary}\nRider: ${o.riderName} · Slot: ${o.slot}'),
                isThreeLine: true,
                trailing: statusPill(o.status),
              ),
            )),
        const SizedBox(height: 16),
        const Text('Water Tanker Bookings (2K – 12K L)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: FDColors.navy)),
        const SizedBox(height: 8),
        ...s.tankerBookings.map((b) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const CircleAvatar(backgroundColor: Color(0xFFFFF5E0), child: Icon(Icons.local_shipping_rounded, color: FDColors.amber)),
                title: Text('#${b.bookingNo} · ${b.tankerName} · ₹${b.total.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${b.customerName} · ${b.purpose} · Hose ${b.hoseMeters}m\nDriver: ${b.driverName} (${b.vehicleNo})'),
                isThreeLine: true,
                trailing: statusPill(b.status),
              ),
            )),
      ],
    );
  }

  Widget _buildInventoryTds(AppState s) {
    final tdsCtrl = TextEditingController(text: '${s.tdsValue}');
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: tdsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Daily RO Water TDS Reading (ppm)'),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    final v = int.tryParse(tdsCtrl.text.trim());
                    if (v != null && v > 0) {
                      s.updateTds(v);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Published TDS $v ppm to Customer App!')));
                    }
                  },
                  child: const Text('Update TDS'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (s.firebase.ready)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.cloud_upload_rounded, color: FDColors.blue),
              title: const Text('Seed Initial Firestore Catalog', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Populates products, 2K–12K L tankers & TDS settings into Cloud Firestore'),
              trailing: ElevatedButton(
                onPressed: () async {
                  await s.firebase.seedInitialCatalog();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Firestore catalog seeded!')),
                  );
                },
                child: const Text('Seed DB'),
              ),
            ),
          ),
        ...s.products.map((p) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Image.asset(p.assetImg, width: 42, height: 42),
                title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${p.waterType} · Price ₹${p.price.toStringAsFixed(0)}'),
                trailing: Text('${p.stock} in stock', style: const TextStyle(fontWeight: FontWeight.w800, color: FDColors.green)),
              ),
            )),
      ],
    );
  }

  Widget _buildCallAudit(AppState s) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFFE6F7ED), borderRadius: BorderRadius.circular(14)),
          child: const Text(
            '✅ Privacy Shield Active: Customers and Delivery Boys communicate exclusively via WebRTC In-App Calling & Masked Chat. Real phone numbers are hidden from both apps and visible only to Super Admin.',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: FDColors.navy),
          ),
        ),
        const SizedBox(height: 14),
        ...s.callAuditLogs.map((log) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.phone_locked_rounded, color: FDColors.blue),
                title: Text(log, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            )),
      ],
    );
  }

  Widget _kpiCard(String label, String val, String sub, Color color, {bool primary = false}) => Container(
        width: 195,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: primary ? FDColors.brandGrad : null,
          color: primary ? null : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
          border: primary ? null : Border.all(color: FDColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: primary ? Colors.white70 : FDColors.muted)),
            const SizedBox(height: 6),
            Text(val, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: primary ? Colors.white : color)),
            Text(sub, style: TextStyle(fontSize: 11.5, color: primary ? Colors.white70 : FDColors.muted)),
          ],
        ),
      );
}
