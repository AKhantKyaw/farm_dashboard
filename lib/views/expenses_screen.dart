import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tesseract_ocr/ocr_engine_config.dart';
import 'package:tesseract_ocr/tesseract_ocr.dart';
import '../controllers/farm_controller.dart';
import '../models/models.dart';
import '../widgets/date_picker_field.dart';
import '../widgets/farm_ui.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  final _controller = FarmController();
  List<Expense>? _expenses;
  List<Field>? _fields;
  String? _error;
  bool _scanning = false;
  final money = NumberFormat('#,##0.00');
  static const _categories = {
    'seeds': 'မျိုးစေ့',
    'fertilizer': 'မြေသြဇာ',
    'labor': 'အလုပ်သမား',
    'fuel': 'လောင်စာ',
    'equipment': 'စက်ပစ္စည်း',
    'pesticide': 'ပိုးသတ်ဆေး',
    'other': 'အခြား',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final e = await _controller.getExpenses();
      final f = await _controller.getFields();
      if (!mounted) return;
      setState(() {
        _expenses = e;
        _fields = f;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _add() => _showExpenseEditor();

  Future<void> _scanReceipt() async {
    final canUseCamera =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            if (canUseCamera)
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('ကင်မရာဖြင့် ဓာတ်ပုံရိုက်မည်'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('ပြခန်းမှ ဘောင်ချာရွေးမည်'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      final image = await ImagePicker().pickImage(source: source);
      if (image == null || !mounted) return;
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
        _message(
          'ဤစက်တွင် ဘောင်ချာစာသားဖတ်ခြင်း မရနိုင်သေးပါ။ ပုံကို ဖုန်း သို့မဟုတ် ဝဘ်မှ ဖတ်ပါ။',
        );
        return;
      }
      setState(() => _scanning = true);
      final text = await TesseractOcr.extractText(
        image.path,
        config: const OCRConfig(
          language: 'mya+eng',
          engine: OCREngine.tesseract,
        ),
      );
      final drafts = _parseReceipt(text);
      if (!mounted) return;
      if (drafts.isEmpty) {
        _message(
          'စာသားနှင့် ပမာဏကို မဖတ်နိုင်ပါ။ ပိုရှင်းသောပုံဖြင့် ထပ်စမ်းပါ။',
        );
        return;
      }
      await _showExpenseEditor(drafts: drafts);
    } catch (e) {
      if (mounted) {
        _message(
          'ဘောင်ချာဖတ်၍ မရပါ — ${e.toString().replaceFirst('Exception: ', '')}',
        );
      }
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  List<_ExpenseDraft> _parseReceipt(String rawText) {
    final digitMap = {
      '၀': '0',
      '၁': '1',
      '၂': '2',
      '၃': '3',
      '၄': '4',
      '၅': '5',
      '၆': '6',
      '၇': '7',
      '၈': '8',
      '၉': '9',
    };
    final text = rawText.replaceAllMapped(
      RegExp('[၀-၉]'),
      (m) => digitMap[m[0]]!,
    );
    final result = <_ExpenseDraft>[];
    final skipped = RegExp(
      r'(subtotal|sub total|grand total|total|tax|vat|balance|cash|change|discount|ကျန်ငွေ|စုစုပေါင်း|လျှော့)',
      caseSensitive: false,
    );
    final amountPattern = RegExp(
      r'([0-9][0-9,]*(?:\.[0-9]{1,2})?)\s*(?:ကျပ်|ks\.?|mmk)?\s*$|(?:ကျပ်|ks\.?|mmk)\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)\s*$',
      caseSensitive: false,
    );
    for (final line in text.split(RegExp(r'[\r\n]+'))) {
      final cleaned = line.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (cleaned.isEmpty || skipped.hasMatch(cleaned)) continue;
      final match = amountPattern.firstMatch(cleaned);
      if (match == null) continue;
      final amountText = (match.group(1) ?? match.group(2)!).replaceAll(
        ',',
        '',
      );
      final amount = double.tryParse(amountText);
      if (amount == null || amount <= 0) continue;
      final name = cleaned
          .replaceRange(match.start, match.end, '')
          .trim()
          .replaceAll(RegExp(r'[:=\-–—]+$'), '')
          .trim();
      if (name.length < 2) continue;
      result.add(
        _ExpenseDraft(
          name: name,
          amount: amount,
          category: _guessCategory(name),
        ),
      );
    }
    return result.take(100).toList();
  }

  String _guessCategory(String name) {
    final n = name.toLowerCase();
    if (n.contains('seed') || n.contains('မျိုးစေ့')) {
      return 'seeds';
    }
    if (n.contains('fertil') || n.contains('မြေသြဇာ')) {
      return 'fertilizer';
    }
    if (n.contains('labor') ||
        n.contains('labour') ||
        n.contains('အလုပ်သမား')) {
      return 'labor';
    }
    if (n.contains('fuel') ||
        n.contains('diesel') ||
        n.contains('petrol') ||
        n.contains('ဆီ') ||
        n.contains('လောင်စာ')) {
      return 'fuel';
    }
    if (n.contains('equipment') ||
        n.contains('tool') ||
        n.contains('စက်') ||
        n.contains('ကိရိယာ')) {
      return 'equipment';
    }
    if (n.contains('pesticide') || n.contains('ပိုးသတ်ဆေး')) {
      return 'pesticide';
    }
    return 'other';
  }

  String _today() {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _showExpenseEditor({
    Expense? expense,
    List<_ExpenseDraft>? drafts,
  }) async {
    final isEditing = expense != null;
    final entries =
        drafts ??
        [
          _ExpenseDraft(
            name: expense?.description ?? '',
            amount: expense?.amount ?? 0,
            category: expense?.category ?? 'other',
          ),
        ];
    final date = TextEditingController(text: expense?.expenseDate ?? _today());
    int? fieldId = expense?.fieldId;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          scrollable: true,
          title: Text(
            isEditing
                ? 'ကုန်ကျစရိတ် ပြင်ဆင်ရန်'
                : drafts == null
                ? 'ကုန်ကျစရိတ်အသစ်'
                : 'ဘောင်ချာစစ်ဆေးရန်',
          ),
          content: SizedBox(
            width: 520,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (drafts != null) ...[
                  Text(
                    'ဖတ်တွေ့သော ${entries.length} ခုကို စစ်ဆေးပြီး လိုအပ်သလို ပြင်ပါ။',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                ],
                for (var index = 0; index < entries.length; index++)
                  _draftEditor(
                    entries,
                    entries[index],
                    index,
                    setDialogState,
                    allowRemove: entries.length > 1,
                  ),
                if (!isEditing)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => setDialogState(
                        () => entries.add(
                          _ExpenseDraft(name: '', amount: 0, category: 'other'),
                        ),
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text('အမျိုးအမည် ထပ်ထည့်မည်'),
                    ),
                  ),
                DatePickerField(controller: date, label: 'ရက်'),
                const SizedBox(height: 8),
                DropdownButtonFormField<int?>(
                  initialValue: fieldId,
                  decoration: const InputDecoration(
                    labelText: 'လယ်ကွက် (မထည့်လည်းရ)',
                  ),
                  items: [
                    const DropdownMenuItem<int?>(value: null, child: Text('—')),
                    ...(_fields ?? []).map(
                      (f) => DropdownMenuItem<int?>(
                        value: f.id,
                        child: Text(f.name),
                      ),
                    ),
                  ],
                  onChanged: (v) => fieldId = v,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('မလုပ်တော့ပါ'),
            ),
            FilledButton(
              onPressed: () async {
                if (date.text.isEmpty ||
                    entries.any(
                      (e) =>
                          e.name.text.trim().isEmpty ||
                          (double.tryParse(e.amount.text.replaceAll(',', '')) ??
                                  0) <=
                              0,
                    )) {
                  _message('အမျိုးအမည်နှင့် သုညထက်များသော ပမာဏကို ဖြည့်ပါ။');
                  return;
                }
                final payload = entries
                    .map(
                      (entry) => {
                        'category': entry.category,
                        'amount': double.parse(
                          entry.amount.text.replaceAll(',', ''),
                        ),
                        'expense_date': date.text,
                        'field_id': fieldId,
                        'description': entry.name.text.trim(),
                      },
                    )
                    .toList();
                try {
                  if (isEditing) {
                    await _controller.updateExpense(expense.id, payload.single);
                  } else {
                    await _controller.addExpenses(payload);
                  }
                  if (dialogContext.mounted) Navigator.pop(dialogContext, true);
                } catch (e) {
                  if (dialogContext.mounted) {
                    _message(e.toString().replaceFirst('Exception: ', ''));
                  }
                }
              },
              child: const Text('သိမ်းမည်'),
            ),
          ],
        ),
      ),
    );
    date.dispose();
    for (final entry in entries) {
      entry.dispose();
    }
    if (result == true && mounted) _load();
  }

  Widget _draftEditor(
    List<_ExpenseDraft> entries,
    _ExpenseDraft entry,
    int index,
    StateSetter setDialogState, {
    required bool allowRemove,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: entry.name,
                      maxLength: 255,
                      decoration: InputDecoration(
                        labelText: 'အမျိုးအမည် ${index + 1}',
                      ),
                    ),
                  ),
                  if (allowRemove)
                    IconButton(
                      tooltip: 'ဖယ်ရှားမည်',
                      onPressed: () => setDialogState(() {
                        entries.remove(entry);
                        entry.dispose();
                      }),
                      icon: const Icon(Icons.close),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: entry.amount,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'ပမာဏ (ကျပ်)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      initialValue: _categories.containsKey(entry.category)
                          ? entry.category
                          : 'other',
                      decoration: const InputDecoration(
                        labelText: 'အမျိုးအစား',
                      ),
                      items: _categories.entries
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.key,
                              child: Text(
                                c.value,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setDialogState(() => entry.category = v ?? 'other'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FarmPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FarmPageHeader(
              title: 'ကုန်ကျစရိတ်',
              description: 'ခြံအတွက် ထွေထွေကုန်ကျစရိတ်များကို မှတ်တမ်းတင်ပါ။',
              action: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _scanning ? null : _scanReceipt,
                    icon: _scanning
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.document_scanner_outlined),
                    label: Text(_scanning ? 'ဖတ်နေသည်…' : 'ဘောင်ချာဖတ်မည်'),
                  ),
                  FilledButton.icon(
                    onPressed: _fields == null ? null : _add,
                    icon: const Icon(Icons.add),
                    label: const Text('ကုန်ကျစရိတ်ထည့်မည်'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _error != null
                  ? FarmErrorState(message: _error!, onRetry: _load)
                  : _expenses == null
                  ? const FarmLoadingState()
                  : _expenses!.isEmpty
                  ? FarmEmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'ကုန်ကျစရိတ် မရှိသေးပါ',
                      description:
                          'မျိုးစေ့၊ လုပ်အားနှင့် အခြားအသုံးစရိတ်များကို မှတ်တမ်းတင်ပါ။',
                      action: FilledButton.icon(
                        onPressed: _add,
                        icon: const Icon(Icons.add),
                        label: const Text('မှတ်တမ်းထည့်မည်'),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: _expenses!.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(height: 4),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            final total = _expenses!.fold<double>(
                              0,
                              (sum, expense) => sum + expense.amount,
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
                                    _categoryIcon(
                                      Icons.account_balance_wallet_outlined,
                                      const Color(0xFFB5682F),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'မှတ်တမ်း ${_expenses!.length} ခု',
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
                                  ],
                                ),
                              ),
                            );
                          }
                          final expense = _expenses![index - 1];
                          final category =
                              {
                                'seeds': 'မျိုးစေ့',
                                'fertilizer': 'မြေသြဇာ',
                                'labor': 'အလုပ်သမား',
                                'fuel': 'လောင်စာ',
                                'equipment': 'စက်ပစ္စည်း',
                                'pesticide': 'ပိုးသတ်ဆေး',
                                'other': 'အခြား',
                              }[expense.category] ??
                              expense.category;
                          return Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 7,
                              ),
                              leading: _categoryIcon(
                                Icons.receipt_long_outlined,
                                const Color(0xFFB5682F),
                              ),
                              title: Text(
                                '${money.format(expense.amount)} ကျပ်',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: Text(
                                  '$category  ·  ${expense.expenseDate}${expense.fieldName != null ? '  ·  ${expense.fieldName}' : ''}${expense.description != null ? '\n${expense.description}' : ''}',
                                ),
                              ),
                              trailing: PopupMenuButton<String>(
                                tooltip: 'လုပ်ဆောင်ချက်များ',
                                onSelected: (action) async {
                                  if (action == 'edit') {
                                    await _showExpenseEditor(expense: expense);
                                  } else if (action == 'delete') {
                                    await _controller.deleteExpense(expense.id);
                                    if (mounted) _load();
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('ပြင်ဆင်မည်'),
                                  ),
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

  Widget _categoryIcon(IconData icon, Color color) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(13),
    ),
    child: Icon(icon, color: color),
  );
}

class _ExpenseDraft {
  final TextEditingController name;
  final TextEditingController amount;
  String category;

  _ExpenseDraft({
    required String name,
    required double amount,
    required this.category,
  }) : name = TextEditingController(text: name),
       amount = TextEditingController(
         text: amount == 0 ? '' : amount.toString(),
       );

  void dispose() {
    name.dispose();
    amount.dispose();
  }
}
