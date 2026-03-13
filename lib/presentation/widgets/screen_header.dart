import 'package:flutter/material.dart';

/// Единый заголовок для всех основных экранов.
/// Использует стандартный AppBar — как в экране настроек.
class ScreenHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  /// Дополнительный виджет справа (например, кнопка обновления)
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