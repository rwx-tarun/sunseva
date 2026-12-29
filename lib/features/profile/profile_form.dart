import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/models.dart';

/// Name, mobile and address. Shown once after first sign-in, and again from
/// the profile tab.
class ProfileFormScreen extends StatefulWidget {
  const ProfileFormScreen({super.key, this.firstTime = false});

  final bool firstTime;

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final app = context.app;
    final p = app.profile;
    _name = TextEditingController(text: p?.name ?? app.user?.name ?? '');
    _phone = TextEditingController(text: p?.phone ?? '');
    _address = TextEditingController(text: p?.address ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final app = context.app;
    setState(() => _busy = true);
    try {
      await app.repo.saveProfile(
        app.user!,
        Profile(
          name: _name.text.trim(),
          phone: _phone.text,
          address: _address.text.trim(),
          lang: app.lang,
        ),
      );
      if (!mounted || widget.firstTime) return;
      toast(context, context.l10n.saved);
      Navigator.pop(context);
    } catch (e) {
      debugPrint('Profile save failed: $e');
      if (mounted) toast(context, context.l10n.saveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: widget.firstTime ? null : Text(l.editProfile),
        actions: [
          if (widget.firstTime)
            TextButton(onPressed: context.app.signOut, child: Text(l.signOut)),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 24),
          children: [
            if (widget.firstTime) ...[
              Reveal(
                child: Text(l.setupTitle, style: context.type.headlineLarge),
              ),
              const SizedBox(height: 6),
              Reveal(
                index: 1,
                child: Text(
                  l.setupBody,
                  style: context.type.bodyLarge!.copyWith(
                    color: context.palette.muted,
                  ),
                ),
              ),
              const SizedBox(height: 28),
            ],
            Reveal(
              index: 2,
              child: TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                inputFormatters: [LengthLimitingTextInputFormatter(80)],
                decoration: InputDecoration(labelText: l.name),
                validator: (v) => v!.trim().isEmpty ? l.nameError : null,
              ),
            ),
            const SizedBox(height: 14),
            Reveal(
              index: 3,
              child: TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: InputDecoration(
                  labelText: l.phone,
                  prefixText: '+91  ',
                ),
                validator: (v) =>
                    RegExp(r'^[6-9]\d{9}$').hasMatch(v!) ? null : l.phoneError,
              ),
            ),
            const SizedBox(height: 14),
            Reveal(
              index: 4,
              child: TextFormField(
                controller: _address,
                minLines: 3,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                autofillHints: const [AutofillHints.fullStreetAddress],
                inputFormatters: [LengthLimitingTextInputFormatter(300)],
                decoration: InputDecoration(
                  labelText: l.address,
                  alignLabelWithHint: true,
                ),
                validator: (v) => v!.trim().isEmpty ? l.addressError : null,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAction(
        child: BusyButton(label: l.save, busy: _busy, onPressed: _save),
      ),
    );
  }
}

/// Keeps the main action above the keyboard and the gesture bar.
class BottomAction extends StatelessWidget {
  const BottomAction({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(kGutter, 10, kGutter, 0),
        child: Row(children: [Expanded(child: child)]),
      ),
    ),
  );
}
