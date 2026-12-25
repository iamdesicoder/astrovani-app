import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../l10n/app_strings.dart';
import '../state/app_state.dart';
import '../widgets/brand_logo.dart';
import 'astrologers_screen.dart';
import 'astromall_market_screen.dart';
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

  void _openServicesAboutSheet() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text('${AppConfig.appName} • ${AppStrings.t(context, "services")}')),
          body: ServicesAboutScreen(
            onSelectService: (cat) {
              Navigator.pop(context);
              if (cat == 'Kundli' || cat == 'Matching') {
                _switchTab(3);
              } else {
                _switchTab(0);
              }
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    final pages = [
      AstrologersScreen(onOpenWallet: () => _switchTab(4)),
      LiveListScreen(onOpenWallet: () => _switchTab(4)),
      AstromallMarketScreen(onOpenWallet: () => _switchTab(4)),
      const KundliScreen(),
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
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.5),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: AppStrings.t(context, 'select_language'),
            icon: const Icon(Icons.translate_outlined, size: 20),
            onPressed: () => AppStrings.showLanguagePicker(context),
          ),
          IconButton(
            tooltip: AppStrings.t(context, 'services'),
            icon: const Icon(Icons.grid_view_outlined, size: 20),
            onPressed: _openServicesAboutSheet,
          ),
          InkWell(
            onTap: () => _switchTab(4),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE5B23E),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_balance_wallet,
                      size: 14, color: Color(0xFF0F172A)),
                  const SizedBox(width: 4),
                  Text(
                    '₹${appState.walletBalance.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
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
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.chat_bubble_outline),
            selectedIcon: const Icon(Icons.chat_bubble),
            label: AppStrings.t(context, 'consult'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.live_tv_outlined),
            selectedIcon: const Icon(Icons.live_tv),
            label: AppStrings.t(context, 'live'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.storefront_outlined),
            selectedIcon: const Icon(Icons.storefront),
            label: AppStrings.t(context, 'astromall'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.stars_outlined),
            selectedIcon: const Icon(Icons.stars),
            label: AppStrings.t(context, 'kundli'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: const Icon(Icons.account_balance_wallet),
            label: AppStrings.t(context, 'wallet'),
          ),
        ],
      ),
    );
  }
}
