import 'package:flutter_test/flutter_test.dart';
import 'package:trips/core/format/age.dart';

void main() {
  test('the stale banner age is formatted without a package', () {
    final now = DateTime(2026, 12, 12, 12);
    expect(formatAge(now, now: now), 'just now');
    expect(
      formatAge(now.subtract(const Duration(minutes: 5)), now: now),
      '5 min ago',
    );
    expect(
      formatAge(now.subtract(const Duration(hours: 2)), now: now),
      '2 h ago',
    );
    expect(
      formatAge(now.subtract(const Duration(days: 3)), now: now),
      '3 d ago',
    );
  });
}
