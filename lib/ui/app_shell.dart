import 'package:flutter/material.dart';
import 'home/home_screen.dart';
import 'estacoes/widgets/estacoes_screen.dart';
import 'mapa/mapa_screen.dart';
import 'favoritas/favoritas_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _indice = 0;
  int _indiceAnterior = 0;

  List<Widget> get _telas => const [
        HomeScreen(),
        EstacoesScreen(),
        MapaScreen(),
        FavoritasScreen(),
      ];

  @override
  Widget build(BuildContext context) {
    const surfaceDark = Color(0xFF191e27);

    return Scaffold(
      body: Stack(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 380),
            transitionBuilder: (child, animation) {
              final direction = _indice > _indiceAnterior ? 1.0 : -1.0;
              final slideAnimation = Tween<Offset>(
                begin: Offset(direction * 0.15, 0.0),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOutCubic));

              final fadeAnimation = CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOut,
              );

              return SlideTransition(
                position: slideAnimation,
                child: FadeTransition(
                  opacity: fadeAnimation,
                  child: child,
                ),
              );
            },
            child: KeyedSubtree(
              key: ValueKey<int>(_indice),
              child: _telas[_indice],
            ),
          ),
          Positioned(
            left: 32,
            right: 32,
            bottom: 20,
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                color: surfaceDark,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(0, Icons.home_outlined, Icons.home),
                  _buildNavItem(1, Icons.list_outlined, Icons.list),
                  _buildNavItem(2, Icons.map_outlined, Icons.map),
                  _buildNavItem(3, Icons.star_outline, Icons.star),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData iconOutlined, IconData iconFilled) {
    final isSelected = _indice == index;
    const accentGreen = Color(0xFF2ca87a);
    const secondaryColor = Color(0xFF344c4f);
    const textGray = Color(0xFF858f9c);

    return GestureDetector(
      onTap: () {
        if (_indice != index) {
          setState(() {
            _indiceAnterior = _indice;
            _indice = index;
          });
        }
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? secondaryColor.withValues(alpha: 0.6) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          isSelected ? iconFilled : iconOutlined,
          color: isSelected ? accentGreen : textGray,
          size: 24,
        ),
      ),
    );
  }
}
