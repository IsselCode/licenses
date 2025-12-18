import '../entities/system_entity.dart';

class AddNewLicenseInput {

  final String url;
  final String responsablePersonName;
  final SystemEntity system;
  final String company;
  final int limit;

  AddNewLicenseInput({
    required this.url,
    required this.responsablePersonName,
    required this.system,
    required this.company,
    required this.limit,
  });

  Map<String, dynamic> toFirestore(String license) {
    return {
      "url": url,
      "responsable_person_name": responsablePersonName,
      "system": system.name,
      "company": company,
      "license": license,
      "status": false,
      "limit": limit,
      "uses": 0
    };
  }

}