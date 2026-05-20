import 'package:flutter/material.dart';
import 'supabase_service.dart';

class SendMailScreen extends StatefulWidget {
  final dynamic message;

  const SendMailScreen({
    super.key,
    required this.message,
  });

  @override
  State<SendMailScreen> createState() => _SendMailScreenState();
}

class _SendMailScreenState extends State<SendMailScreen> {
  late final TextEditingController subjectController;
  late final TextEditingController bodyController;

  bool loading = false;

  @override
  void initState() {
    super.initState();

    subjectController = TextEditingController(
      text: 'AUTO-PSG+EventNet Bilgilendirme',
    );

    bodyController = TextEditingController(
      text:
          'Merhaba ${widget.message['full_name']},\n\nAUTO-PSG+EventNet projemizle ilgili bizimle iletişime geçtiğiniz için teşekkür ederiz.\n\nTalebiniz tarafımıza ulaşmıştır. Size en kısa sürede dönüş sağlayacağız.\n\nİyi günler dileriz.',
    );
  }

  Future<void> sendMail() async {
    setState(() {
      loading = true;
    });

    try {
      final email = widget.message['email'].toString().trim().toLowerCase();

      final html = '''
        <div style="font-family: Arial, sans-serif; line-height: 1.6;">
          ${bodyController.text.split('\n').map((line) => '<p>$line</p>').join()}
        </div>
      ''';

      await SupabaseService.client.functions.invoke(
        'send-email',
        body: {
          'to': email,
          'subject': subjectController.text,
          'html': html,
        },
      );

      await SupabaseService.client.from('email_logs').insert({
        'contact_message_id': widget.message['id'],
        'recipient_email': email,
        'subject': subjectController.text,
        'body': bodyController.text,
        'status': 'sent',
      });

      await SupabaseService.client
          .from('contact_messages')
          .update({'status': 'contacted'})
          .eq('id', widget.message['id']);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mail başarıyla gönderildi.')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Mail gönderilemedi: $e')),
      );
    }

    setState(() {
      loading = false;
    });
  }

  @override
  void dispose() {
    subjectController.dispose();
    bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final email = widget.message['email'] ?? '-';

    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      appBar: AppBar(
        backgroundColor: const Color(0xFF020617),
        foregroundColor: Colors.white,
        title: const Text('Mail Gönder'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Kullanıcıya Dönüş Yap',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'Alıcı: $email',
                style: const TextStyle(
                  color: Color(0xFF60A5FA),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 28),

              _MailInput(
                controller: subjectController,
                hint: 'Mail konusu',
              ),

              const SizedBox(height: 14),

              _MailInput(
                controller: bodyController,
                hint: 'Mail içeriği',
                maxLines: 9,
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: loading ? null : sendMail,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFF1E3A8A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    loading ? 'Gönderiliyor...' : 'Mail Gönder',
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

class _MailInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;

  const _MailInput({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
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