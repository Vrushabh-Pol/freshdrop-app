import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/call_service.dart';
import '../services/firebase_service.dart';

enum AppRole { guest, customer, rider, admin }

class ProductItem {
  final int id;
  final String name;
  final String category;
  final String waterType;
  final bool isChilled;
  final double price;
  final double deposit;
  final bool isReturnable;
  final int stock;
  final int offerBuy;
  final int offerFree;
  final String assetImg;
  final String minerals;

  const ProductItem({
    required this.id,
    required this.name,
    required this.category,
    required this.waterType,
    required this.isChilled,
    required this.price,
    required this.deposit,
    required this.isReturnable,
    required this.stock,
    this.offerBuy = 0,
    this.offerFree = 0,
    required this.assetImg,
    required this.minerals,
  });
}

class CartEntry {
  final ProductItem product;
  int qty;
  bool newJar;
  CartEntry({required this.product, this.qty = 1, this.newJar = false});
}

class TankerType {
  final int id;
  final String name;
  final int capacityLiters;
  final String category;
  final double basePrice;
  final double pricePerKm;
  final int hoseFreeMeters;
  final double extraHosePer10m;
  final double urgentFee;
  final String description;

  const TankerType({
    required this.id,
    required this.name,
    required this.capacityLiters,
    required this.category,
    required this.basePrice,
    required this.pricePerKm,
    required this.hoseFreeMeters,
    required this.extraHosePer10m,
    required this.urgentFee,
    required this.description,
  });

  double estimateTotal({required double distanceKm, required int hoseMeters, required bool urgent}) {
    final distFee = distanceKm > 3 ? (distanceKm - 3) * pricePerKm : 0.0;
    final extraM = hoseMeters > hoseFreeMeters ? hoseMeters - hoseFreeMeters : 0;
    final hoseFee = (extraM / 10).ceil() * extraHosePer10m;
    return basePrice + distFee + hoseFee + (urgent ? urgentFee : 0);
  }
}

class TankerBooking {
  final int id;
  final String bookingNo;
  final String tankerName;
  final int capacityLiters;
  final String purpose;
  final String tankType;
  final int floorLevel;
  final int hoseMeters;
  final bool isUrgent;
  final String date;
  final String slot;
  final double total;
  final String paymentMethod;
  String status;
  final String otp;
  final String customerName;
  final String address;
  final LatLng destLatLng;
  LatLng driverLatLng;
  String driverName;
  String vehicleNo;

  TankerBooking({
    required this.id,
    required this.bookingNo,
    required this.tankerName,
    required this.capacityLiters,
    required this.purpose,
    required this.tankType,
    required this.floorLevel,
    required this.hoseMeters,
    required this.isUrgent,
    required this.date,
    required this.slot,
    required this.total,
    required this.paymentMethod,
    required this.status,
    required this.otp,
    required this.customerName,
    required this.address,
    required this.destLatLng,
    required this.driverLatLng,
    this.driverName = 'Mahesh Tanker Pilot',
    this.vehicleNo = 'MH12TK4040',
  });
}

class OrderRecord {
  final int id;
  final String orderNo;
  final String customerName;
  final String address;
  final String area;
  final String itemsSummary;
  final double total;
  final double due;
  final String paymentMethod;
  String status;
  final String slot;
  String date;
  final String otp;
  final int expectedEmpties;
  int emptiesCollected;
  final bool isExpress;
  final LatLng destLatLng;
  LatLng riderLatLng;
  String riderName;
  String riderVehicle;

  OrderRecord({
    required this.id,
    required this.orderNo,
    required this.customerName,
    required this.address,
    required this.area,
    required this.itemsSummary,
    required this.total,
    required this.due,
    required this.paymentMethod,
    required this.status,
    required this.slot,
    required this.date,
    required this.otp,
    required this.expectedEmpties,
    this.emptiesCollected = 0,
    this.isExpress = false,
    required this.destLatLng,
    required this.riderLatLng,
    this.riderName = 'Rohit Kumar',
    this.riderVehicle = 'MH12AB1234',
  });
}

class MaskedChatMessage {
  final String sender; // customer | rider
  final String text;
  final DateTime at;
  const MaskedChatMessage({required this.sender, required this.text, required this.at});
}

