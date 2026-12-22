import 'package:material_ui/material_ui.dart';

class FDColors {
  static const Color blue = Color(0xFF007FFD);
  static const Color sky = Color(0xFF06ABFF);
  static const Color navy = Color(0xFF002E6E);
  static const Color ink = Color(0xFF0A1638);
  static const Color muted = Color(0xFF5B6B8C);
  static const Color yellow = Color(0xFFFFD417);
  static const Color green = Color(0xFF27A95C);
  static const Color greenLight = Color(0xFF38C670);
  static const Color red = Color(0xFFF5333F);
  static const Color amber = Color(0xFFD97706);
  static const Color bg = Color(0xFFF4F8FD);
  static const Color soft = Color(0xFFF0F6FD);
  static const Color line = Color(0xFFE4EEF9);
  static const Color darkBg = Color(0xFF081020);
  static const Color darkCard = Color(0xFF101B33);
  static const Color darkSoft = Color(0xFF162542);
  static const Color darkLine = Color(0xFF1F3052);

  static const LinearGradient brandGrad = LinearGradient(
    colors: [sky, blue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient greenGrad = LinearGradient(
    colors: [greenLight, green],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class FDTheme {
  static ThemeData light() => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: FDColors.blue,
          brightness: Brightness.light,
        ).copyWith(primary: FDColors.blue, secondary: FDColors.sky, surface: Colors.white),
        scaffoldBackgroundColor: FDColors.bg,
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: FDColors.line),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: FDColors.navy,
          elevation: 0,
          scrolledUnderElevation: 0.5,
          titleTextStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: FDColors.navy,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: FDColors.soft,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: FDColors.line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: FDColors.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: FDColors.blue, width: 1.5),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: FDColors.blue,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
            textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
        ),
      );

  static ThemeData dark() => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: FDColors.blue,
          brightness: Brightness.dark,
        ).copyWith(primary: FDColors.sky, secondary: FDColors.blue, surface: FDColors.darkCard),
        scaffoldBackgroundColor: FDColors.darkBg,
        cardTheme: CardThemeData(
          color: FDColors.darkCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: FDColors.darkLine),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: FDColors.darkCard,
          foregroundColor: Color(0xFFEAF4FF),
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: FDColors.darkSoft,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: FDColors.darkLine),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: FDColors.darkLine),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: FDColors.blue,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
            textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
        ),
      );
}

Widget statusPill(String status) {
  Color bg = const Color(0xFFE8F2FF);
  Color fg = FDColors.blue;
  switch (status.toLowerCase()) {
    case 'delivered':
    case 'paid':
    case 'active':
    case 'online':
      bg = const Color(0xFFE6F7ED);
      fg = FDColors.green;
      break;
    case 'out_for_delivery':
    case 'arrived':
      bg = const Color(0xFFEFE9FF);
      fg = const Color(0xFF6D28D9);
      break;
    case 'confirmed':
    case 'assigned':
    case 'pending':
      bg = const Color(0xFFFFF5E0);
      fg = FDColors.amber;
      break;
    case 'cancelled':
    case 'rejected':
    case 'missed':
      bg = const Color(0xFFFFECEF);
      fg = FDColors.red;
      break;
  }
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
    child: Text(
      status.replaceAll('_', ' ').toUpperCase(),
      style: TextStyle(color: fg, fontSize: 10.5, fontWeight: FontWeight.w700),
    ),
  );
}
