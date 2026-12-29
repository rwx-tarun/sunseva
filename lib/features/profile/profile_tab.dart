import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import 'profile_form.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final app = context.watchApp;
    final user = app.user;
    if (user == null) return const SizedBox.shrink();
    final profile = app.profile;
    final name = (profile?.name ?? '').isNotEmpty ? profile!.name : user.name;
    final photo = user.photoUrl;
    final links = [
      (l.privacy, app.config.text('legal', 'privacyUrl')),
      (l.terms, app.config.text('legal', 'termsUrl')),
    ].where((e) => Uri.tryParse(e.$2)?.hasScheme ?? false);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(kGutter, 24, kGutter, 32),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: p.sunSoft,
                foregroundImage: photo == null ? null : NetworkImage(photo),
                onForegroundImageError: photo == null ? null : (_, _) {},
                child: Text(
                  name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                  style: context.type.headlineMedium,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: context.type.headlineMedium),
                    Text(user.email, style: context.type.bodySmall),
                    if (app.isAdmin)
                      Container(
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: p.sun,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          l.adminBadge,
                          style: context.type.labelSmall!.copyWith(
                            color: p.onSun,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Panel(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                Text(l.language, style: context.type.titleMedium),
                const LanguageSwitch(),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (!app.isAdmin && profile != null) ...[
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.phone, style: context.type.labelSmall),
                  Text('+91 ${profile.phone}', style: context.type.titleMedium),
                  const SizedBox(height: 14),
                  Text(l.address, style: context.type.labelSmall),
                  Text(profile.address, style: context.type.titleMedium),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const ProfileFormScreen(),
                      ),
                    ),
                    child: Text(l.editProfile),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          for (final (label, url) in links)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Pressable(
                onTap: () => openLink(context, Uri.parse(url)),
                child: Panel(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(label, style: context.type.titleMedium),
                      ),
                      Icon(Icons.north_east_rounded, size: 20, color: p.muted),
                    ],
                  ),
                ),
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: app.signOut,
              icon: const Icon(Icons.logout_rounded, size: 20),
              label: Text(l.signOut),
            ),
          ),
        ],
      ),
    );
  }
}