class ScratchReward {
  final int id;
  final String label;
  final double cashback;
  bool scratched;
  ScratchReward({required this.id, required this.label, required this.cashback, this.scratched = false});
}

class AppState extends ChangeNotifier {
  final FirebaseService firebase = FirebaseService();
  late final CallService calls = CallService(firebase);

  AppRole role = AppRole.guest;
  bool darkMode = false;
  String lang = 'en'; // en | hi | mr
  String userName = 'Rahul Sharma';
  String userEmail = 'demo@freshdrop.test';
  double walletBalance = 450.0;
  int jarsHeld = 2;
  int loyaltyPoints = 7;
  int dailyHydrationMl = 1250;
  int hydrationGoalMl = 2500;
  int tdsValue = 92;
  final List<int> tdsHistory = [94, 89, 91, 88, 93, 90, 92];

  // Rider state
  bool riderOnline = true;
  bool riderPunchedIn = true;
  double riderCodInHand = 240.0;
  int riderEmptiesCollected = 5;

  // RO Plant Pune coordinates (real roads via OSRM!)
  static const LatLng plantLatLng = LatLng(18.5204, 73.8567);

  final List<ProductItem> products = const [
    ProductItem(
      id: 1, name: '20L Water Jar', category: '20L Jar', waterType: 'RO',
      isChilled: false, price: 40, deposit: 150, isReturnable: true, stock: 200,
      assetImg: 'assets/img/jar20.png', minerals: 'TDS 80-120 ppm · pH 7.2 · Ca 20 mg/L',
    ),
    ProductItem(
      id: 2, name: '50L Water Can', category: '50L Can', waterType: 'RO',
      isChilled: false, price: 90, deposit: 300, isReturnable: true, stock: 60,
      assetImg: 'assets/img/jar50.png', minerals: 'TDS 80-120 ppm · pH 7.2 · Event Ready',
    ),
    ProductItem(
      id: 3, name: '1L Mineral Bottle', category: '1L Bottle', waterType: 'Mineral',
      isChilled: false, price: 20, deposit: 0, isReturnable: false, stock: 500,
      offerBuy: 2, offerFree: 1, assetImg: 'assets/img/bottle1.png',
      minerals: 'TDS 100-150 ppm · pH 7.4 · Mg 10 mg/L',
    ),
    ProductItem(
      id: 4, name: '2L Mineral Bottle', category: '2L Bottle', waterType: 'Mineral',
      isChilled: false, price: 30, deposit: 0, isReturnable: false, stock: 300,
      assetImg: 'assets/img/bottle2.png', minerals: 'TDS 100-150 ppm · pH 7.4',
    ),
    ProductItem(
      id: 5, name: '20L Alkaline Jar', category: '20L Jar', waterType: 'Alkaline',
      isChilled: false, price: 70, deposit: 150, isReturnable: true, stock: 40,
      assetImg: 'assets/img/jar20.png', minerals: 'TDS 120-160 ppm · pH 8.5 · Electrolytes',
    ),
    ProductItem(
      id: 6, name: '20L Chilled Jar', category: '20L Jar', waterType: 'Chilled',
      isChilled: true, price: 60, deposit: 200, isReturnable: true, stock: 25,
      assetImg: 'assets/img/jar20.png', minerals: 'Insulated chilled RO · pH 7.2',
    ),
  ];

  final List<TankerType> tankerTypes = const [
    TankerType(
      id: 1, name: '2000L Drinking Tanker', capacityLiters: 2000, category: 'drinking',
      basePrice: 900, pricePerKm: 25, hoseFreeMeters: 20, extraHosePer10m: 120, urgentFee: 250,
      description: 'RO/filtered potable water for homes, villas & small events.',
    ),
    TankerType(
      id: 2, name: '5000L Drinking Tanker', capacityLiters: 5000, category: 'drinking',
      basePrice: 1600, pricePerKm: 30, hoseFreeMeters: 25, extraHosePer10m: 150, urgentFee: 350,
      description: 'Food-grade SS-lined tanker for societies, cafes & weddings.',
    ),
    TankerType(
      id: 3, name: '10000L Society Tanker', capacityLiters: 10000, category: 'domestic',
      basePrice: 2400, pricePerKm: 35, hoseFreeMeters: 30, extraHosePer10m: 180, urgentFee: 500,
      description: 'High-capacity tanker for apartments, hospitals & offices.',
    ),
    TankerType(
      id: 4, name: '12000L Jumbo Bulk Tanker', capacityLiters: 12000, category: 'construction',
      basePrice: 2600, pricePerKm: 40, hoseFreeMeters: 35, extraHosePer10m: 200, urgentFee: 600,
      description: 'Industrial & construction site bulk water supply.',
    ),
  ];

