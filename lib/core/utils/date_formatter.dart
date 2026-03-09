import 'package:intl/intl.dart';

String formatLastUpdate(DateTime fetchedAt) {
  final now = DateTime.now();
  final difference = now.difference(fetchedAt);

  // Если разница отрицательная (телефон отстает от сервера)
  // или прошло меньше полутора минут
  if (difference.isNegative || difference.inSeconds < 90) {
    return 'только что';
  }

  if (difference.inMinutes < 60) {
    return '${difference.inMinutes} мин. назад';
  }

  // Для более старых данных можно добавить часы
  return DateFormat('HH:mm').format(fetchedAt);
}