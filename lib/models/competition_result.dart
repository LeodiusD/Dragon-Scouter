class CompetitionResult {
  final String sessionId;
  final String? winnerParticipantId;
  final DateTime recordedAt;

  const CompetitionResult({
    required this.sessionId,
    required this.winnerParticipantId,
    required this.recordedAt,
  });

  bool get isDraw => winnerParticipantId == null;

  factory CompetitionResult.fromJson(Map<String, dynamic> json) {
    return CompetitionResult(
      sessionId: json['sessionId'] as String,
      winnerParticipantId: json['winnerParticipantId'] as String?,
      recordedAt: DateTime.parse(json['recordedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'sessionId': sessionId,
    'winnerParticipantId': winnerParticipantId,
    'recordedAt': recordedAt.toIso8601String(),
  };
}
