import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ui/api_message.dart';
import '../../core/ui/busy_indicator.dart';
import 'account_notifier.dart';

part 'login_screen_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
