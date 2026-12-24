import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../state/app_state.dart';
import '../widgets/brand_logo.dart';
import 'astrologers_screen.dart';
import 'kundli_screen.dart';
import 'live_list_screen.dart';
import 'services_about_screen.dart';
import 'wallet_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  void _switchTab(int index) {
    setState(() => _selectedIndex = index);
  }

  void _handleServiceTapped(String category) {
    if (category == 'Kundli' || category == 'Matching') {
      _switchTab(2); // Jump to Free Kundli / Matching tab
    } else {
      _switchTab(0); // Jump to Talk to Astrologer tab
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text('Browse verified $category astrologers below to start your session.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    final pages = [
      AstrologersScreen(onOpenWallet: () => _switchTab(4)),
      LiveListScreen(onOpenWallet: () => _switchTab(4)),
      const KundliScreen(),
      ServicesAboutScreen(onSelectService: _handleServiceTapped),
      const WalletScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            BrandLogo(size: 32, showGlow: false),
            SizedBox(width: 9),
            Flexible(
              child: Text(
                AppConfig.appName,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          InkWell(
            onTap: () => _switchTab(4),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE5B23E),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_balance_wallet,
                      size: 15, color: Color(0xFF0F172A)),
                  const SizedBox(width: 5),
                  Text(
                    '₹${appState.walletBalance.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: appState.logout,
            icon: const Icon(Icons.logout, size: 20),
            tooltip: 'Switch Role / Logout',
          ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _switchTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Consult',
          ),
          NavigationDestination(
            icon: Icon(Icons.live_tv_outlined),
            selectedIcon: Icon(Icons.live_tv),
            label: 'Live',
          ),
          NavigationDestination(
            icon: Icon(Icons.stars_outlined),
            selectedIcon: Icon(Icons.stars),
            label: 'Kundli',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'Services',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Wallet',
          ),
        ],
      ),
    );
  }
}