  final Map<int, CartEntry> cart = {};

  final List<OrderRecord> orders = [
    OrderRecord(
      id: 101, orderNo: 'ORD12446', customerName: 'Rahul Sharma',
      address: 'A-302, Senapati Bapat Rd, Shivajinagar, Pune 411016',
      area: 'Shivajinagar', itemsSummary: '2× 20L Water Jar, 1× 1L Bottle',
      total: 100, due: 100, paymentMethod: 'COD', status: 'out_for_delivery',
      slot: 'Morning 7-10 AM', date: 'Today', otp: '4821', expectedEmpties: 2,
      isExpress: true,
      destLatLng: const LatLng(18.5362, 73.8300),
      riderLatLng: const LatLng(18.5246, 73.8442),
    ),
    OrderRecord(
      id: 102, orderNo: 'ORD12447', customerName: 'Sneha Patel',
      address: 'B-7, Paud Road, Near Metro, Kothrud, Pune 411038',
      area: 'Kothrud', itemsSummary: '1× 20L Alkaline Jar',
      total: 70, due: 0, paymentMethod: 'WALLET', status: 'confirmed',
      slot: 'Afternoon 12-3 PM', date: 'Today', otp: '7392', expectedEmpties: 1,
      destLatLng: const LatLng(18.5074, 73.8077),
      riderLatLng: const LatLng(18.5180, 73.8300),
      riderName: 'Rakesh Pawar', riderVehicle: 'MH12CD5678',
    ),
  ];

  final List<TankerBooking> tankerBookings = [
    TankerBooking(
      id: 1, bookingNo: 'TNK1001', tankerName: '5000L Drinking Tanker',
      capacityLiters: 5000, purpose: 'society', tankType: 'underground',
      floorLevel: 0, hoseMeters: 30, isUrgent: true, date: 'Today',
      slot: 'Express / Urgent', total: 2150, paymentMethod: 'COD',
      status: 'out_for_delivery', otp: '6194', customerName: 'Green Valley Society',
      address: 'Gate 2, Baner Road, Pune 411045',
      destLatLng: const LatLng(18.5590, 73.7868),
      driverLatLng: const LatLng(18.5390, 73.8165),
    ),
  ];

  final Map<String, List<MaskedChatMessage>> chats = {
    'order:101': [
      MaskedChatMessage(sender: 'rider', text: 'On the way with your 20L jars!', at: DateTime.now().subtract(const Duration(minutes: 4))),
      MaskedChatMessage(sender: 'customer', text: 'Great, please leave at Gate A if bell rings.', at: DateTime.now().subtract(const Duration(minutes: 2))),
    ],
  };

  final List<ScratchReward> rewards = [
    ScratchReward(id: 1, label: '₹25 Wallet Cashback!', cashback: 25, scratched: false),
    ScratchReward(id: 2, label: 'Free Express Delivery', cashback: 20, scratched: true),
  ];

  final List<String> callAuditLogs = [
    'Today 10:14 AM · ORD12446 · Customer ↔ Rohit (Partner) · 0:42 · Numbers Masked',
    'Today 09:30 AM · TNK1001 · Green Valley ↔ Mahesh (Tanker) · 1:18 · Numbers Masked',
  ];

  Future<void> loadPrefs() async {
    final p = await SharedPreferences.getInstance();
    darkMode = p.getBool('dark') ?? false;
    lang = p.getString('lang') ?? 'en';
    dailyHydrationMl = p.getInt('hydration_ml') ?? 1250;
    await firebase.initialize();
    notifyListeners();
  }

  Future<void> toggleDark() async {
    darkMode = !darkMode;
    final p = await SharedPreferences.getInstance();
    await p.setBool('dark', darkMode);
    notifyListeners();
  }

