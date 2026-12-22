import 'package:material_ui/material_ui.dart';
import '../../core/app_state.dart';
import 'customer_home.dart';
import 'customer_tracking.dart';
import 'customer_wellness.dart';
import 'tanker_screen.dart';

class CustomerShell extends StatefulWidget {
  final AppState state;
  const CustomerShell({super.key, required this.state});

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  int _idx = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final pages = [
      CustomerHomeScreen(
        state: s,
        onOpenTankers: () => setState(() => _idx = 1),
        onOpenTrack: () => setState(() => _idx = 2),
        onOpenWellness: () => setState(() => _idx = 3),
      ),
      TankerScreen(state: s),
      CustomerTrackingScreen(state: s),
      CustomerWellnessScreen(state: s),
    ];

    return Scaffold(
      body: IndexedStack(index: _idx, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: (i) => setState(() => _idx = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_rounded), label: s.tr('home')),
          NavigationDestination(icon: const Icon(Icons.local_shipping_rounded), label: s.tr('tankers')),
          NavigationDestination(icon: const Icon(Icons.route_rounded), label: s.tr('track')),
          NavigationDestination(icon: const Icon(Icons.water_drop_rounded), label: s.tr('wellness')),
        ],
      ),
    );
  }
}
