enum ActivityType {
  meal,
  bathroom,
  exercise,
  medicine,
  other;

  String get displayName {
    switch (this) {
      case ActivityType.meal:
        return '食事';
      case ActivityType.bathroom:
        return 'トイレ';
      case ActivityType.exercise:
        return '運動';
      case ActivityType.medicine:
        return '薬';
      case ActivityType.other:
        return 'その他';
    }
  }
}

class DailyRecord {
  final int? id;
  final int petId;
  final DateTime recordDate;
  final ActivityType activityType;
  final String? notes;
  final String? photoPath;
  final Map<String, dynamic>? additionalData;
  final DateTime createdAt;
  final DateTime updatedAt;

  DailyRecord({
    this.id,
    required this.petId,
    required this.recordDate,
    required this.activityType,
    this.notes,
    this.photoPath,
    this.additionalData,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  DailyRecord copyWith({
    int? id,
    int? petId,
    DateTime? recordDate,
    ActivityType? activityType,
    String? notes,
    String? photoPath,
    Map<String, dynamic>? additionalData,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DailyRecord(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      recordDate: recordDate ?? this.recordDate,
      activityType: activityType ?? this.activityType,
      notes: notes ?? this.notes,
      photoPath: photoPath ?? this.photoPath,
      additionalData: additionalData ?? this.additionalData,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pet_id': petId,
      'record_date': recordDate.toIso8601String(),
      'activity_type': activityType.name,
      'notes': notes,
      'photo_path': photoPath,
      'additional_data': additionalData != null 
          ? Map<String, dynamic>.from(additionalData!) 
          : null,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static DailyRecord fromMap(Map<String, dynamic> map) {
    return DailyRecord(
      id: map['id'],
      petId: map['pet_id'],
      recordDate: DateTime.parse(map['record_date']),
      activityType: ActivityType.values.firstWhere(
        (type) => type.name == map['activity_type'],
      ),
      notes: map['notes'],
      photoPath: map['photo_path'],
      additionalData: map['additional_data'] != null
          ? Map<String, dynamic>.from(map['additional_data'])
          : null,
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }
}