import 'package:freezed_annotation/freezed_annotation.dart';

part 'medications_data.freezed.dart';
part 'medications_data.g.dart';

/// Data of the medications tracker: today's doses and the next ones.
@freezed
abstract class MedicationsData with _$MedicationsData {
  const factory MedicationsData({
    @Default([]) List<Medication> medications,
    @Default([]) List<UpcomingDose> upcoming,
  }) = _MedicationsData;

  factory MedicationsData.fromJson(Map<String, dynamic> json) => _$MedicationsDataFromJson(json);
}

/// One dose today; [type] is medication or supplement.
@freezed
abstract class Medication with _$Medication {
  const factory Medication({
    String? name,
    @Default('') String dose,
    @Default('') String time,
    @Default(false) bool taken,
    @Default('medication') String type,
  }) = _Medication;

  factory Medication.fromJson(Map<String, dynamic> json) => _$MedicationFromJson(json);
}

/// A dose that is due soon.
@freezed
abstract class UpcomingDose with _$UpcomingDose {
  const factory UpcomingDose({
    String? name,
    @Default('') String time,
  }) = _UpcomingDose;

  factory UpcomingDose.fromJson(Map<String, dynamic> json) => _$UpcomingDoseFromJson(json);
}
