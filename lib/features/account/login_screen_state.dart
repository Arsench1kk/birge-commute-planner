part of 'login_screen.dart';

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_form.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();
    await context.read<AccountNotifier>().signIn(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountNotifier>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: _body(context, account),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, AccountNotifier account) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: Image.asset('assets/brand/passenger.png', width: 72, height: 72),
      ),
      const SizedBox(height: 16),
      Text(
        'BIRGE Commute Planner',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 8),
      const Text('Соберите своё расписание поездок по Алматы.'),
      const SizedBox(height: 24),
      ..._fields(account.busy),
      if (account.error case final error?)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            apiMessage(error),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: account.busy ? null : _login,
        child: account.busy ? const BusyIndicator() : const Text('Войти'),
      ),
      const SizedBox(height: 12),
      Text(
        'Демовход: commute@example.com / birge2026',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );

  List<Widget> _fields(bool busy) => [
    TextFormField(
      controller: _email,
      enabled: !busy,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'Электронная почта'),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator: (value) =>
          RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value?.trim() ?? '')
          ? null
          : 'Введите адрес электронной почты',
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _password,
      enabled: !busy,
      obscureText: true,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _login(),
      decoration: const InputDecoration(labelText: 'Пароль'),
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator: (value) =>
          (value?.length ?? 0) < 6 ? 'Введите не менее шести символов' : null,
    ),
  ];
}
