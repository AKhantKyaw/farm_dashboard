import 'package:flutter/material.dart';
import '../controllers/farm_controller.dart';
import '../models/models.dart';
import '../widgets/farm_ui.dart';

class FieldsScreen extends StatefulWidget {
  const FieldsScreen({super.key});

  @override
  State<FieldsScreen> createState() => _FieldsScreenState();
}

class _FieldsScreenState extends State<FieldsScreen> {
  final _controller = FarmController();
  List<Field>? _fields;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final f = await _controller.getFields();
      if (!mounted) return;
      setState(() {
        _fields = f;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _addEdit([Field? field]) async {
    final name = TextEditingController(text: field?.name ?? '');
    final acre = TextEditingController(
      text: field != null
          ? (field.sizeHectares * 2.47105).toStringAsFixed(2)
          : '',
    );
    final location = TextEditingController(text: field?.location ?? '');
    final soil = TextEditingController(text: field?.soilType ?? '');
    String landType = field?.landType ?? 'owned';

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(field == null ? 'လယ်ကွက်အသစ်' : 'လယ်ကွက်ပြင်မည်'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'အမည်'),
            ),
            TextField(
              controller: acre,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'ဧရိယာ (ဧက)'),
            ),
            DropdownButtonFormField<String>(
              initialValue: landType,
              decoration: const InputDecoration(labelText: 'မြေပိုင်ဆိုင်မှု'),
              items: const [
                DropdownMenuItem(value: 'owned', child: Text('ကိုယ်ပိုင်မြေ')),
                DropdownMenuItem(
                  value: 'leased_out',
                  child: Text('အခြားသူထံ ငှားပေးထားသောမြေ'),
                ),
              ],
              onChanged: (value) => landType = value ?? 'owned',
            ),
            TextField(
              controller: location,
              decoration: const InputDecoration(labelText: 'တည်နေရာ'),
            ),
            TextField(
              controller: soil,
              decoration: const InputDecoration(labelText: 'မြေအမျိုးအစား'),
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
                final data = {
                  'name': name.text,
                  'size_hectares':
                      (double.tryParse(acre.text) ?? 0) * 0.4046856,
                  'location': location.text.isEmpty ? null : location.text,
                  'soil_type': soil.text.isEmpty ? null : soil.text,
                  'land_type': landType,
                };
                if (field == null) {
                  await _controller.addField(data);
                } else {
                  await _controller.updateField(field.id, data);
                }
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
    name.dispose();
    acre.dispose();
    location.dispose();
    soil.dispose();
    if (result == true && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FarmPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FarmPageHeader(
              title: 'လယ်ကွက်များ',
              description:
                  'မြေဧရိယာနှင့် စိုက်ပျိုးရေးအချက်အလက်များကို စီမံပါ။',
              action: FilledButton.icon(
                onPressed: () => _addEdit(),
                icon: const Icon(Icons.add),
                label: const Text('လယ်ကွက်ထည့်မည်'),
              ),
            ),
            Expanded(
              child: _error != null
                  ? FarmErrorState(message: _error!, onRetry: _load)
                  : _fields == null
                  ? const FarmLoadingState()
                  : _fields!.isEmpty
                  ? FarmEmptyState(
                      icon: Icons.landscape_outlined,
                      title: 'လယ်ကွက် မရှိသေးပါ',
                      description:
                          'စိုက်ပျိုးရေးမှတ်တမ်း စတင်ရန် လယ်ကွက်တစ်ခု အရင်ထည့်ပါ။',
                      action: FilledButton.icon(
                        onPressed: () => _addEdit(),
                        icon: const Icon(Icons.add),
                        label: const Text('လယ်ကွက်ထည့်မည်'),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: _fields!.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 4),
                        itemBuilder: (context, index) {
                          final field = _fields![index];
                          final location = [field.location, field.soilType]
                              .whereType<String>()
                              .where((s) => s.isNotEmpty)
                              .join(' · ');
                          return Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 8,
                              ),
                              leading: _leadingIcon(
                                Icons.landscape_outlined,
                                const Color(0xFF397E7A),
                              ),
                              title: Text(
                                field.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: Text(
                                  '${(field.sizeHectares * 2.47105).toStringAsFixed(2)} ဧက  ·  ${field.landType == 'leased_out' ? 'အခြားသူထံ ငှားပေးထားသောမြေ' : 'ကိုယ်ပိုင်မြေ'}${location.isNotEmpty ? '  ·  $location' : ''}${field.plantingCount != null ? '\nစိုက်ခင်း ${field.plantingCount} ခု' : ''}',
                                ),
                              ),
                              trailing: PopupMenuButton<String>(
                                tooltip: 'လုပ်ဆောင်ချက်များ',
                                onSelected: (action) async {
                                  if (action == 'edit') {
                                    _addEdit(field);
                                  } else {
                                    await _controller.deleteField(field.id);
                                    if (mounted) _load();
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        Icon(Icons.edit_outlined),
                                        SizedBox(width: 12),
                                        Text('ပြင်ဆင်မည်'),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete_outline),
                                        SizedBox(width: 12),
                                        Text('ဖျက်မည်'),
                                      ],
                                    ),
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

  Widget _leadingIcon(IconData icon, Color color) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(13),
    ),
    child: Icon(icon, color: color),
  );
}
