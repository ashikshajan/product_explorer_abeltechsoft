import 'package:json_annotation/json_annotation.dart';

import '../../../core/network/api_client.dart';

part 'user.g.dart';

@JsonSerializable()
class User {
  const User({
    required this.username,
    this.firstName = '',
    this.lastName = '',
    this.email,
    this.phone,
    this.image,
  });

  factory User.fromJson(JsonMap json) => _$UserFromJson(json);

  final String username;
  final String firstName;
  final String lastName;
  final String? email;

  /// Only available after the profile is loaded.
  final String? phone;
  final String? image;

  String get displayName {
    final name = '$firstName $lastName'.trim();
    return name.isEmpty ? username : name;
  }

  JsonMap toJson() => _$UserToJson(this);
}
