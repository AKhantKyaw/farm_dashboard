import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../controllers/farm_controller.dart';
import '../models/models.dart';
import '../widgets/farm_ui.dart';

class SensorsScreen extends StatefulWidget {
  const SensorsScreen({super.key});

  @override
  State<SensorsScreen> createState() => _SensorsScreenState();
}

class _SensorsScreenState extends State<SensorsScreen> {
  final _controller = FarmController();
  List<SensorReading>? _readings;
  List<Field>? _fields;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await _controller.getReadings();
      final f = await _controller.getFields();
      if (!mounted) return;
      setState(() {
        _readings = r;
        _fields = f;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _add() async {
    final temp = TextEditingController();
    final hum = TextEditingController();
    final soil = TextEditingController();
    final rain = TextEditingController();
    int? fieldId;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('အာရုံခံ ဒေတာအသစ်'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(labelText: 'လယ်ကွက်'),
              items: (_fields ?? [])
                  .map(
                    (f) => DropdownMenuItem(value: f.id, child: Text(f.name)),
                  )
                  .toList(),
              onChanged: (v) => fieldId = v,
            ),
            TextField(
              controller: temp,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'အပူချိန် (°C)'),
            ),
            TextField(
              controller: hum,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'စိုထိုင်းဆ (%)'),
            ),
            TextField(
              controller: soil,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'မြေစိုထိုင်းဆ (%)'),
            ),
            TextField(
              controller: rain,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'မိုးရေချိန် (မီလီမီတာ)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('မလုပ်တော့ပါ'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                await _controller.addReading({
                  'field_id': fieldId,
                  'temperature': double.tryParse(temp.text),
                  'humidity': double.tryParse(hum.text),
                  'soil_moisture': double.tryParse(soil.text),
                  'rainfall': double.tryParse(rain.text),
                });
                if (context.mounted) Navigator.pop(context, true);
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(e.toString())));
                }
              }
            },
            child: const Text('သိမ်းမည်'),
          ),
        ],
      ),
    );
    temp.dispose();
    hum.dispose();
    soil.dispose();
    rain.dispose();
    if (result == true && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final canAdd = _fields?.isNotEmpty == true;
    return Scaffold(
      body: FarmPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FarmPageHeader(
              title: 'မိုးလေဝသနှင့် အာရုံခံကိရိယာ',
              description:
                  'လယ်ကွက်အလိုက် အပူချိန်၊ စိုထိုင်းဆနှင့် မိုးရေချိန်ကို စစ်ဆေးပါ။',
              action: FilledButton.icon(
                onPressed: canAdd ? _add : null,
                icon: const Icon(Icons.add),
                label: const Text('ဖတ်ချက်ထည့်မည်'),
              ),
            ),
            Expanded(
              child: _error != null
                  ? FarmErrorState(message: _error!, onRetry: _load)
                  : _readings == null
                  ? const FarmLoadingState()
                  : _fields?.isEmpty == true
                  ? const FarmEmptyState(
                      icon: Icons.landscape_outlined,
                      title: 'လယ်ကွက် အရင်ထည့်ပါ',
                      description:
                          'အာရုံခံ ဖတ်ချက်ကို ချိတ်ဆက်ရန် လယ်ကွက်တစ်ခု လိုအပ်ပါသည်။',
                    )
                  : _readings!.isEmpty
                  ? FarmEmptyState(
                      icon: Icons.sensors_outlined,
                      title: 'ဖတ်ချက် မရှိသေးပါ',
                      description:
                          'ရာသီဥတု သို့မဟုတ် အာရုံခံကိရိယာ ဖတ်ချက်များကို ထည့်သွင်းပါ။',
                      action: FilledButton.icon(
                        onPressed: _add,
                        icon: const Icon(Icons.add),
                        label: const Text('ဖတ်ချက်ထည့်မည်'),
                      ),
                    )
                  : _readingList(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _readingList(BuildContext context) {
    final recent = _readings!.take(50).toList().reversed.toList();
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _readings!.take(20).length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 4),
        itemBuilder: (context, index) {
          if (index == 0) {
            return FarmSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'အပူချိန် လမ်းကြောင်း',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'နောက်ဆုံးဖတ်ချက် ${recent.length} ခု',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 190,
                    child: LineChart(
                      LineChartData(
                        lineBarsData: [
                          LineChartBarData(
                            spots: [
                              for (var i = 0; i < recent.length; i++)
                                FlSpot(
                                  i.toDouble(),
                                  recent[i].temperature ?? 0,
                                ),
                            ],
                            isCurved: true,
                            color: const Color(0xFFB5682F),
                            barWidth: 3,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: const Color(
                                0xFFB5682F,
                              ).withValues(alpha: 0.10),
                            ),
                          ),
                        ],
                        titlesData: const FlTitlesData(show: false),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (_) => FlLine(
                            color: Theme.of(
                              context,
                            ).dividerColor.withValues(alpha: 0.5),
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          final reading = _readings![index - 1];
          return Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF397E7A,
                          ).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.sensors_outlined,
                          color: Color(0xFF397E7A),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          reading.fieldName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        reading.recordedAt,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _metric(
                        context,
                        'အပူချိန်',
                        '${reading.temperature ?? '-'} °C',
                      ),
                      _metric(
                        context,
                        'စိုထိုင်းဆ',
                        '${reading.humidity ?? '-'} %',
                      ),
                      _metric(
                        context,
                        'မြေစိုထိုင်းဆ',
                        '${reading.soilMoisture ?? '-'} %',
                      ),
                      _metric(
                        context,
                        'မိုးရေချိန်',
                        '${reading.rainfall ?? '-'} mm',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _metric(BuildContext context, String label, String value) => Container(
    constraints: const BoxConstraints(minWidth: 125),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: Theme.of(
        context,
      ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}
