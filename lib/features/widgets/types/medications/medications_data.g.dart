// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medications_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MedicationsData _$MedicationsDataFromJson(Map<String, dynamic> json) =>
    _MedicationsData(
      medications:
          (json['medications'] as List<dynamic>?)
              ?.map((e) => Medication.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      upcoming:
          (json['upcoming'] as List<dynamic>?)
              ?.map((e) => UpcomingDose.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$MedicationsDataToJson(_MedicationsData instance) =>
    <String, dynamic>{
      'medications': instance.medications,
      'upcoming': instance.upcoming,
    };

_Medication _$MedicationFromJson(Map<String, dynamic> json) => _Medication(
  name: json['name'] as String?,
  dose: json['dose'] as String? ?? '',
  time: json['time'] as String? ?? '',
  taken: json['taken'] as bool? ?? false,
  type: json['type'] as String? ?? 'medication',
);

Map<String, dynamic> _$MedicationToJson(_Medication instance) =>
    <String, dynamic>{
      'name': instance.name,
      'dose': instance.dose,
      'time': instance.time,
      'taken': instance.taken,
      'type': instance.type,
    };

_UpcomingDose _$UpcomingDoseFromJson(Map<String, dynamic> json) =>
    _UpcomingDose(
      name: json['name'] as String?,
      time: json['time'] as String? ?? '',
    );

Map<String, dynamic> _$UpcomingDoseToJson(_UpcomingDose instance) =>
    <String, dynamic>{'name': instance.name, 'time': instance.time};
