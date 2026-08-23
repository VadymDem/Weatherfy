import 'package:flutter/material.dart';

class ScreenHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? trailing;

  const ScreenHeader({
    required this.title,
    this.trailing,
    super.key,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: [
        if (trailing != null)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: trailing!,
          ),
      ],
    );
  }
}