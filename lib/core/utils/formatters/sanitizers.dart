double sanitizeRating(double? value) =>
    (value != null && value.isFinite && value >= 0) ? value : 0.0;

int sanitizeNonNegativeInt(int? value) =>
    (value != null && value >= 0) ? value : 0;

int? sanitizePositiveInt(int? value) =>
    (value != null && value > 0) ? value : null;

List<String> cleanStringList(Iterable<String> values) =>
    List<String>.unmodifiable(
      values.map((value) => value.trim()).where((value) => value.isNotEmpty),
    );
