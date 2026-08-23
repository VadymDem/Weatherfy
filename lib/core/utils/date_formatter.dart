import 'package:intl/intl.dart';

String formatLastUpdate(DateTime fetchedAt) {
  final now = DateTime.now();
  final difference = now.difference(fetchedAt);

  if (difference.isNegative || difference.inSeconds < 90) {
    return 'зараз';
  }

  if (difference.inMinutes < 60) {
    return '${difference.inMinutes} хв. тому';
  }

  return DateFormat('HH:mm').format(fetchedAt);
}