import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../app/config/constants.dart';

class ContactController extends GetxController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  final messageCtrl = TextEditingController();
  final sending = false.obs;
  final canSubmit = false.obs;

  @override
  void onInit() {
    super.onInit();
    nameCtrl.addListener(_validateReactive);
    phoneCtrl.addListener(_validateReactive);
    emailCtrl.addListener(_validateReactive);
    messageCtrl.addListener(_validateReactive);
    _validateReactive();
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
    amountCtrl.dispose();
    messageCtrl.dispose();
    super.onClose();
  }

  bool isValidEmail(String value) {
    final r = RegExp(r"^[^\s@]+@[^\s@]+\.[^\s@]+$");
    return r.hasMatch(value);
  }

  void _validateReactive() {
    final nameOk = nameCtrl.text.trim().isNotEmpty;
    final digitsOnly = phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    final phoneOk = digitsOnly.length >= 10;
    final emailText = emailCtrl.text.trim();
    final emailOk = emailText.isEmpty || isValidEmail(emailText);
    canSubmit.value = nameOk && phoneOk && emailOk;
  }

  Future<void> submit() async {
    final form = formKey.currentState;
    if (form == null) return;
    if (!form.validate()) return;
    sending.value = true;
    final message = _buildMessage();
    final url = 'https://wa.me/${AppConfig.whatsappPhone}?text=$message';
    await launchUrlString(url, webOnlyWindowName: '_blank');
    sending.value = false;
  }

  String _buildMessage() {
    final text = 'New Transfer Inquiry\nName: ${nameCtrl.text}\nPhone: ${phoneCtrl.text}\nEmail: ${emailCtrl.text}\nAmount: ${amountCtrl.text}\nMessage: ${messageCtrl.text}';
    return Uri.encodeComponent(text);
  }
}
