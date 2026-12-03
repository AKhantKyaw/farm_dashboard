import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../controllers/farm_controller.dart';
import '../models/models.dart';
import '../widgets/date_picker_field.dart';
import '../widgets/farm_ui.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final _controller = FarmController();
  List<Sale>? _sales;
  List<Planting>? _plantings;
  String? _error;
  final money = NumberFormat('#,##0.00');

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final s = await _controller.getSales();
      final p = await _controller.getPlantings();
      if (!mounted) return;
      setState(() {
        _sales = s;
        _plantings = p;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _add() async {
    final qty = TextEditingController();
    final price = TextEditingController();
    final now = DateTime.now();
    final date = TextEditingController(
      text:
          '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    );
    final buyer = TextEditingController();
    final notes = TextEditingController();
    int? plantingId;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('အရောင်းအသစ်'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<int?>(
              decoration: const InputDecoration(
                labelText: 'စိုက်ခင်း (မထည့်လည်းရ)',
              ),
              items: [
                const DropdownMenuItem<int?>(value: null, child: Text('—')),
                ...(_plantings ?? []).map(
                  (p) => DropdownMenuItem<int?>(
                    value: p.id,
                    child: Text('${p.cropVariety} — ${p.fieldName}'),
                  ),
                ),
              ],
              onChanged: (v) => plantingId = v,
            ),
            TextField(
              controller: qty,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'အရေအတွက် (ကီလိုဂရမ်)',
              ),
            ),
            TextField(
              controller: price,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'တစ်ကီလို ဈေးနှုန်း (ကျပ်)',
              ),
            ),
            DatePickerField(controller: date, label: 'ရောင်းသည့်ရက်'),
            TextField(
              controller: buyer,
              decoration: const InputDecoration(labelText: 'ဝယ်သူ'),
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
                await _controller.addSale({
                  'planting_id': plantingId,
                  'quantity_kg': double.tryParse(qty.text) ?? 0,
                  'price_per_kg': double.tryParse(price.text) ?? 0,
                  'sale_date': date.text,
                  'buyer': buyer.text.isEmpty ? null : buyer.text,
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
    qty.dispose();
    price.dispose();
    date.dispose();
    buyer.dispose();
    notes.dispose();
    if (result == true && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FarmPage(
        child: Column(
          children: [
            FarmPageHeader(
              title: 'ရောင်းရငွေ',
              description: 'ရောင်းချမှုနှင့် ဝင်ငွေမှတ်တမ်းများကို ကြည့်ရှုပါ။',
              action: FilledButton.icon(
                onPressed: _plantings == null ? null : _add,
                icon: const Icon(Icons.add),
                label: const Text('အရောင်းထည့်မည်'),
              ),
            ),
            Expanded(
              child: _error != null
                  ? FarmErrorState(message: _error!, onRetry: _load)
                  : _sales == null
                  ? const FarmLoadingState()
                  : _sales!.isEmpty
                  ? FarmEmptyState(
                      icon: Icons.payments_outlined,
                      title: 'အရောင်းမှတ်တမ်း မရှိသေးပါ',
                      description:
                          'သီးနှံရောင်းချမှုကို မှတ်တမ်းတင်ပြီး စုစုပေါင်းဝင်ငွေကို ခြေရာခံပါ။',
                      action: FilledButton.icon(
                        onPressed: _add,
                        icon: const Icon(Icons.add),
                        label: const Text('အရောင်းထည့်မည်'),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: _sales!.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(height: 4),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            final total = _sales!.fold<double>(
                              0,
                              (sum, sale) => sum + sale.total,
                            );
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: FarmSectionCard(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 18,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 46,
                                      height: 46,
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFF2D7854,
                                        ).withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: const Icon(
                                        Icons.payments_outlined,
                                        color: Color(0xFF2D7854),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'စုစုပေါင်း ဝင်ငွေ',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${money.format(total)} ကျပ်',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleLarge
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '${_sales!.length} ခု',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                          final sale = _sales![index - 1];
                          return Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 7,
                              ),
                              leading: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF2D7854,
                                  ).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: const Icon(
                                  Icons.payments_outlined,
                                  color: Color(0xFF2D7854),
                                ),
                              ),
                              title: Text(
                                '${money.format(sale.total)} ကျပ်',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: Text(
                                  '${sale.quantityKg} ကီလိုဂရမ်  ·  ${money.format(sale.pricePerKg)} ကျပ်/ကီလို\n${sale.saleDate}${sale.buyer != null ? '  ·  ${sale.buyer}' : ''}${sale.cropVariety != null ? '\n${sale.cropVariety}${sale.fieldName != null ? '  ·  ${sale.fieldName}' : ''}' : ''}',
                                ),
                              ),
                              trailing: PopupMenuButton<String>(
                                tooltip: 'လုပ်ဆောင်ချက်များ',
                                onSelected: (_) async {
                                  await _controller.deleteSale(sale.id);
                                  if (mounted) _load();
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('ဖျက်မည်'),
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
}
