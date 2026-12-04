import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class GreetingHeader extends StatelessWidget {
  final String userName;
  final String businessName;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onNotificationTap;
  final int notificationCount;

  const GreetingHeader({
    super.key,
    required this.userName,
    required this.businessName,
    this.onAvatarTap,
    this.onNotificationTap,
    this.notificationCount = 0,
  });

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat pagi';
    if (h < 15) return 'Selamat siang';
    if (h < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  String get _initial => userName.trim().isEmpty ? '?' : userName.trim()[0].toUpperCase();

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$_greeting, $userName', style: text.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(businessName, style: text.headlineSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton.outlined(
          tooltip: 'Pemberitahuan',
          onPressed: onNotificationTap,
          style: IconButton.styleFrom(
            side: BorderSide(color: pal.line),
            backgroundColor: pal.surface,
            minimumSize: const Size(46, 46),
          ),
          icon: Badge(
            isLabelVisible: notificationCount > 0,
            label: Text('$notificationCount'),
            child: const Icon(Icons.notifications_outlined, size: 22),
          ),
        ),
        const SizedBox(width: 8),
        Tooltip(
          message: 'Buka akun',
          child: Material(
            color: pal.primary,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onAvatarTap,
              child: SizedBox(
                width: 46,
                height: 46,
                child: Center(
                  child: Text(
                    _initial,
                    style: TextStyle(color: pal.onPrimary, fontWeight: FontWeight.w700, fontSize: 18),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
