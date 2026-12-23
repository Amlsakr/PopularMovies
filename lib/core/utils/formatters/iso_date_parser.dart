class ParsedIsoDate {
  const ParsedIsoDate({required this.year, this.month, this.day});

  final int year;
  final int? month;
  final int? day;

  static final RegExp _isoDatePattern = RegExp(
    r'^(\d{4})(?:-(\d{2})(?:-(\d{2}))?)?',
  );

  static ParsedIsoDate? tryParse(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    final match = _isoDatePattern.firstMatch(trimmed);
    if (match == null) return null;

    final year = int.tryParse(match.group(1)!);
    if (year == null) return null;
    final month = match.group(2) != null ? int.tryParse(match.group(2)!) : null;
    final day = match.group(3) != null ? int.tryParse(match.group(3)!) : null;
    final validMonth = (month != null && month >= 1 && month <= 12)
        ? month
        : null;
    final validDay = (validMonth != null && day != null && day >= 1 && day <= 31)
        ? day
        : null;
    return ParsedIsoDate(year: year, month: validMonth, day: validDay);
  }
}

String? extractIsoYear(String? raw) =>
    ParsedIsoDate.tryParse(raw)?.year.toString().padLeft(4, '0');
