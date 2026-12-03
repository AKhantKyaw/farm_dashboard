import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import 'dashboard_screen.dart';
import 'fields_screen.dart';
import 'plantings_screen.dart';
import 'expenses_screen.dart';
import 'sales_screen.dart';
import 'sensors_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = AuthController();
  int _index = 0;

  static const _titles = [
    'ပင်မ',
    'လယ်ကွက်များ',
    'စိုက်ခင်းများ',
    'ကုန်ကျစရိတ်',
    'ရောင်းရငွေ',
    'မိုးလေဝသနှင့် အာရုံခံကိရိယာ',
  ];
  static const _icons = [
    Icons.dashboard_outlined,
    Icons.landscape_outlined,
    Icons.grass_outlined,
    Icons.receipt_long_outlined,
    Icons.payments_outlined,
    Icons.thermostat_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    const screens = [
      DashboardScreen(),
      FieldsScreen(),
      PlantingsScreen(),
      ExpensesScreen(),
      SalesScreen(),
      SensorsScreen(),
    ];
    final userName = _controller.currentUser?.name ?? '';

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.agriculture,
                size: 22,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                _titles[_index],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          if (wide && userName.isNotEmpty) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
              child: Text(
                userName.characters.first.toUpperCase(),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 180),
              child: Text(
                userName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 12),
          ],
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'ထွက်မည်',
            onPressed: _controller.logout,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          if (wide) ...[
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              labelType: NavigationRailLabelType.all,
              groupAlignment: -0.75,
              leading: Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Icon(
                  Icons.eco_outlined,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
              ),
              destinations: [
                for (var i = 0; i < _titles.length; i++)
                  NavigationRailDestination(
                    icon: Icon(_icons[i]),
                    label: Text(_titles[i]),
                  ),
              ],
            ),
            const VerticalDivider(width: 1, thickness: 1),
          ],
          Expanded(child: screens[_index]),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                for (var i = 0; i < _titles.length; i++)
                  NavigationDestination(
                    icon: Icon(_icons[i]),
                    label: _titles[i],
                  ),
              ],
            ),
    );
  }
}
