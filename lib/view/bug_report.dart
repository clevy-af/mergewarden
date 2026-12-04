import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mergewarden/utils/colors.dart';
import 'dart:convert';
import 'package:mergewarden/utils/constants.dart';
import 'package:mergewarden/utils/strings.dart';
import 'package:web/web.dart' as web;

enum BugReportMode { anonymousText, personalEmailMedia }
Future<void> showReportBugDialog(BuildContext context, ) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: ReportBugModal(),
      ),
    ),
  );
}

class ReportBugModal extends StatefulWidget {
  const ReportBugModal({super.key,});

  @override
  State<ReportBugModal> createState() => _ReportBugModalState();
}

class _ReportBugModalState extends State<ReportBugModal> {
  static const Color _bgParchment = Color(0xFFECE9E2);
  static const Color _surfaceCard = Color(0xFFF6F4EF);
  static const Color _sageButton = Color(0xFF6E8B63);
  static const Color _inkDark = Color(0xFF2B2E29);
  static const Color _inkMuted = Color(0xFF6F736B);
  static const Color _borderSoft = Color(0xFFD6D2C7);

  BugReportMode _mode = BugReportMode.anonymousText;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  bool _isSubmitting = false;
  String? _statusMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _descController.dispose();
    super.dispose();
  }

  String _formattedReportBody() {
    final desc = _descController.text.trim();
    final replyTo = _emailController.text.trim();
    return [
      'Bug Description:',
      desc.isEmpty ? '[Describe what happened]' : desc,
      '',
      '---',
      'App: Merge Warden',
      if (_mode == BugReportMode.personalEmailMedia && replyTo.isNotEmpty)
        'Reply Email: $replyTo',
      if (_mode == BugReportMode.personalEmailMedia)
        'Attachments: [Attach screenshot or video before sending]',
    ].join('\n');
  }

  Future<void> _handleSubmit() async {
    final description = _descController.text.trim();

    setState(() {
      _statusMessage = null;
      _isSubmitting = true;
    });

    if (_mode == BugReportMode.anonymousText) {
      if (description.isEmpty) {
        setState(() => _statusMessage = 'Please describe what happened before sending.');
        return;
      }

      final email = _emailController.text.trim();
      try {
        bool success = await sendBugReport(description, email);

        setState(() => _isSubmitting = false);

        if (success) {
          _descController.clear();
          _emailController.clear();
          if(mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Report sent to the caretaker! 🌿")),
            );
          }
        }
          setState(() {
            _statusMessage = 'Could not send report right now. Please try again.';
          });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _statusMessage = 'Network error while sending report. Try again or use Personal Email.';
        });
      } finally {
        if (mounted) setState(() => _isSubmitting = false);
      }
      return;
    }
    // Personal Email (+ Media) flow via mailto:
    final subject = Uri.encodeComponent('Merge Warden Bug Report (with Media)');
    final body = Uri.encodeComponent(_formattedReportBody());
    final mailUri = 'mailto:${sDeveloperEmail}subject=$subject&body=$body';

    web.window.open(mailUri);
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
    });
  }


  @override
  Widget build(BuildContext context) {
    final isEmailMode = _mode == BugReportMode.personalEmailMedia;

    return Container(
      decoration: BoxDecoration(
        color: _bgParchment,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(80),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Report a Bug',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: _inkDark,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Found a bug in the shed? Choose how you want to send it.',
                        style: TextStyle(fontSize: 13.5, color: _inkMuted, height: 1.35),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: _inkMuted),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Mode Selector: Anonymous (Text) vs Personal Email (+ Media)
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: _surfaceCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _borderSoft),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _ModeOptionTile(
                      selected: !isEmailMode,
                      icon: Icons.visibility_off_outlined,
                      title: 'Anonymous',
                      caption: 'Text only',
                      activeColor: _sageButton,
                      onTap: () => setState(() {
                        _mode = BugReportMode.anonymousText;
                        _statusMessage = null;
                      }),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _ModeOptionTile(
                      selected: isEmailMode,
                      icon: Icons.attach_file,
                      title: 'Personal Email',
                      caption: 'Screenshots & video',
                      activeColor: _sageButton,
                      onTap: () => setState(() {
                        _mode = BugReportMode.personalEmailMedia;
                        _statusMessage = null;
                      }),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Transparent Explanation Banner for Selected Mode
              Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _borderSoft),
              ),
              child:isEmailMode
                  ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sending from your email app.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _inkDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'For screenshots or screen recordings, use your email app to contact directly to developer.',
                    style: const TextStyle(fontSize: 12.5, color: _inkMuted, height: 1.35),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Standard formats: PNG, JPG, WEBP, MP4, MOV, WEBM (keep clips short for mail size limits).',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: _inkDark,
                    ),
                  ),
                ],
              )
                  : const Text(
                'Leave email blank to stay anonymous, add it if you’re open to follow-up questions.',
                style: TextStyle(fontSize: 12.5, color: _inkMuted, height: 1.35),
              ),
            ),
            const SizedBox(height: 12),

            // Optional / Reply Email Field
            if( !isEmailMode )
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(fontSize: 14, color: _inkDark),
              decoration: InputDecoration(
                filled: true,
                fillColor: _surfaceCard,
                hintText: 'Email (Optional)',
                hintStyle: const TextStyle(color: _inkMuted, fontSize: 13.5),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _borderSoft),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _sageButton, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Bug Description
            if( !isEmailMode )
            TextField(
              controller: _descController,
              maxLines: 4,
              style: const TextStyle(fontSize: 14, color: _inkDark),
              decoration: InputDecoration(
                filled: true,
                fillColor: _surfaceCard,
                hintText: 'Describe what happened, where, how often, etc...',
                hintStyle: const TextStyle(color: _inkMuted, fontSize: 13.5),
                contentPadding: const EdgeInsets.all(14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _borderSoft),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _sageButton, width: 1.5),
                ),
              ),
            ),

              const SizedBox(height: 14),

            if (_statusMessage != null) ...[
              Text(
                _statusMessage!,
                style: const TextStyle(
                  color: cRed,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
            ],

            // Primary CTA
            SizedBox(
              height: 46,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _handleSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _sageButton,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : Text(
                  isEmailMode ? 'Open Email App' : 'Send Anonymous Report',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeOptionTile extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String title;
  final String caption;
  final Color activeColor;
  final VoidCallback onTap;

  const _ModeOptionTile({
    required this.selected,
    required this.icon,
    required this.title,
    required this.caption,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? activeColor.withAlpha(80) : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: selected ? activeColor : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: selected ? const Color(0xFF2B2E29) : const Color(0xFF6F736B),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: selected ? const Color(0xFF2B2E29) : const Color(0xFF6F736B),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              caption,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: Color(0xFF6F736B)),
            ),
          ],
        ),
      ),
    );
  }
}
Future<bool> sendBugReport(String message, String contact) async {
  final url = Uri.parse('https://formspree.io/f/xeenedrl');

  final response = await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'message': message,
      'contact': contact,
      '_subject': 'Bug Reports',
    }),
  );

  return response.statusCode == 200;
}
class BugReportForm extends StatefulWidget {
  const BugReportForm({super.key});

