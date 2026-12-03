import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _controller = AuthController();
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _register = false;
  bool _busy = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_register) {
        await _controller.register(
          _name.text.trim(),
          _email.text.trim(),
          _password.text,
        );
      } else {
        await _controller.login(_email.text.trim(), _password.text);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final content = wide
        ? Row(
            children: [
              Expanded(flex: 5, child: _welcomePanel(context)),
              const SizedBox(width: 56),
              Expanded(flex: 4, child: _formCard(context)),
            ],
          )
        : _formCard(context);

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE9F0E7), Color(0xFFF7F8F3), Color(0xFFEAF1E7)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: wide ? 48 : 22,
                  vertical: 28,
                ),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _welcomePanel(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.agriculture_outlined,
              color: Colors.white,
              size: 34,
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'ပြောင်းဖူးခြံ စီမံခန့်ခွဲမှု',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: const Color(0xFF20352A),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'စိုက်ပျိုးမှု၊ ရောင်းချမှုနှင့် ခြံလုပ်ငန်းများကို တစ်နေရာတည်းတွင် မှတ်တမ်းတင်ပါ။',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              height: 1.6,
              color: const Color(0xFF536359),
            ),
          ),
          const SizedBox(height: 28),
          const _WelcomeFeature(
            icon: Icons.landscape_outlined,
            text: 'လယ်ကွက်နှင့် စိုက်ပျိုးမှု မှတ်တမ်းများ',
          ),
          const SizedBox(height: 14),
          const _WelcomeFeature(
            icon: Icons.account_balance_wallet_outlined,
            text: 'ဝင်ငွေ၊ ကုန်ကျစရိတ်နှင့် အမြတ်',
          ),
          const SizedBox(height: 14),
          const _WelcomeFeature(
            icon: Icons.sensors_outlined,
            text: 'ရာသီဥတုနှင့် အာရုံခံကိရိယာ အချက်အလက်',
          ),
        ],
      ),
    );
  }

  Widget _formCard(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _register ? 'အကောင့်ဖွင့်ရန်' : 'ပြန်လည်ကြိုဆိုပါသည်',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              _register
                  ? 'သင့်ခြံ၏ လုပ်ငန်းမှတ်တမ်းများကို စတင်စီမံပါ။'
                  : 'သင့်အကောင့်သို့ ဝင်ရောက်ပါ။',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 26),
            if (_register) ...[
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'အမည်',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'အမည် ဖြည့်ပါ'
                    : null,
              ),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(
                labelText: 'အီးမေးလ်',
                prefixIcon: Icon(Icons.mail_outline),
              ),
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) return 'အီးမေးလ် ဖြည့်ပါ';
                if (!email.contains('@') || !email.contains('.')) {
                  return 'အီးမေးလ်ပုံစံ မှန်ကန်စွာ ဖြည့်ပါ';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              autofillHints: _register
                  ? const [AutofillHints.newPassword]
                  : const [AutofillHints.password],
              onFieldSubmitted: (_) => _busy ? null : _submit(),
              decoration: InputDecoration(
                labelText: 'စကားဝှက်',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: _obscurePassword
                      ? 'စကားဝှက်ပြမည်'
                      : 'စကားဝှက်ဖျောက်မည်',
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (value) {
                final password = value ?? '';
                if (password.isEmpty) return 'စကားဝှက် ဖြည့်ပါ';
                if (_register && password.length < 6) {
                  return 'အနည်းဆုံး ၆ လုံး ဖြည့်ပါ';
                }
                return null;
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(_register ? 'အကောင့်ဖွင့်မည်' : 'ဝင်ရောက်မည်'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() {
                      _register = !_register;
                      _error = null;
                      _formKey.currentState?.reset();
                    }),
              child: Text(
                _register
                    ? 'အကောင့်ရှိပြီးသားလား? ဝင်ရောက်ပါ'
                    : 'အကောင့်အသစ်ဖွင့်မည်',
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _WelcomeFeature extends StatelessWidget {
  const _WelcomeFeature({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 21, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          text,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: const Color(0xFF34463B)),
        ),
      ),
    ],
  );
}
