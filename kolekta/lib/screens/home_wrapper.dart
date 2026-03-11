import 'package:flutter/material.dart';
import 'dropz_screen.dart';
import 'vault_screen.dart';
import 'unlock_screen.dart';

class HomeWrapper extends StatefulWidget {
  const HomeWrapper({super.key});

  @override
  State<HomeWrapper> createState() => _HomeWrapperState();
}

class _HomeWrapperState extends State<HomeWrapper> {
  int _currentIndex = 0;

  // Keep pages alive for instant switching (performance)
  final List<Widget> _pages = const [
    DropzScreen(),
    VaultScreen(),
    UnlockScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF000000),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD50000).withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          selectedItemColor: const Color(0xFFD50000),
          unselectedItemColor: Colors.white54,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.local_fire_department), 
              label: 'DROPZ',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.auto_awesome), 
              label: 'VAULT',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.qr_code_scanner), 
              label: 'UNLOCK',
            ),
          ],
        ),
      ),
    );
  }
}