  @override
  State<BugReportForm> createState() => _BugReportFormState();
}

class _BugReportFormState extends State<BugReportForm> {
  final _messageController = TextEditingController();
  final _contactController = TextEditingController();
  bool _isSending = false;

  void _submitForm() async {
    if (_messageController.text.isEmpty) return;

    setState(() => _isSending = true);

    bool success = await sendBugReport(
        _messageController.text,
        _contactController.text
    );

    setState(() => _isSending = false);

    if (success) {
      _messageController.clear();
      _contactController.clear();
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Report sent to the caretaker! 🌿")),
      );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SizedBox(
        height: MediaQuery.of(context).size.height*0.8,
        width: MediaQuery.of(context).size.width*0.4,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24,vertical: 18),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(mainAxisAlignment:MainAxisAlignment.end,children: [CloseButton()],),
              const Text("Report a Bug",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF4A5D4A))),
              const SizedBox(height: 8),
              const Text("Found a bug in the shed? Let us know. Do provide an email to ask follow-ups or more info. Discord users can utilise the dedicated server channel to provide more info and relevant screenshots.",
                  style: TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 20),

              // Contact Field
              TextField(
                controller: _contactController,
                decoration: _inputStyle("Email (Optional)"),
              ),
              const SizedBox(height: 16),

              // Message Field
              TextField(
                controller: _messageController,
                maxLines: 4,
                decoration: _inputStyle("Describe what happened, where, how often, etc..."),
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSending ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B8E6B),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: kBorderRadius15),
                    elevation: 0,
                  ),
                  child: _isSending
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("Send Report", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputStyle(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.all(16),
    );
  }
}