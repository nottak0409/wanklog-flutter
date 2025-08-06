enum MedicalRecordType {
  checkup,
  vaccination,
  treatment,
  surgery,
  emergency,
  other;

  String get displayName {
    switch (this) {
      case MedicalRecordType.checkup:
        return '健康診断';
      case MedicalRecordType.vaccination:
        return 'ワクチン';
      case MedicalRecordType.treatment:
        return '治療';
      case MedicalRecordType.surgery:
        return '手術';
      case MedicalRecordType.emergency:
        return '救急';
      case MedicalRecordType.other:
        return 'その他';
    }
  }
}

class MedicalRecord {
  final int? id;
  final int petId;
  final DateTime visitDate;
  final MedicalRecordType recordType;
  final String veterinarianName;
  final String clinicName;
  final String? diagnosis;
  final String? treatment;
  final String? prescription;
  final double? cost;
  final DateTime? nextVisitDate;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  MedicalRecord({
    this.id,
    required this.petId,
    required this.visitDate,
    required this.recordType,
    required this.veterinarianName,
    required this.clinicName,
    this.diagnosis,
    this.treatment,
    this.prescription,
    this.cost,
    this.nextVisitDate,
    this.notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  MedicalRecord copyWith({
    int? id,
    int? petId,
    DateTime? visitDate,
    MedicalRecordType? recordType,
    String? veterinarianName,
    String? clinicName,
    String? diagnosis,
    String? treatment,
    String? prescription,
    double? cost,
    DateTime? nextVisitDate,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MedicalRecord(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      visitDate: visitDate ?? this.visitDate,
      recordType: recordType ?? this.recordType,
      veterinarianName: veterinarianName ?? this.veterinarianName,
      clinicName: clinicName ?? this.clinicName,
      diagnosis: diagnosis ?? this.diagnosis,
      treatment: treatment ?? this.treatment,
      prescription: prescription ?? this.prescription,
      cost: cost ?? this.cost,
      nextVisitDate: nextVisitDate ?? this.nextVisitDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pet_id': petId,
      'visit_date': visitDate.toIso8601String(),
      'record_type': recordType.name,
      'veterinarian_name': veterinarianName,
      'clinic_name': clinicName,
      'diagnosis': diagnosis,
      'treatment': treatment,
      'prescription': prescription,
      'cost': cost,
      'next_visit_date': nextVisitDate?.toIso8601String(),
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static MedicalRecord fromMap(Map<String, dynamic> map) {
    return MedicalRecord(
      id: map['id'],
      petId: map['pet_id'],
      visitDate: DateTime.parse(map['visit_date']),
      recordType: MedicalRecordType.values.firstWhere(
        (type) => type.name == map['record_type'],
      ),
      veterinarianName: map['veterinarian_name'],
      clinicName: map['clinic_name'],
      diagnosis: map['diagnosis'],
      treatment: map['treatment'],
      prescription: map['prescription'],
      cost: map['cost']?.toDouble(),
      nextVisitDate: map['next_visit_date'] != null
          ? DateTime.parse(map['next_visit_date'])
          : null,
      notes: map['notes'],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }
}