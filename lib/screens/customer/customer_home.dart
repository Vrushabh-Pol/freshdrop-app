import 'package:material_ui/material_ui.dart';
import '../../core/app_state.dart';
import '../../core/theme.dart';

class CustomerHomeScreen extends StatefulWidget {
  final AppState state;
  final VoidCallback onOpenTankers;
  final VoidCallback onOpenTrack;
  final VoidCallback onOpenWellness;

  const CustomerHomeScreen({
    super.key,
    required this.state,
    required this.onOpenTankers,
    required this.onOpenTrack,
    required this.onOpenWellness,
  });

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  String _search = '';
  String _filter = 'All';

  void _openCartSheet() {
    String slot = 'Morning 7-10 AM';
    String pay = 'WALLET';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AnimatedBuilder(
          animation: widget.state,
          builder: (_, _) {
            final entries = widget.state.cart.values.toList();
            return Container(
              height: MediaQuery.of(ctx).size.height * 0.80,
              decoration: BoxDecoration(
                color: Theme.of(ctx).cardColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Text('Smart Cart & 20L Jar Exchange', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                    ],
                  ),
                  if (widget.state.cartSubtotal > 0 && widget.state.cartSubtotal < 100)
                    Container(
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F2FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Add ₹${(100 - widget.state.cartSubtotal).toStringAsFixed(0)} more for FREE Delivery!',
                        style: const TextStyle(color: FDColors.blue, fontWeight: FontWeight.w700, fontSize: 12.5),
                      ),
                    ),
                  Expanded(
                    child: entries.isEmpty
                        ? const Center(child: Text('Your cart is empty.'))
                        : ListView(
                            children: [
                              ...entries.map((e) => Card(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              Image.asset(e.product.assetImg, width: 46, height: 46, fit: BoxFit.contain),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(e.product.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                                    Text('₹${e.product.price.toStringAsFixed(0)} each', style: const TextStyle(fontSize: 12, color: FDColors.muted)),
                                                  ],
                                                ),
                                              ),
                                              Row(
                                                children: [
                                                  IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () => widget.state.decFromCart(e.product)),
                                                  Text('${e.qty}', style: const TextStyle(fontWeight: FontWeight.w800)),
                                                  IconButton(icon: const Icon(Icons.add_circle_outline, color: FDColors.green), onPressed: () => widget.state.addToCart(e.product)),
                                                ],
                                              ),
                                            ],
                                          ),
                                          if (e.product.isReturnable)
                                            SwitchListTile(
                                              dense: true,
                                              contentPadding: EdgeInsets.zero,
                                              title: Text(
                                                e.newJar
                                                    ? 'Need New Jar (+₹${e.product.deposit.toStringAsFixed(0)} refundable deposit)'
                                                    : 'Have Empty Jar to Exchange (₹0 deposit)',
                                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                              ),
                                              value: e.newJar,
                                              onChanged: (v) => widget.state.toggleNewJar(e.product.id, v),
                                            ),
                                        ],
                                      ),
                                    ),
                                  )),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                initialValue: slot,
                                decoration: const InputDecoration(labelText: 'Delivery Time Slot'),
                                items: const [
                                  DropdownMenuItem(value: 'Morning 7-10 AM', child: Text('Morning 7-10 AM')),
                                  DropdownMenuItem(value: 'Afternoon 12-3 PM', child: Text('Afternoon 12-3 PM')),
                                  DropdownMenuItem(value: 'Evening 5-8 PM', child: Text('Evening 5-8 PM')),
                                  DropdownMenuItem(value: 'Express 30-Min', child: Text('Express 30-Min ⚡')),
                                ],
                                onChanged: (v) => setS(() => slot = v ?? slot),
                              ),
                              const SizedBox(height: 10),
                              DropdownButtonFormField<String>(
                                initialValue: pay,
                                decoration: const InputDecoration(labelText: 'Payment Method'),
                                items: [
                                  DropdownMenuItem(
                                    value: 'WALLET',
                                    child: Text('Prepaid Wallet (₹${widget.state.walletBalance.toStringAsFixed(0)})'),
                                  ),
                                  const DropdownMenuItem(value: 'COD', child: Text('Cash on Delivery / UPI QR')),
                                  const DropdownMenuItem(value: 'RAZORPAY', child: Text('Razorpay (UPI / Card / NetBanking)')),
                                  const DropdownMenuItem(value: 'POSTPAID', child: Text('Monthly Postpaid Billing')),
                                ],
                                onChanged: (v) => setS(() => pay = v ?? pay),
                              ),
                            ],
                          ),
                  ),
                  if (entries.isNotEmpty) ...[
                    const Divider(),
                    _kv('Subtotal', '₹${widget.state.cartSubtotal.toStringAsFixed(0)}'),
                    _kv('Jar Deposit', '₹${widget.state.cartDeposit.toStringAsFixed(0)}'),
                    _kv('Delivery Fee', '₹${widget.state.cartDeliveryFee.toStringAsFixed(0)}'),
                    _kv('Grand Total', '₹${widget.state.cartTotal.toStringAsFixed(0)}', bold: true),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: FDColors.green),
                      onPressed: () {
                        final o = widget.state.placeOrder(slot: slot, paymentMethod: pay);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Order #${o.orderNo} placed! OTP: ${o.otp}')),
                        );
                        widget.onOpenTrack();
                      },
                      child: Text('Place Order · ₹${widget.state.cartTotal.toStringAsFixed(0)}'),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _kv(String k, String v, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Text(k, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500)),
            const Spacer(),
            Text(v, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w600, fontSize: bold ? 16 : 13.5)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final filtered = s.products.where((p) {
      final okQ = _search.isEmpty || p.name.toLowerCase().contains(_search.toLowerCase());
      final okF = _filter == 'All' || p.waterType.toLowerCase() == _filter.toLowerCase();
      return okQ && okF;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.location_on_rounded, color: FDColors.blue, size: 20),
            SizedBox(width: 4),
            Text('Shivajinagar, Pune', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(s.darkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: s.toggleDark,
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Switch Role',
            onPressed: s.logout,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          // Search bar
          TextField(
            onChanged: (v) => setState(() => _search = v.trim()),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded),
              hintText: 'Search 20L jar, alkaline, chilled, bottles...',
            ),
          ),
          const SizedBox(height: 14),

          // Hero promo banner
          Container(
            height: 150,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF006BE8), Color(0xFF0A86F3), Color(0xFF3AA6F6)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: 0,
                  bottom: 0,
                  top: 0,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.horizontal(right: Radius.circular(20)),
                    child: Image.asset('assets/img/banner-jars.png', width: 150, fit: BoxFit.cover),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Stay Hydrated,\nStay Healthy', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, height: 1.2)),
                      const SizedBox(height: 4),
                      const Text('Flat 20% OFF · Code FRESH20', style: TextStyle(color: FDColors.yellow, fontWeight: FontWeight.w700, fontSize: 12.5)),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(color: FDColors.yellow, borderRadius: BorderRadius.circular(999)),
                        child: const Text('FREE Delivery > ₹100', style: TextStyle(color: FDColors.ink, fontWeight: FontWeight.w800, fontSize: 11.5)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Water Tanker Quick Booking Banner (NEW!)
          InkWell(
            onTap: widget.onOpenTankers,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF002E6E), Color(0xFF0055B3)]),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: FDColors.yellow,
                    child: Icon(Icons.local_shipping_rounded, color: FDColors.ink, size: 26),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Book Water Tanker (2K – 12K L)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                        Text('Drinking, Society, Event & Construction · Live Road Track', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded, color: FDColors.yellow, size: 16),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Daily RO TDS Badge + Smart Refill Predictor row
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: widget.onOpenWellness,
                  borderRadius: BorderRadius.circular(16),
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: const BoxDecoration(color: Color(0xFFE2F7EA), shape: BoxShape.circle),
                            child: const Icon(Icons.verified_rounded, color: FDColors.green, size: 20),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('TDS ${s.tdsValue} ppm', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                                const Text('Verified today', style: TextStyle(fontSize: 11, color: FDColors.muted)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(color: Color(0xFFE8F2FF), shape: BoxShape.circle),
                          child: const Icon(Icons.auto_awesome_rounded, color: FDColors.blue, size: 20),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Refill in 2 days', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                              Text('Smart AI predictor', style: TextStyle(fontSize: 11, color: FDColors.muted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Filter chips
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: ['All', 'RO', 'Mineral', 'Alkaline', 'Chilled'].map((f) {
                final on = _filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f),
                    selected: on,
                    selectedColor: FDColors.blue,
                    labelStyle: TextStyle(color: on ? Colors.white : null, fontWeight: FontWeight.w600),
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),

          // Product Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.72,
            ),
            itemCount: filtered.length,
            itemBuilder: (_, i) {
              final p = filtered[i];
              final qty = s.cart[p.id]?.qty ?? 0;
              return Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(11),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            Center(child: Image.asset(p.assetImg, fit: BoxFit.contain)),
                            if (p.offerBuy > 0)
                              Positioned(
                                top: 0,
                                left: 0,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(color: FDColors.yellow, borderRadius: BorderRadius.circular(8)),
                                  child: Text('Buy ${p.offerBuy} Get ${p.offerFree}', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: FDColors.ink)),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                      Text(p.minerals, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: FDColors.muted)),
                      const SizedBox(height: 4),
                      Text('₹${p.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: FDColors.navy)),
                      const SizedBox(height: 6),
                      qty == 0
                          ? SizedBox(
                              width: double.infinity,
                              height: 36,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: FDColors.green, padding: EdgeInsets.zero),
                                onPressed: () => s.addToCart(p),
                                child: const Text('+ Add', style: TextStyle(fontSize: 13)),
                              ),
                            )
                          : Container(
                              height: 36,
                              decoration: BoxDecoration(gradient: FDColors.greenGrad, borderRadius: BorderRadius.circular(999)),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  IconButton(padding: EdgeInsets.zero, icon: const Icon(Icons.remove, color: Colors.white, size: 18), onPressed: () => s.decFromCart(p)),
                                  Text('$qty', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                                  IconButton(padding: EdgeInsets.zero, icon: const Icon(Icons.add, color: Colors.white, size: 18), onPressed: () => s.addToCart(p)),
                                ],
                              ),
                            ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: s.cartCount > 0
          ? FloatingActionButton.extended(
              backgroundColor: FDColors.navy,
              foregroundColor: Colors.white,
              onPressed: _openCartSheet,
              icon: const Icon(Icons.shopping_cart_rounded),
              label: Text('${s.cartCount} items · ₹${s.cartTotal.toStringAsFixed(0)}'),
            )
          : null,
    );
  }
}
