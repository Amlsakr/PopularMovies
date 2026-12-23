import 'package:equatable/equatable.dart';

class PendingRequestToken extends Equatable {
  const PendingRequestToken({required this.token, required this.expiresAtRaw});

  final String token;
  final String expiresAtRaw;

  DateTime? get expiresAt {
    final trimmed = expiresAtRaw.trim();
    if (trimmed.isEmpty) return null;

    var normalized = trimmed;
    if (normalized.endsWith(' UTC')) {
      normalized = '${normalized.substring(0, normalized.length - 4)}Z';
    }
    normalized = normalized.replaceFirst(' ', 'T');
    return DateTime.tryParse(normalized)?.toUtc();
  }

  bool isExpiredAt(DateTime nowUtc) {
    final expiry = expiresAt;
    if (expiry == null) return true;
    return !nowUtc.toUtc().isBefore(expiry);
  }

  bool get isExpired => isExpiredAt(DateTime.now().toUtc());

  @override
  List<Object?> get props => [token, expiresAtRaw];
}
