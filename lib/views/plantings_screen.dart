import 'package:flutter/material.dart';
import '../controllers/farm_controller.dart';
import '../models/models.dart';
import '../widgets/date_picker_field.dart';
import '../widgets/farm_ui.dart';

class PlantingsScreen extends StatefulWidget {
  const PlantingsScreen({super.key});

  @override
  State<PlantingsScreen> createState() => _PlantingsScreenState();
}

class _PlantingsScreenState extends State<PlantingsScreen> {
  final _controller = FarmController();
  List<Planting>? _plantings;
  List<Field>? _fields;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await _controller.getPlantings();
      final f = await _controller.getFields();
      if (!mounted) return;
      setState(() {
        _plantings = p;
        _fields = f;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'growing':
        return const Color(0xFF3B8258);
      case 'harvested':
        return const Color(0xFF3E6FA1);
      case 'failed':
        return const Color(0xFFB44F48);
      default:
        return const Color(0xFFAE7628);
    }
  }

  Future<void> _add() async {
    final variety = TextEditingController();
    final today = DateTime.now();
    final plantDate = TextEditingController(
      text:
          '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}',
    );
    final harvestDate = TextEditingController();
    final notes = TextEditingController();
    int? fieldId;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('စိုက်ခင်းအသစ်'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<int>(
              initialValue: fieldId,
              decoration: const InputDecoration(labelText: 'လယ်ကွက်'),
              items: (_fields ?? [])
                  .map(
                    (f) => DropdownMenuItem(value: f.id, child: Text(f.name)),
                  )
                  .toList(),
              onChanged: (v) => fieldId = v,
            ),
            TextField(
              controller: variety,
              decoration: const InputDecoration(labelText: 'သီးနှံအမျိုးအစား'),
            ),
            DatePickerField(controller: plantDate, label: 'စိုက်ပျိုးသည့်ရက်'),
            DatePickerField(
              controller: harvestDate,
              label: 'ခန့်မှန်း ရိတ်သိမ်းရက်',
            ),
            TextField(
              controller: notes,
              decoration: const InputDecoration(labelText: 'မှတ်စု'),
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
                await _controller.addPlanting({
                  'field_id': fieldId,
                  'crop_variety': variety.text,
                  'planting_date': plantDate.text,
                  'expected_harvest_date': harvestDate.text.isEmpty
                      ? null
                      : harvestDate.text,
                  'status': 'planned',
                  'notes': notes.text.isEmpty ? null : notes.text,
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
    variety.dispose();
    plantDate.dispose();
    harvestDate.dispose();
    notes.dispose();
    if (result == true && mounted) _load();
  }

  Future<void> _setStatus(Planting p) async {
    final status = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('${p.cropVariety} — အခြေအနေပြောင်းမည်'),
        children: ['growing', 'harvested', 'failed']
            .map(
              (s) => SimpleDialogOption(
                onPressed: () => Navigator.pop(context, s),
                child: Text(
                  {
                        'growing': 'ကြီးထွားဆဲ',
                        'harvested': 'ရိတ်သိမ်းပြီး',
                        'failed': 'မအောင်မြင်',
                      }[s] ??
                      s.toUpperCase(),
                ),
              ),
            )
            .toList(),
      ),
    );
    if (!mounted) return;
    if (status == 'harvested') {
      final today = DateTime.now();
      final selectedDate = await showDatePicker(
        context: context,
        initialDate: DateTime.tryParse(p.harvestDate ?? '') ?? today,
        firstDate: DateTime(1900),
        lastDate: DateTime(2100),
      );
      if (selectedDate == null) return;
      final harvest =
          '${selectedDate.year.toString().padLeft(4, '0')}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
      await _controller.updatePlanting(p.id, {
        'status': status,
        'harvest_date': harvest,
      });
      _load();
    } else if (status != null) {
      await _controller.updatePlanting(p.id, {'status': status});
      _load();
    }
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
              title: 'စိုက်ခင်းများ',
              description:
                  'စိုက်ပျိုးမှုအခြေအနေနှင့် ရိတ်သိမ်းမည့်ရက်များကို ခြေရာခံပါ။',
              action: FilledButton.icon(
                onPressed: canAdd ? _add : null,
                icon: const Icon(Icons.add),
                label: const Text('စိုက်ခင်းထည့်မည်'),
              ),
            ),
            Expanded(
              child: _error != null
                  ? FarmErrorState(message: _error!, onRetry: _load)
                  : _plantings == null
                  ? const FarmLoadingState()
                  : _fields?.isEmpty == true
                  ? const FarmEmptyState(
                      icon: Icons.landscape_outlined,
                      title: 'လယ်ကွက် အရင်ထည့်ပါ',
                      description:
                          'စိုက်ခင်းမှတ်တမ်းတင်ရန် အနည်းဆုံးလယ်ကွက်တစ်ခု လိုအပ်ပါသည်.',
                    )
                  : _plantings!.isEmpty
                  ? FarmEmptyState(
                      icon: Icons.grass_outlined,
                      title: 'စိုက်ခင်း မရှိသေးပါ',
                      description: 'စိုက်ပျိုးမှုမှတ်တမ်းကို စတင်ထည့်သွင်းပါ။',
                      action: FilledButton.icon(
                        onPressed: _add,
                        icon: const Icon(Icons.add),
                        label: const Text('စိုက်ခင်းထည့်မည်'),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: _plantings!.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 4),
                        itemBuilder: (context, index) {
                          final planting = _plantings![index];
                          final statusColor = _statusColor(planting.status);
                          final statusLabel =
                              {
                                'planned': 'စီစဉ်ထား',
                                'growing': 'ကြီးထွားဆဲ',
                                'harvested': 'ရိတ်သိမ်းပြီး',
                                'failed': 'မအောင်မြင်',
                              }[planting.status] ??
                              planting.status;
                          return Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 8,
                              ),
                              leading: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Icon(
                                  Icons.grass_outlined,
                                  color: statusColor,
                                ),
                              ),
                              title: Text(
                                planting.cropVariety,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${planting.fieldName}  ·  စိုက်ရက် ${planting.plantingDate}',
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        _statusBadge(statusLabel, statusColor),
                                        if (planting.expectedHarvestDate !=
                                            null)
                                          Text(
                                            'ခန့်မှန်းရိတ်သိမ်း ${planting.expectedHarvestDate}',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodySmall,
                                          ),
                                        if (planting.harvestDate != null)
                                          Text(
                                            'ရိတ်သိမ်းပြီး ${planting.harvestDate}',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodySmall,
                                          ),
                                        if (planting.yieldKg != null)
                                          Text(
                                            'အထွက် ${planting.yieldKg} ကီလိုဂရမ်',
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodySmall,
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              trailing: PopupMenuButton<String>(
                                tooltip: 'လုပ်ဆောင်ချက်များ',
                                onSelected: (action) async {
                                  if (action == 'status') {
                                    _setStatus(planting);
                                  } else {
                                    await _controller.deletePlanting(
                                      planting.id,
                                    );
                                    if (mounted) _load();
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'status',
                                    child: Text('အခြေအနေပြောင်းမည်'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('စိုက်ခင်းဖျက်မည်'),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
    ),
  );
}
