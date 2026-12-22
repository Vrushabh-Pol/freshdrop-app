import 'package:material_ui/material_ui.dart';
import 'core/app_state.dart';
import 'core/theme.dart';
import 'screens/admin/admin_web_panel.dart';
import 'screens/customer/customer_shell.dart';
import 'screens/rider/rider_app.dart';
import 'screens/splash_screen.dart';
import 'widgets/call_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.loadPrefs();
  runApp(FreshDropApp(state: state));
}

class FreshDropApp extends StatelessWidget {
  final AppState state;
  const FreshDropApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final Widget home = switch (state.role) {
          AppRole.guest => SplashAndPortalScreen(state: state),
          AppRole.customer => CustomerShell(state: state),
          AppRole.rider => RiderAppScreen(state: state),
          AppRole.admin => AdminWebPanel(state: state),
        };

        return MaterialApp(
          title: 'FreshDrop',
          debugShowCheckedModeBanner: false,
          theme: FDTheme.light(),
          darkTheme: FDTheme.dark(),
          themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: Stack(
            children: [
              home,
              // Global privacy-masked ringing WebRTC incoming/active call overlay
              CallOverlay(calls: state.calls),
            ],
          ),
        );
      },
    );
  }
}
