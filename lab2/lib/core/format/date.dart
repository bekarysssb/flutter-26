const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "12 Dec 2026" — without the intl package.
String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';
