import '../../core/api/json_fields.dart';

final class AccountSettings {
  const AccountSettings({
    required this.dark,
    required this.query,
    this.photoPath,
  });

  factory AccountSettings.fromJson(Json json) => AccountSettings(
    dark: readField('dark', () => json['dark'] as bool),
    query: readField('query', () => json['query'] as String),
    photoPath: readField('photoPath', () => json['photoPath'] as String?),
  );

  final bool dark;
  final String query;
  final String? photoPath;

  AccountSettings copyWith({bool? dark, String? query, String? photoPath}) =>
      AccountSettings(
        dark: dark ?? this.dark,
        query: query ?? this.query,
        photoPath: photoPath ?? this.photoPath,
      );

  Json toJson() => {'dark': dark, 'query': query, 'photoPath': photoPath};
}
