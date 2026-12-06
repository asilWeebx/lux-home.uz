import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../config/theme.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final List<CartItem> cart;
  final void Function(Product, ProductUnit, [Offset?]) onAdd;
  final void Function(Product) onDetail;
  final void Function(Offset)? onOrb;
  final void Function(Product, ProductUnit, double qty)? onSetQty;

  const ProductCard({super.key, required this.product, required this.cart,
    required this.onAdd, required this.onDetail, this.onOrb, this.onSetQty});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  late int _unitIdx;
  bool _added = false;
  final _addKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    if (!p.hasVariants && p.stockType == 'tracked' && p.units.isNotEmpty) {
      final idx = p.units.indexWhere((u) => (p.stock / u.multiplier).floor() > 0);
      _unitIdx = idx >= 0 ? idx : 0;
    } else {
      _unitIdx = 0;
    }
  }

  void _handleAdd() {
    if (widget.onOrb != null) {
      final box = _addKey.currentContext?.findRenderObject() as RenderBox?;
      if (box != null) {
        final pos = box.localToGlobal(box.size.center(Offset.zero));
        widget.onOrb!(pos);
      }
    }
    widget.onAdd(widget.product, _unit);
    setState(() => _added = true);
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _added = false);
    });
  }

  ProductUnit get _unit => widget.product.units.isNotEmpty ? widget.product.units[_unitIdx] : ProductUnit(unitId: 0, unitName: 'dona', price: 0, multiplier: 1);

  double get _displayPrice {
    final p = widget.product;
    if (p.hasVariants && p.variants.isNotEmpty) return p.variants.first.price;
    return _unit.price;
  }
  String get _dispCur { final p = widget.product; return (p.hasVariants && p.variants.isNotEmpty) ? p.variants.first.currency : _unit.currency; }
  double get _dispCurVal { final p = widget.product; return (p.hasVariants && p.variants.isNotEmpty) ? p.variants.first.curPrice : _unit.curPrice; }

  int get _maxQty {
    final p = widget.product;
    if (p.hasVariants) return p.variants.any((v) => v.inStock) ? 1 : 0;
    if (p.stockType == 'tracked') return (p.stock / _unit.multiplier).floor();
    return 9999;
  }

  double get _inCart {
    final key = '${widget.product.id}_${_unit.unitId}';
    return widget.cart.where((c) => c.key == key).fold(0.0, (s, c) => s + c.qty);
  }

  bool get _out => _maxQty <= 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => widget.onDetail(widget.product),
      child: Container(
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kBorder, width: 1),
          boxShadow: const [BoxShadow(color: Color(0x14806B3C), blurRadius: 16, offset: Offset(0, 6))],
        ),
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(color: const Color(0xFFFAFAFA), borderRadius: BorderRadius.circular(12)),
              child: Stack(
                children: [
                  Positioned.fill(child: Padding(padding: const EdgeInsets.all(12), child: _buildImage())),
                  if (_out)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(color: Colors.white.withAlpha(178), borderRadius: BorderRadius.circular(12)),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(color: const Color(0xFFEEEEEE), borderRadius: BorderRadius.circular(999)),
                            child: const Text('Tugadi', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFAAAAAA))),
                          ),
                        ),
                      ),
                    ),
                  if (_inCart > 0)
                    Positioned(
                      top: 8, right: 8,
                      child: Container(
                        width: 20, height: 20,
                        decoration: const BoxDecoration(color: kAccent, shape: BoxShape.circle),
                        child: Center(child: Text(fmtQty(_inCart), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800))),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Name
          Text(widget.product.name, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kText, height: 1.35)),
          const SizedBox(height: 3),
          // Stock
          if (!widget.product.hasVariants && widget.product.stockType == 'tracked' && !_out)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text('${_maxQty} ${_unit.unitName} mavjud',
                style: const TextStyle(fontSize: 11, color: kTextSub)),
            ),
          if (_out)
            const Padding(
              padding: EdgeInsets.only(bottom: 3),
              child: Text("Sotib bo'lindi", style: TextStyle(fontSize: 11, color: kRed)),
            ),
          // Price
          Text(
            widget.product.hasVariants ? 'dan ${moneyFormat(_dispCurVal, _dispCur)}' : moneyFormat(_dispCurVal, _dispCur),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: kText),
          ),
          const SizedBox(height: 8),
          // Unit selector
          if (widget.product.units.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                const Text('Birlik: ', style: TextStyle(fontSize: 11, color: kTextSub, fontWeight: FontWeight.w500)),
                GestureDetector(
                  onTap: () => widget.onDetail(widget.product),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: kBorder, width: 1.5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(_unit.unitName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: kText)),
                      const SizedBox(width: 4),
                      const Icon(Icons.expand_more_rounded, size: 14, color: kTextSub),
                    ]),
                  ),
                ),
              ]),
            ),
          // Controls (pushed to bottom)
          const Spacer(),
          widget.product.hasVariants
              ? GestureDetector(
                  onTap: () => widget.onDetail(widget.product),
                  child: Container(
                    height: 36,
                    decoration: BoxDecoration(
                      color: _out ? const Color(0xFFF0F0F0) : kAccent,
                      borderRadius: BorderRadius.circular(8),
                      border: _out ? null : Border.all(color: Colors.white.withAlpha(100), width: 2),
                      boxShadow: _out ? [] : [BoxShadow(color: kAccent.withAlpha(76), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Center(
                      child: Text(
                        _out ? 'Tugadi' : 'Tanlang',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                          color: _out ? const Color(0xFFCCCCCC) : Colors.black),
                      ),
                    ),
                  ),
                )
              // Savatda bo'lsa — Uzumdek +/- stepper (cart qty'ni boshqaradi), aks holda "Savatga"
              : (!_out && _inCart > 0)
                  ? _cartStepper()
                  : GestureDetector(
                      key: _addKey,
                      onTap: (_out || _added) ? null : _handleAdd,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 36,
                        decoration: BoxDecoration(
                          color: _out
                              ? const Color(0xFFF0F0F0)
                              : _added
                                  ? const Color(0xFF22C55E)
                                  : kAccent,
                          borderRadius: BorderRadius.circular(8),
                          border: _out ? null : Border.all(color: Colors.white.withAlpha(100), width: 2),
                          boxShadow: _out
                              ? []
                              : [BoxShadow(
                                  color: (_added ? const Color(0xFF22C55E) : kAccent).withAlpha(76),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                )],
                        ),
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 180),
                            child: _added
                                ? const Icon(Icons.check_rounded, size: 16, color: Colors.white, key: ValueKey('ck'))
                                : Text(
                                    _out ? 'Tugadi' : 'Savatga',
                                    key: const ValueKey('tx'),
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                                        color: _out ? const Color(0xFFCCCCCC) : Colors.black),
                                  ),
                          ),
                        ),
                      ),
                    ),
        ],
        ),
      ),
    );
  }

  // Uzumdek to'liq kenglikdagi +/- stepper (savatga qo'shilgach)
  Widget _cartStepper() => Container(
        height: 36,
        decoration: BoxDecoration(
          color: kAccent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white.withAlpha(100), width: 2),
          boxShadow: [BoxShadow(color: kAccent.withAlpha(76), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          _StepBtn(Icons.remove_rounded, () => widget.onSetQty?.call(widget.product, _unit, _inCart - 1)),
          Text(fmtQty(_inCart), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.black)),
          GestureDetector(
            key: _addKey,
            behavior: HitTestBehavior.opaque,
            onTap: (_maxQty - _inCart) > 0 ? _handleAdd : null,
            child: SizedBox(width: 40, height: 36, child: Icon(Icons.add_rounded, size: 18,
                color: (_maxQty - _inCart) > 0 ? Colors.black : Colors.black.withAlpha(90))),
          ),
        ]),
      );

  Widget _buildImage() {
    final url = ApiService.mediaUrl(widget.product.image);
    if (url.isEmpty) return const Icon(Icons.inventory_2_outlined, size: 48, color: Color(0xFFD0D0D0));
    return CachedNetworkImage(
      imageUrl: url, fit: BoxFit.contain,
      errorWidget: (_, __, ___) => const Icon(Icons.inventory_2_outlined, size: 48, color: Color(0xFFD0D0D0)),
      placeholder: (_, __) => const SizedBox.shrink(),
      imageBuilder: (ctx, img) => Image(image: img, fit: BoxFit.contain),
    );
  }
}

class _StepBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _StepBtn(this.icon, this.onTap);

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(width: 40, height: 36, child: Icon(icon, size: 18, color: Colors.black)),
      );
}