  Future<void> setLang(String code) async {
    lang = code;
    final p = await SharedPreferences.getInstance();
    await p.setString('lang', code);
    notifyListeners();
  }

  void loginAs(AppRole r) {
    role = r;
    if (r == AppRole.customer) calls.startIncomingListener(userRole: 'customer');
    if (r == AppRole.rider) calls.startIncomingListener(userRole: 'rider');
    notifyListeners();
  }

  void logout() {
    calls.stopIncomingListener();
    role = AppRole.guest;
    notifyListeners();
  }

  // Cart helpers
  void addToCart(ProductItem p) {
    if (cart.containsKey(p.id)) {
      cart[p.id]!.qty++;
    } else {
      cart[p.id] = CartEntry(product: p);
    }
    notifyListeners();
  }

  void decFromCart(ProductItem p) {
    if (!cart.containsKey(p.id)) return;
    if (cart[p.id]!.qty <= 1) {
      cart.remove(p.id);
    } else {
      cart[p.id]!.qty--;
    }
    notifyListeners();
  }

  void toggleNewJar(int productId, bool val) {
    if (cart.containsKey(productId)) {
      cart[productId]!.newJar = val;
      notifyListeners();
    }
  }

  int get cartCount => cart.values.fold(0, (s, e) => s + e.qty);
  double get cartSubtotal => cart.values.fold(0.0, (s, e) {
        final free = (e.product.offerBuy > 0 && e.product.offerFree > 0)
            ? (e.qty ~/ (e.product.offerBuy + e.product.offerFree)) * e.product.offerFree
            : 0;
        return s + e.product.price * (e.qty - free);
      });
  double get cartDeposit => cart.values.fold(0.0, (s, e) => s + (e.product.isReturnable && e.newJar ? e.product.deposit * e.qty : 0));
  double get cartDeliveryFee => cartSubtotal == 0 || cartSubtotal >= 100 ? 0 : 20;
  double get cartTotal => cartSubtotal + cartDeposit + cartDeliveryFee;

  OrderRecord placeOrder({required String slot, required String paymentMethod}) {
    final id = 100 + orders.length + 1;
    final items = cart.values.map((e) => '${e.qty}× ${e.product.name}').join(', ');
    final exp = cart.values.fold(0, (s, e) => s + (e.product.isReturnable && !e.newJar ? e.qty : 0));
    final tot = cartTotal;
    if (paymentMethod == 'WALLET') {
      walletBalance = (walletBalance - tot).clamp(0, 999999);
    }
    final o = OrderRecord(
      id: id,
      orderNo: 'ORD${12445 + id}',
      customerName: userName,
      address: 'A-302, Senapati Bapat Rd, Shivajinagar, Pune',
      area: 'Shivajinagar',
      itemsSummary: items,
      total: tot,
      due: paymentMethod == 'WALLET' ? 0 : tot,
      paymentMethod: paymentMethod,
      status: 'out_for_delivery',
      slot: slot,
      date: 'Today',
      otp: '${1000 + (id * 37) % 8999}',
      expectedEmpties: exp,
      isExpress: slot.contains('Express'),
      destLatLng: const LatLng(18.5362, 73.8300),
      riderLatLng: plantLatLng,
    );
    orders.insert(0, o);
    rewards.insert(0, ScratchReward(id: rewards.length + 1, label: '₹15 Instant Cashback!', cashback: 15));
    cart.clear();
    if (firebase.ready) {
      firebase.createOrder({
        'orderNo': o.orderNo,
        'customerName': o.customerName,
        'address': o.address,
        'area': o.area,
        'itemsSummary': o.itemsSummary,
        'total': o.total,
        'due': o.due,
        'paymentMethod': o.paymentMethod,
        'status': o.status,
        'slot': o.slot,
        'otp': o.otp,
        'expectedEmpties': o.expectedEmpties,
        'destLat': o.destLatLng.latitude,
        'destLng': o.destLatLng.longitude,
        'riderLat': o.riderLatLng.latitude,
        'riderLng': o.riderLatLng.longitude,
      }).catchError((_) => '');
    }
    notifyListeners();
    return o;
  }

