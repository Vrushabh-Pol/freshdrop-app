import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';

/// Extra Customer App Features:
/// Daily Hydration Tracker, TDS Quality Trend Chart, Scratch Card Rewards,
/// EN/HI/MR Language Switcher, Dark Mode & Incoming Masked Call Test.
class CustomerWellnessScreen extends StatelessWidget {
  final AppState state;
  const CustomerWellnessScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state;
    final pct = (s.dailyHydrationMl / s.hydrationGoalMl).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(title: const Text('Hydration, Lab & Rewards')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
        children: [
          // Daily Hydration Tracker
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 82,
                        height: 82,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: pct,
                              strokeWidth: 9,
                              backgroundColor: FDColors.soft,
                              color: FDColors.blue,
                            ),
                            Center(
                              child: Text('${(pct * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: FDColors.navy)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Daily Hydration Tracker 💧', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: FDColors.navy)),
                            const SizedBox(height: 4),
                            Text('${s.dailyHydrationMl} / ${s.hydrationGoalMl} ml today', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: FDColors.blue)),
                            const Text('Stay refreshed with pure RO water', style: TextStyle(fontSize: 11.5, color: FDColors.muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [250, 500, 1000].map((ml) => ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: FDColors.soft,
                            foregroundColor: FDColors.navy,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          ),
                          onPressed: () => s.addHydration(ml),
                          child: Text('+$ml ml'),
                        )).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // TDS Water Quality Lab Trend Chart
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('7-Day RO Water TDS Trend', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: FDColors.navy)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFFE6F7ED), borderRadius: BorderRadius.circular(999)),
                        child: Text('Now: ${s.tdsValue} ppm', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: FDColors.green)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 160,
                    child: LineChart(
                      LineChartData(
                        minY: 70,
                        maxY: 120,
                        gridData: const FlGridData(show: true),
                        titlesData: const FlTitlesData(
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: s.tdsHistory.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.toDouble())).toList(),
                            isCurved: true,
                            color: FDColors.blue,
                            barWidth: 3.5,
                            belowBarData: BarAreaData(show: true, color: FDColors.blue.withValues(alpha: 0.14)),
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

          // Scratch Card Rewards
          const Text('Loyalty Scratch Cards 🎁', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: FDColors.navy)),
          const SizedBox(height: 8),
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: s.rewards.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final r = s.rewards[i];
                return InkWell(
                  onTap: r.scratched
                      ? null
                      : () {
                          s.scratchReward(r.id);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('🎉 You won ${r.label} Added to wallet.')));
                        },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    width: 185,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: r.scratched
                          ? const LinearGradient(colors: [Color(0xFFE6F7ED), Color(0xFFD0F0DE)])
                          : const LinearGradient(colors: [Color(0xFFFFD417), Color(0xFFFFA800)]),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(r.scratched ? Icons.celebration_rounded : Icons.card_giftcard_rounded, color: FDColors.ink, size: 28),
                        const SizedBox(height: 6),
                        Text(
                          r.scratched ? r.label : 'Tap to Scratch!',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: FDColors.ink),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Language, Dark Mode & Masked Call Ring Demo
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.ring_volume_rounded, color: FDColors.green),
                  title: const Text('Test Incoming Masked Call (Ring)'),
                  subtitle: const Text('Preview ringing WebRTC call UI (no number shown)'),
                  trailing: const Icon(Icons.play_arrow_rounded),
                  onTap: () => s.calls.triggerDemoIncomingCall(
                    fromName: 'Rohit Kumar (Partner)',
                    refLabel: '#ORD12446',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.translate_rounded, color: FDColors.blue),
                  title: const Text('App Language'),
                  trailing: DropdownButton<String>(
                    value: s.lang,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 'en', child: Text('English')),
                      DropdownMenuItem(value: 'hi', child: Text('हिंदी')),
                      DropdownMenuItem(value: 'mr', child: Text('मराठी')),
                    ],
                    onChanged: (v) { if (v != null) s.setLang(v); },
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_rounded),
                  title: const Text('Dark Mode'),
                  value: s.darkMode,
                  onChanged: (_) => s.toggleDark(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
