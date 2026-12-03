import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../controllers/auth_controller.dart';
import '../controllers/farm_controller.dart';
import '../models/models.dart';
import '../widgets/farm_ui.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _authController = AuthController();
  final _controller = FarmController();
  DashboardSummary? _data;
  List<Field> _fields = const [];
  List<Planting> _plantings = const [];
  String? _error;
  final money = NumberFormat('#,##0');
  final acresFormat = NumberFormat('#,##0.##');

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait<dynamic>([
        _controller.getDashboard(),
        _controller.getFields(),
        _controller.getPlantings(),
      ]);
      final d = results[0] as DashboardSummary;
      final fields = results[1] as List<Field>;
      final plantings = results[2] as List<Planting>;
      if (!mounted) return;
      setState(() {
        _data = d;
        _fields = fields;
        _plantings = plantings;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return FarmPage(
        child: FarmErrorState(message: _error!, onRetry: _load),
      );
    }
    if (_data == null) return const FarmPage(child: FarmLoadingState());
    final d = _data!;
    final totalAcres = _fields.fold<double>(
      0,
      (total, field) => total + field.sizeHectares * 2.47105,
    );
    final leasedOutAcres = _fields.fold<double>(
      0,
      (total, field) =>
          total +
          (field.landType == 'leased_out' ? field.sizeHectares * 2.47105 : 0),
    );
    final managedAcres = totalAcres - leasedOutAcres;
    final profitPerAcre = managedAcres > 0 ? d.profit / managedAcres : null;
    final growingFieldIds = _plantings
        .where((planting) => planting.status == 'growing')
        .map((planting) => planting.fieldId)
        .toSet();
    final plantedAcres = _fields.fold<double>(
      0,
      (total, field) =>
          total +
          (field.landType != 'leased_out' && growingFieldIds.contains(field.id)
              ? field.sizeHectares * 2.47105
              : 0),
    );
    return RefreshIndicator(
      onRefresh: _load,
      child: FarmPage(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            _header(context),
            LayoutBuilder(
              builder: (context, constraints) {
                final count = constraints.maxWidth >= 1200
                    ? 4
                    : constraints.maxWidth >= 800
                    ? 3
                    : constraints.maxWidth >= 460
                    ? 2
                    : 1;
                const gap = 12.0;
                final width =
                    (constraints.maxWidth - (gap * (count - 1))) / count;
                final stats = [
                  (
                    'စုစုပေါင်း ရောင်းရငွေ',
                    '${money.format(d.totalSales)} ကျပ်',
                    Icons.payments,
                    const Color(0xFF2D7854),
                  ),
                  (
                    'စုစုပေါင်း ကုန်ကျစရိတ်',
                    '${money.format(d.totalExpense)} ကျပ်',
                    Icons.receipt_long,
                    const Color(0xFFB5682F),
                  ),
                  (
                    'အမြတ်',
                    '${money.format(d.profit)} ကျပ်',
                    Icons.trending_up,
                    const Color(0xFF3B6C9B),
                  ),
                  (
                    'လယ်ကွက်များ',
                    '${d.fieldCount}',
                    Icons.landscape,
                    const Color(0xFF397E7A),
                  ),
                  (
                    'စိုက်ပျိုးဆဲ',
                    '${d.growingCount}',
                    Icons.grass,
                    const Color(0xFF648C3A),
                  ),
                  (
                    'စုစုပေါင်း ဧက',
                    '${acresFormat.format(totalAcres)} ဧက',
                    Icons.square_foot_outlined,
                    const Color(0xFF82703D),
                  ),
                  (
                    'ကိုယ်တိုင်လုပ်ကိုင်သည့် ဧက',
                    '${acresFormat.format(managedAcres)} ဧက',
                    Icons.agriculture_outlined,
                    const Color(0xFF648C3A),
                  ),
                  (
                    'အခြားသူထံ ငှားပေးထားသော ဧက',
                    '${acresFormat.format(leasedOutAcres)} ဧက',
                    Icons.key_outlined,
                    const Color(0xFFB5682F),
                  ),
                  (
                    'လက်ရှိ စိုက်ပျိုးထားသော ဧက',
                    '${acresFormat.format(plantedAcres)} ဧက',
                    Icons.grass_outlined,
                    const Color(0xFF397E7A),
                  ),
                  (
                    'ကိုယ်တိုင်လုပ်ကိုင်သည့် ဧကလျှင် အမြတ်',
                    profitPerAcre == null
                        ? '—'
                        : '${money.format(profitPerAcre)} ကျပ်/ဧက',
                    Icons.price_change_outlined,
                    const Color(0xFF79578F),
                  ),
                ];
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final stat in stats)
                      SizedBox(
                        width: width,
                        child: _statCard(stat.$1, stat.$2, stat.$3, stat.$4),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final charts = [
                  _monthlyChartCard(context, d),
                  _donutCard(context, d),
                  _weatherCard(context, d),
                ];
                if (constraints.maxWidth < 700) {
                  return Column(
                    children: [
                      SizedBox(
                        height: 280,
                        width: double.infinity,
                        child: charts[0],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 280,
                        width: double.infinity,
                        child: charts[1],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 280,
                        width: double.infinity,
                        child: charts[2],
                      ),
                    ],
                  );
                }
                if (constraints.maxWidth < 1100) {
                  return Column(
                    children: [
                      SizedBox(
                        height: 300,
                        width: double.infinity,
                        child: charts[0],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 300,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: charts[1]),
                            const SizedBox(width: 16),
                            Expanded(child: charts[2]),
                          ],
                        ),
                      ),
                    ],
                  );
                }
                return SizedBox(
                  height: 340,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 2, child: charts[0]),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          children: [
                            Expanded(child: charts[1]),
                            const SizedBox(height: 16),
                            Expanded(child: charts[2]),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final now = DateTime.now();
    final hour = now.hour;
    final greeting = hour < 12
        ? 'နံနက်ခင်းပါ'
        : (hour < 18 ? 'နေ့လည်ခင်းပါ' : 'ညနေခင်းပါ');
    final name = _authController.currentUser?.name ?? '';
    return FarmPageHeader(
      title: '$greeting${name.isNotEmpty ? ', $name' : ''}',
      description: DateFormat('EEEE, d MMM yyyy').format(now),
      action: OutlinedButton.icon(
        icon: const Icon(Icons.refresh),
        label: const Text('ပြန်ဖွင့်မည်'),
        onPressed: _load,
      ),
    );
  }

  Widget _card({required Widget child}) => FarmSectionCard(child: child);

  Widget _monthlyChartCard(BuildContext context, DashboardSummary d) {
    const catColor = Color(0xFFFFA726);
    const salesColor = Color(0xFF66BB6A);
    final months = <String>{
      ...d.expenseByMonth.map((e) => '${e['month']}'),
      ...d.salesByMonth.map((e) => '${e['month']}'),
    }.toList()..sort();
    final salesMap = {
      for (final e in d.salesByMonth)
        '${e['month']}': double.tryParse('${e['total']}') ?? 0,
    };
    final expMap = {
      for (final e in d.expenseByMonth)
        '${e['month']}': double.tryParse('${e['total']}') ?? 0,
    };
    const monthShort = {
      '01': 'ဇန်',
      '02': 'ဖေ',
      '03': 'မတ်',
      '04': 'ဧပြီ',
      '05': 'မေ',
      '06': 'ဇွန်',
      '07': 'ဇူ',
      '08': 'ဩ',
      '09': 'စက်',
      '10': 'အောက်',
      '11': 'နို',
      '12': 'ဒီ',
    };
    final groups = [
      for (var i = 0; i < months.length; i++)
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: salesMap[months[i]] ?? 0,
              color: salesColor,
              width: 10,
              borderRadius: BorderRadius.circular(4),
            ),
            BarChartRodData(
              toY: expMap[months[i]] ?? 0,
              color: catColor,
              width: 10,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
    ];
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _sectionTitle('လစဉ် ဝင်ငွေနှင့် ကုန်ကျစရိတ်', Icons.bar_chart),
              _legendDot('ဝင်ငွေ', salesColor),
              _legendDot('ကုန်ကျစရိတ်', catColor),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: months.isEmpty
                ? const Center(child: Text('ဒေတာ မရှိသေးပါ'))
                : BarChart(
                    BarChartData(
                      barGroups: groups,
                      groupsSpace: 16,
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            interval: 1,
                            getTitlesWidget: (value, meta) {
                              final i = value.toInt();
                              if (i < 0 || i >= months.length) {
                                return const SizedBox.shrink();
                              }
                              final parts = months[i].split('-');
                              if (parts.length < 2) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(monthShort[parts[1]] ?? ''),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _donutCard(BuildContext context, DashboardSummary d) {
    const colors = [
      Color(0xFF66BB6A),
      Color(0xFF42A5F5),
      Color(0xFFFFA726),
      Color(0xFFAB47BC),
      Color(0xFFEF5350),
      Color(0xFF8D6E63),
      Color(0xFF90A4AE),
    ];
    const catNames = {
      'seeds': 'မျိုးစေ့',
      'fertilizer': 'မြေသြဇာ',
      'labor': 'အလုပ်သမား',
      'fuel': 'လောင်စာ',
      'equipment': 'စက်ပစ္စည်း',
      'pesticide': 'ပိုးသတ်ဆေး',
      'other': 'အခြား',
    };
    final list = d.expenseByCategory;
    double total = list.fold<double>(
      0,
      (s, e) => s + (double.tryParse('${e['total']}') ?? 0),
    );
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'အမျိုးအစားအလိုက် ကုန်ကျစရိတ်',
            Icons.pie_chart_outline,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: (list.isEmpty || total <= 0)
                ? const Center(child: Text('ကုန်ကျစရိတ် မရှိသေးပါ'))
                : Row(
                    children: [
                      Expanded(
                        child: PieChart(
                          PieChartData(
                            sections: [
                              for (var i = 0; i < list.length; i++)
                                PieChartSectionData(
                                  value:
                                      double.tryParse('${list[i]['total']}') ??
                                      0,
                                  color: colors[i % colors.length],
                                  radius: 46,
                                  title: total > 0
                                      ? '${((double.tryParse('${list[i]['total']}') ?? 0) / total * 100).toStringAsFixed(0)}%'
                                      : '',
                                  titleStyle: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                            ],
                            centerSpaceRadius: 34,
                            sectionsSpace: 2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < list.length; i++)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 3,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: colors[i % colors.length],
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        catNames['${list[i]['category']}'] ??
                                            '${list[i]['category']}',
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                    Text(
                                      money.format(
                                        double.tryParse(
                                              '${list[i]['total']}',
                                            ) ??
                                            0,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _weatherCard(BuildContext context, DashboardSummary d) {
    final r = d.latestReading;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('နောက်ဆုံး မိုးလေဝသ အချက်အလက်', Icons.cloud_outlined),
          const SizedBox(height: 16),
          if (r == null)
            const Expanded(child: Center(child: Text('အာရုံခံ ဒေတာ မရှိသေးပါ')))
          else ...[
            Text(
              r.fieldName,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _weatherRow(
                    Icons.thermostat,
                    'အပူချိန်',
                    '${r.temperature ?? '-'} °C',
                  ),
                  _weatherRow(
                    Icons.water_drop,
                    'စိုထိုင်းဆ',
                    '${r.humidity ?? '-'} %',
                  ),
                  _weatherRow(
                    Icons.grain,
                    'မြေစိုထိုင်းဆ',
                    '${r.soilMoisture ?? '-'} %',
                  ),
                  _weatherRow(
                    Icons.umbrella,
                    'မိုးရေချိန်',
                    '${r.rainfall ?? '-'} mm',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.schedule, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    r.recordedAt,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _weatherRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _legendDot(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _sectionTitle(String text, IconData icon) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 22,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color accent) =>
      Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              const SizedBox(height: 16),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
}
