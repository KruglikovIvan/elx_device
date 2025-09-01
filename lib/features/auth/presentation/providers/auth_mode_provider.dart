import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AuthMode { email, login }

final authModeProvider = StateProvider<AuthMode>((_) => AuthMode.email);