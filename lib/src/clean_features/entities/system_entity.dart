import 'package:equatable/equatable.dart';

class SystemEntity extends Equatable {

  final String id;
  final String name;

  const SystemEntity({
    required this.id,
    required this.name
  });

  SystemEntity copyWith({
    String? name,
  }) {
    return SystemEntity(
      id: id,
      name: name ?? this.name,
    );
  }

  factory SystemEntity.fromJson(String docId, Object? json){
    final data = json as Map<String, dynamic>;
    return SystemEntity(
      id: docId,
      name: data["name"],
    );
  }

  Map<String, dynamic> toJson() => {
    "name": name,
  };

  @override
  List<Object?> get props => [name];

}

