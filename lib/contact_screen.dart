import 'package:flutter/material.dart';
import 'supabase_service.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final organizationController = TextEditingController();
  final messageController = TextEditingController();

  bool loading = false;

  Future<void> submitForm() async {
    if (fullNameController.text.isEmpty ||
        emailController.text.isEmpty ||
        messageController.text.isEmpty) {
      showMessage('Lütfen zorunlu alanları doldurun.');
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      final response = await SupabaseService.client
          .from('contact_messages')
          .insert({
            'full_name': fullNameController.text,
            'email': emailController.text.trim().toLowerCase(),
            'organization': organizationController.text,
            'message': messageController.text,
          })
          .select()
          .single();

      const subject = 'AUTO-PSG+EventNet Talebiniz Alındı';

      final html = '''
        <div style="font-family: Arial, sans-serif; line-height: 1.6;">
          <h2>Talebiniz Alındı</h2>
          <p>Merhaba ${fullNameController.text},</p>
          <p>AUTO-PSG+EventNet projemizle ilgili bizimle iletişime geçtiğiniz için teşekkür ederiz.</p>
          <p>Mesajınız tarafımıza ulaşmıştır. Size en kısa sürede dönüş sağlayacağız.</p>
          <br />
          <p>İyi günler dileriz.</p>
          <p><strong>AUTO-PSG+EventNet Ekibi</strong></p>
        </div>
      ''';

      await SupabaseService.client.functions.invoke(
        'send-email',
        body: {
          'to': emailController.text.trim().toLowerCase(),
          'subject': subject,
          'html': html,
        },
      );

      await SupabaseService.client.from('email_logs').insert({
        'contact_message_id': response['id'],
        'recipient_email': emailController.text,
        'subject': subject,
        'body': messageController.text,
        'status': 'sent',
      });

      fullNameController.clear();
      emailController.clear();
      organizationController.clear();
      messageController.clear();

      showMessage('Talebiniz başarıyla gönderildi.');
    } catch (e) {
      showMessage('Bir hata oluştu: $e');
    }

    setState(() {
      loading = false;
    });
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    organizationController.dispose();
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        backgroundColor: const Color(0xFF020617),
        foregroundColor: Colors.white,
        title: const Text('Demo Talebi'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'İletişim Formu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Formu doldurun, talebiniz web admin paneline düşsün ve size otomatik bilgilendirme maili gitsin.',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),

              _Input(
                controller: fullNameController,
                hint: 'Adınız Soyadınız',
              ),
              const SizedBox(height: 14),

              _Input(
                controller: emailController,
                hint: 'E-posta Adresiniz',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),

              _Input(
                controller: organizationController,
                hint: 'Kurum / Organizasyon',
              ),
              const SizedBox(height: 14),

              _Input(
                controller: messageController,
                hint: 'Mesajınız',
                maxLines: 5,
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: loading ? null : submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFF1E3A8A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    loading ? 'Gönderiliyor...' : 'Gönder',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Input extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;

  const _Input({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFF0F172A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF1E293B)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF1E293B)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
        ),
      ),
    );
  }
}