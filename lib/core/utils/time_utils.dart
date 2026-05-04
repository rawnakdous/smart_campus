import 'package:intl/intl.dart';

String relativeTime(DateTime from) {
  final now = DateTime.now();
  final diff = now.difference(from);
  if (diff.inMinutes < 60) {
    final minutes = diff.inMinutes <= 0 ? 1 : diff.inMinutes;
    return '$minutes min ago';
  }
  if (diff.inHours < 24) {
    return '${diff.inHours} hour${diff.inHours > 1 ? 's' : ''} ago';
  }
  return '${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
}

String dayRange(DateTime start, DateTime end) {
  final formatter = DateFormat('MMM d');
  return '${formatter.format(start)}-${DateFormat('d').format(end)}';
}

