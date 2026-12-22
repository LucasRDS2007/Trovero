import 'package:flutter/widgets.dart';

/// Estado e ações da tela de criar conta.
class SignUpController extends ChangeNotifier {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController name = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController password = TextEditingController();

  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  /// Os erros só aparecem depois da primeira tentativa de criar a conta; daí em
  /// diante, somem conforme a pessoa corrige.
  AutovalidateMode get autovalidateMode => _autovalidateMode;

  /// Cria a conta. Retorna `true` se os dados são válidos.
  ///
  /// Provisório: até a etapa de conta e sincronização, nada é salvo.
  bool signUp() {
    if (formKey.currentState!.validate()) return true;

    _autovalidateMode = AutovalidateMode.onUserInteraction;
    notifyListeners();
    return false;
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }
}
