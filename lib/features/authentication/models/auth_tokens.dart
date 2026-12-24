import 'package:json_annotation/json_annotation.dart';

import '../../../core/network/api_client.dart';

part 'auth_tokens.g.dart';

@JsonSerializable()
class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});

  factory AuthTokens.fromJson(JsonMap json) => _$AuthTokensFromJson(json);

  final String accessToken;
  final String refreshToken;

  JsonMap toJson() => _$AuthTokensToJson(this);
}
