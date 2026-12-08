import 'package:adeona_driver/core/utils/formatters.dart';
import 'package:adeona_driver/core/utils/json_parsers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final d = DateTime(2026, 11, 18, 14, 5);

  test('Sri Lanka formats', () {
    expect(AppFormat.date(d), '18/11/2026');
    expect(AppFormat.time(d), '02:05 PM');
    expect(AppFormat.lkr(12500), 'LKR 12,500.00');
    expect(AppFormat.km(1234.5), '1,234.5 km');
    expect(AppFormat.date(null), '-');
  });

  test('forgiving JSON parsers', () {
    expect(Json.dbl('12.5'), 12.5);
    expect(Json.integer('42'), 42);
    expect(Json.boolean('PASS'), true);
    expect(
      Json.unwrap({
        'data': [1],
      }),
      [1],
    );
    expect(Json.unwrap([1]), [1]);
  });
}
