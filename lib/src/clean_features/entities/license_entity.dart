import 'package:equatable/equatable.dart';

class LicenseEntity extends Equatable {

  final String id;
  final String url;
  final String responsablePersonName;
  final String system;
  final String company;
  final String license;
  final bool status;
  final int limit;
  final int uses;

  const LicenseEntity({
    required this.id,
    required this.url,
    required this.responsablePersonName,
    required this.system,
    required this.company,
    required this.license,
    required this.status,
    required this.limit,
    required this.uses,
  });

  LicenseEntity copyWith({
    String? url,
    String? responsablePersonName,
    String? system,
    String? company,
    String? license,
    bool? status,
    int? limit,
    int? uses,
  }) {
    return LicenseEntity(
      id: id,
      url: url ?? this.url,
      responsablePersonName: responsablePersonName ?? this.responsablePersonName,
      system: system ?? this.system,
      company: company ?? this.company,
      license: license ?? this.license,
      status: status ?? this.status,
      limit: limit ?? this.limit,
      uses: uses ?? this.uses,
    );
  }

  factory LicenseEntity.fromJson(String docId, Object? json){
    final data = json as Map<String, dynamic>;
    return LicenseEntity(
      id: docId,
      license: data["license"],
      company: data["company"],
      system: data["system"],
      responsablePersonName: data["responsable_person_name"],
      url: data["url"],
      status: data["status"],
      limit: data["limit"],
      uses: data["uses"]
    );
  }

  Map<String, dynamic> toJson() => {
    "license": license,
    "company": company,
    "system": system,
    "responsable_person_name": responsablePersonName,
    "url": url,
    "status": status,
    "limit": limit,
    "uses": uses
  };

  @override
  List<Object?> get props => [id, license, status, limit, uses, company, system, responsablePersonName, url];

}

