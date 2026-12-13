/// "just now", "5 min ago", "2 h ago", "3 d ago" — without a package.
String formatAge(DateTime savedAt, {DateTime? now}) {
  final age = (now ?? DateTime.now()).difference(savedAt);
  if (age.inMinutes < 1) return 'just now';
  if (age.inHours < 1) return '${age.inMinutes} min ago';
  if (age.inDays < 1) return '${age.inHours} h ago';
  return '${age.inDays} d ago';
}
