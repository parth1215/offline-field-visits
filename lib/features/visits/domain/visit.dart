enum VisitOutcome { sale, followUp, noSale }

extension VisitOutcomeLabel on VisitOutcome {
  String get label => switch (this) {
    VisitOutcome.sale => 'Sale made',
    VisitOutcome.followUp => 'Follow-up needed',
    VisitOutcome.noSale => 'No sale',
  };
}

class Visit {
  const Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.createdAt,
    this.photoPath,
    this.synced = false,
  });

  final String id;
  final String shopName;
  final VisitOutcome outcome;
  final String note;
  final DateTime createdAt;
  final String? photoPath;
  final bool synced;

  Visit copyWith({bool? synced}) => Visit(
    id: id,
    shopName: shopName,
    outcome: outcome,
    note: note,
    createdAt: createdAt,
    photoPath: photoPath,
    synced: synced ?? this.synced,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'shopName': shopName,
    'outcome': outcome.name,
    'note': note,
    'createdAt': createdAt.toIso8601String(),
    'photoPath': photoPath,
    'synced': synced,
  };

  factory Visit.fromJson(Map<String, dynamic> json) => Visit(
    id: json['id'] as String,
    shopName: json['shopName'] as String,
    outcome: VisitOutcome.values.byName(json['outcome'] as String),
    note: json['note'] as String? ?? '',
    createdAt: DateTime.parse(json['createdAt'] as String),
    photoPath: json['photoPath'] as String?,
    synced: json['synced'] as bool? ?? false,
  );
}