  TankerBooking bookTanker({
    required TankerType type,
    required String purpose,
    required String tankType,
    required int floorLevel,
    required int hoseMeters,
    required bool urgent,
    required String date,
    required String slot,
    required String paymentMethod,
  }) {
    final id = tankerBookings.length + 1;
    final tot = type.estimateTotal(distanceKm: 6.2, hoseMeters: hoseMeters, urgent: urgent);
    if (paymentMethod == 'WALLET' && walletBalance >= tot) {
      walletBalance -= tot;
    }
    final b = TankerBooking(
      id: id,
      bookingNo: 'TNK${1000 + id}',
      tankerName: type.name,
      capacityLiters: type.capacityLiters,
      purpose: purpose,
      tankType: tankType,
      floorLevel: floorLevel,
      hoseMeters: hoseMeters,
      isUrgent: urgent,
      date: date,
      slot: slot,
      total: tot,
      paymentMethod: paymentMethod,
      status: 'out_for_delivery',
      otp: '${2000 + (id * 53) % 7999}',
      customerName: userName,
      address: 'A-302, Shivajinagar, Pune 411016',
      destLatLng: const LatLng(18.5362, 73.8300),
      driverLatLng: plantLatLng,
    );
    tankerBookings.insert(0, b);
    if (firebase.ready) {
      firebase.createTankerBooking({
        'bookingNo': b.bookingNo,
        'tankerName': b.tankerName,
        'capacityLiters': b.capacityLiters,
        'purpose': b.purpose,
        'tankType': b.tankType,
        'floorLevel': b.floorLevel,
        'hoseMeters': b.hoseMeters,
        'isUrgent': b.isUrgent,
        'slot': b.slot,
        'total': b.total,
        'paymentMethod': b.paymentMethod,
        'status': b.status,
        'otp': b.otp,
        'destLat': b.destLatLng.latitude,
        'destLng': b.destLatLng.longitude,
        'driverLat': b.driverLatLng.latitude,
        'driverLng': b.driverLatLng.longitude,
      }).catchError((_) => '');
    }
    notifyListeners();
    return b;
  }

  void addHydration(int ml) async {
    dailyHydrationMl += ml;
    final p = await SharedPreferences.getInstance();
    await p.setInt('hydration_ml', dailyHydrationMl);
    firebase.logHydration(ml).catchError((_) {});
    notifyListeners();
  }

  void scratchReward(int id) {
    final r = rewards.firstWhere((x) => x.id == id);
    if (!r.scratched) {
      r.scratched = true;
      walletBalance += r.cashback;
      notifyListeners();
    }
  }

  void sendChat(String key, String sender, String text) {
    // Strictly redact accidental phone numbers!
    final clean = text.replaceAll(RegExp(r'(?<!\d)(?:\+91[\s-]?)?[6-9]\d{9}(?!\d)'), '[number hidden]');
    chats.putIfAbsent(key, () => []).add(MaskedChatMessage(sender: sender, text: clean, at: DateTime.now()));
    firebase.sendMaskedChat(chatKey: key, senderRole: sender, text: clean).catchError((_) {});
    notifyListeners();
  }

  void addWallet(double amt) {
    walletBalance += amt;
    notifyListeners();
  }

  void updateTds(int v) {
    tdsValue = v;
    tdsHistory.add(v);
    if (tdsHistory.length > 7) tdsHistory.removeAt(0);
    firebase.publishTds(v).catchError((_) {});
    notifyListeners();
  }

  String tr(String key) {
    const dict = {
      'home': {'en': 'Home', 'hi': 'होम', 'mr': 'मुख्य'},
      'tankers': {'en': 'Tankers', 'hi': 'टैंकर', 'mr': 'टँकर'},
      'track': {'en': 'Track', 'hi': 'ट्रैक', 'mr': 'ट्रॅक'},
      'wellness': {'en': 'More', 'hi': 'अधिक', 'mr': 'अधिक'},
      'pure_water': {'en': 'Pure Water, Healthy Life', 'hi': 'शुद्ध पानी, स्वस्थ जीवन', 'mr': 'शुद्ध पाणी, निरोगी जीवन'},
    };
    return dict[key]?[lang] ?? dict[key]?['en'] ?? key;
  }
}
