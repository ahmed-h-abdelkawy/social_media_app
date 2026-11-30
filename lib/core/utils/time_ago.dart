import 'package:intl/intl.dart';

String shortTimeAgo(DateTime time, {DateTime? now}) {
  final difference = (now ?? DateTime.now()).difference(time);

  if (difference.inMinutes < 1) return 'now';
  if (difference.inMinutes < 60) return '${difference.inMinutes}m';
  if (difference.inHours < 24) return '${difference.inHours}h';
  return '${difference.inDays}d';
}

String formatPostTime(DateTime time, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final local = time.toLocal();
  final difference = current.difference(local);

  if (difference.inMinutes < 1) return 'Just now';

  if (difference.inMinutes < 60) {
    return '${difference.inMinutes} min ago';
  }

  if (difference.inHours < 24) {
    final hours = difference.inHours;
    return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
  }

  final days = DateTime.utc(
    current.year,
    current.month,
    current.day,
  ).difference(DateTime.utc(local.year, local.month, local.day)).inDays;

  final clock = DateFormat.jm().format(local);

  if (days == 1) return 'Yesterday at $clock';
  if (days < 7) return '${DateFormat.EEEE().format(local)} at $clock';
  if (local.year == current.year) {
    return '${DateFormat.MMMd().format(local)} at $clock';
  }
  return DateFormat.yMMMd().format(local);
}
