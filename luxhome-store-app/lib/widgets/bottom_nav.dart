import 'package:flutter/material.dart';
import 'dart:ui';

class BottomNav extends StatelessWidget {
  final int active;
  final int cartCount;
  final ValueChanged<int> onTap;
  const BottomNav({super.key, required this.active, required this.cartCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(40),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
            child: Container(
              width: MediaQuery.of(context).size.width * 0.78,
              constraints: const BoxConstraints(maxWidth: 380),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(56),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: Colors.white.withAlpha(165)),
                boxShadow: [BoxShadow(color: Colors.black.withAlpha(30), blurRadius: 32, offset: const Offset(0, 8))],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _NavBtn(icon: Icons.home_rounded,         label: 'Asosiy',  idx: 0, active: active, onTap: onTap),
                  _NavBtn(icon: Icons.search_rounded,       label: 'Qidiruv', idx: 1, active: active, onTap: onTap),
                  _NavBtn(icon: Icons.shopping_cart_rounded, label: 'Savat',  idx: 2, active: active, onTap: onTap, badge: cartCount),
                  _NavBtn(icon: Icons.menu_rounded,         label: 'Katalog', idx: 3, active: active, onTap: onTap),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final int idx;
  final int active;
  final int badge;
  final ValueChanged<int> onTap;
  const _NavBtn({required this.icon, required this.label, required this.idx,
    required this.active, required this.onTap, this.badge = 0});

  @override
  Widget build(BuildContext context) {
    final isActive = idx == active;
    Widget iconWidget = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 44, height: 28,
      decoration: BoxDecoration(
        color: isActive ? Colors.white.withAlpha(178) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        boxShadow: isActive ? [BoxShadow(color: Colors.black.withAlpha(25), blurRadius: 12, offset: const Offset(0, 4))] : [],
      ),
      child: Stack(clipBehavior: Clip.none, children: [
        Center(child: Icon(icon, size: 21,
          color: isActive ? const Color(0xFF0A0A1E).withAlpha(230) : const Color(0xFF505064).withAlpha(190))),
        if (badge > 0)
          Positioned(top: -3, right: 2,
            child: Container(
              constraints: const BoxConstraints(minWidth: 15),
              height: 15, padding: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white.withAlpha(204), width: 1.5),
              ),
              child: Center(child: Text(badge > 9 ? '9+' : '$badge',
                style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w800))),
            )),
      ]),
    );

    return GestureDetector(
      onTap: () => onTap(idx),
      behavior: HitTestBehavior.opaque,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        iconWidget,
        const SizedBox(height: 3),
        Text(label, style: TextStyle(
          fontSize: 9.5, fontWeight: FontWeight.w600,
          color: isActive ? const Color(0xFF0A0A1E).withAlpha(230) : const Color(0xFF505064).withAlpha(190),
        )),
      ]),
    );
  }
}
