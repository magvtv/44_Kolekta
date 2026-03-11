class HypeManager {
  static bool isHypeActive(DateTime start, DateTime end) {
    final now = DateTime.now();
    return now.isAfter(start) && now.isBefore(end);
  }

  static String getHypeMessage(DateTime end) {
    final now = DateTime.now();
    final difference = end.difference(now);

    if (difference.isNegative) {
      return 'ENDED';
    } else if (difference.inDays > 3) {
      return '${difference.inDays} DAYS LEFT';
    } else if (difference.inHours > 12) {
      return '${difference.inHours}H LEFT';
    } else {
      return '${difference.inMinutes}M LEFT';
    }
  }

  static String getHypeColor(DateTime end) {
    final difference = end.difference(DateTime.now());

    if (difference.inDays > 3) {
      return '0xFF00E5FF'; // Cyan
    } else if (difference.inHours > 12) {
      return '0xFFFFA500'; // Orange
    } else {
      return '0xFFD50000'; // Red
    }
  }
}