import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../core/app_state.dart';
import '../core/theme.dart';

class SplashAndPortalScreen extends StatefulWidget {
  final AppState state;
  const SplashAndPortalScreen({super.key, required this.state});

  @override
  State<SplashAndPortalScreen> createState() => _SplashAndPortalScreenState();
}

class _SplashAndPortalScreenState extends State<SplashAndPortalScreen>
    with SingleTickerProviderStateMixin {
  bool _showSplash = true;
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  )..repeat(reverse: true);

  Timer? _splashTimer;

  @override
  void initState() {
    super.initState();
    _splashTimer = Timer(const Duration(milliseconds: 1900), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  void _openFirebaseAuthDialog() {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    bool isRegister = false;
    bool busy = false;
    String? err;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(isRegister ? 'Create FreshDrop Account' : 'Firebase Sign In'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!widget.state.firebase.ready)
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF5E0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Firebase config not added yet — run `flutterfire configure` to enable live Cloud Firestore & Auth. You can launch any role in Demo Mode right now!',
                      style: TextStyle(fontSize: 12, color: FDColors.amber),
                    ),
                  ),
                if (isRegister) ...[
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
                  const SizedBox(height: 10),
                  TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone (kept private in users_private)')),
                  const SizedBox(height: 10),
                ],
                TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email')),
                const SizedBox(height: 10),
                TextField(controller: passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
                if (err != null) ...[
                  const SizedBox(height: 8),
                  Text(err!, style: const TextStyle(color: FDColors.red, fontSize: 12)),
                ],
                TextButton(
                  onPressed: () => setS(() { isRegister = !isRegister; err = null; }),
                  child: Text(isRegister ? 'Already have an account? Sign In' : 'New customer? Create account'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
            if (widget.state.firebase.ready)
              ElevatedButton(
                onPressed: busy
                    ? null
                    : () async {
                        setS(() { busy = true; err = null; });
                        try {
                          if (isRegister) {
                            await widget.state.firebase.registerCustomer(
                              name: nameCtrl.text,
                              email: emailCtrl.text,
                              password: passCtrl.text,
                              phone: phoneCtrl.text,
                            );
                            widget.state.userName = nameCtrl.text.trim();
                            widget.state.loginAs(AppRole.customer);
                          } else {
                            final cred = await widget.state.firebase.signInEmail(emailCtrl.text, passCtrl.text);
                            final role = await widget.state.firebase.fetchUserRole(cred.user!.uid);
                            final mapped = role == 'admin' || role == 'super_admin' || role == 'dispatch'
                                ? AppRole.admin
                                : role == 'rider'
                                    ? AppRole.rider
                                    : AppRole.customer;
                            widget.state.loginAs(mapped);
                          }
                          if (ctx.mounted) Navigator.pop(ctx);
                        } catch (e) {
                          setS(() { err = e.toString(); busy = false; });
                        }
                      },
                child: Text(busy ? 'Please wait...' : (isRegister ? 'Register' : 'Sign In')),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.white, Color(0xFFD9EFFF)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Image.asset('assets/img/wave.png', fit: BoxFit.cover, height: 170),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ScaleTransition(
                      scale: Tween<double>(begin: 0.94, end: 1.08).animate(
                        CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
                      ),
                      child: Image.asset('assets/img/logo.png', width: 96, height: 96),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'FreshDrop',
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        color: FDColors.navy,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Pure Water, Healthy Life',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: FDColors.blue,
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

    final isWide = MediaQuery.of(context).size.width > 720;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFE6F4FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isWide ? 820 : 440),
                child: Column(
                  children: [
                    Image.asset('assets/img/logo.png', width: 68, height: 68),
                    const SizedBox(height: 10),
                    const Text(
                      'FreshDrop Suite',
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: FDColors.navy),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.state.tr('pure_water')} · Jars, Bottles & Water Tankers',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14.5, color: FDColors.blue, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: FDColors.line),
                      ),
                      child: const Text(
                        '🔒 Masked In-App Calling · 🛣 Exact OSRM Road Routes',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: FDColors.navy),
                      ),
                    ),
                    const SizedBox(height: 26),
                    Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      alignment: WrapAlignment.center,
                      children: [
                        _RoleCard(
                          title: 'Customer App',
                          subtitle: 'Order 20L Jars, Bottles, Water Tankers, Hydration, Live Road Track & Masked Call',
                          icon: Icons.water_drop_rounded,
                          color: FDColors.blue,
                          width: isWide ? 250 : double.infinity,
                          onTap: () => widget.state.loginAs(AppRole.customer),
                        ),
                        _RoleCard(
                          title: 'Delivery Partner',
                          subtitle: 'Jar & Tanker Jobs, Exact Road Map, Privacy-Masked Call/Chat, OTP & EOD Cash',
                          icon: Icons.delivery_dining_rounded,
                          color: FDColors.green,
                          width: isWide ? 250 : double.infinity,
                          onTap: () => widget.state.loginAs(AppRole.rider),
                        ),
                        _RoleCard(
                          title: 'Admin Web Panel',
                          subtitle: 'KPIs, Charts, Live Road Fleet Map, Tanker Dispatch, Stock, TDS & Call Audit',
                          icon: Icons.dashboard_rounded,
                          color: FDColors.navy,
                          width: isWide ? 250 : double.infinity,
                          onTap: () => widget.state.loginAs(AppRole.admin),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    TextButton.icon(
                      onPressed: _openFirebaseAuthDialog,
                      icon: Icon(
                        widget.state.firebase.ready ? Icons.cloud_done_rounded : Icons.local_fire_department_rounded,
                        size: 18,
                      ),
                      label: Text(
                        widget.state.firebase.ready
                            ? 'Firebase Connected · Sign In / Register'
                            : 'Firebase Ready (Demo Mode) · Tap for Auth / Setup Info',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final double width;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.width,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: FDColors.line),
              boxShadow: [
                BoxShadow(color: FDColors.blue.withValues(alpha: 0.08), blurRadius: 18, offset: const Offset(0, 6)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
                const SizedBox(height: 14),
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: FDColors.navy)),
                const SizedBox(height: 6),
                Text(subtitle, style: const TextStyle(fontSize: 12.5, color: FDColors.muted, height: 1.4)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text('Launch', style: TextStyle(fontWeight: FontWeight.w700, color: color, fontSize: 13.5)),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded, size: 16, color: color),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
