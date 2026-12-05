String userDisplayName({
  required bool isAuthenticated,
  String? displayName,
  String? email,
}) {
  if (!isAuthenticated) return 'Guest';

  final savedName = displayName?.trim();
  if (savedName != null && savedName.isNotEmpty) return savedName;

  final emailName = email?.split('@').first.trim();
  if (emailName != null && emailName.isNotEmpty) return emailName;

  return 'Farmer';
}

String greetingForHour(int hour) {
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  if (hour < 21) return 'Good evening';
  return 'Good night';
}
