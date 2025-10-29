import 'package:intl/intl.dart';

class TimeHelper {
  TimeHelper._();

  /// Format last seen time to readable string
  /// Examples:
  /// - "Online"
  /// - "Last seen just now"
  /// - "Last seen 5 minutes ago"
  /// - "Last seen today at 2:30 PM"
  /// - "Last seen yesterday at 9:15 AM"
  /// - "Last seen on 25/10 at 3:45 PM"
  static String formatLastSeen({
    required bool isOnline,
    DateTime? lastSeen,
  }) {
    if (isOnline) {
      return 'Online';
    }

    if (lastSeen == null) {
      return 'Offline';
    }

    final now = DateTime.now();
    final difference = now.difference(lastSeen);

    // Less than 1 minute
    if (difference.inSeconds < 60) {
      return 'Last seen just now';
    }

    // Less than 1 hour
    if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return 'Last seen $minutes ${minutes == 1 ? 'minute' : 'minutes'} ago';
    }

    // Today
    final today = DateTime(now.year, now.month, now.day);
    final lastSeenDate = DateTime(lastSeen.year, lastSeen.month, lastSeen.day);

    if (lastSeenDate == today) {
      final timeFormat = DateFormat('h:mm a');
      return 'Last seen today at ${timeFormat.format(lastSeen)}';
    }

    // Yesterday
    final yesterday = today.subtract(const Duration(days: 1));
    if (lastSeenDate == yesterday) {
      final timeFormat = DateFormat('h:mm a');
      return 'Last seen yesterday at ${timeFormat.format(lastSeen)}';
    }

    // This week (within 7 days)
    if (difference.inDays < 7) {
      final dayFormat = DateFormat('EEEE');
      final timeFormat = DateFormat('h:mm a');
      return 'Last seen on ${dayFormat.format(lastSeen)} at ${timeFormat.format(lastSeen)}';
    }

    // Older
    final dateFormat = DateFormat('d/M');
    final timeFormat = DateFormat('h:mm a');
    return 'Last seen on ${dateFormat.format(lastSeen)} at ${timeFormat.format(lastSeen)}';
  }

  /// Get a short status text (for list items)
  /// Examples:
  /// - "Online"
  /// - "5m ago"
  /// - "2h ago"
  /// - "Yesterday"
  /// - "25/10"
  static String getShortStatus({
    required bool isOnline,
    DateTime? lastSeen,
  }) {
    if (isOnline) {
      return 'Online';
    }

    if (lastSeen == null) {
      return 'Offline';
    }

    final now = DateTime.now();
    final difference = now.difference(lastSeen);

    // Less than 1 hour
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    }

    // Less than 24 hours
    if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    }

    // Yesterday
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final lastSeenDate = DateTime(lastSeen.year, lastSeen.month, lastSeen.day);

    if (lastSeenDate == yesterday) {
      return 'Yesterday';
    }

    // This week
    if (difference.inDays < 7) {
      return DateFormat('EEEE').format(lastSeen);
    }

    // Older
    return DateFormat('d/M').format(lastSeen);
  }
}
