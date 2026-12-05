import 'package:cropora/core/utils/user_display_name.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('userDisplayName', () {
    test('uses the saved name when available', () {
      expect(
        userDisplayName(
          isAuthenticated: true,
          displayName: '  Nimal Perera  ',
          email: 'nimal@example.com',
        ),
        'Nimal Perera',
      );
    });

    test('uses the email name when the saved name is missing', () {
      expect(
        userDisplayName(isAuthenticated: true, email: 'nimal@example.com'),
        'nimal',
      );
    });

    test('does not call a signed-in user a guest without account details', () {
      expect(userDisplayName(isAuthenticated: true), 'Farmer');
    });

    test('uses Guest when signed out', () {
      expect(userDisplayName(isAuthenticated: false), 'Guest');
    });
  });

  group('greetingForHour', () {
    test('changes greeting by time of day', () {
      expect(greetingForHour(11), 'Good morning');
      expect(greetingForHour(12), 'Good afternoon');
      expect(greetingForHour(17), 'Good evening');
      expect(greetingForHour(21), 'Good night');
    });
  });
}
