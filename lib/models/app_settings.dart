/// User-configurable settings, persisted as JSON via `StorageService`.
class AppSettings {
  const AppSettings({
    this.language = 'en',
    this.vibrations = true,
    this.sounds = true,
    this.darkMode = false,
    this.accountConnected = false,
    this.removeAds = false,
  });

  final String language;
  final bool vibrations;
  final bool sounds;
  final bool darkMode;
  final bool accountConnected;
  final bool removeAds;

  AppSettings copyWith({
    String? language,
    bool? vibrations,
    bool? sounds,
    bool? darkMode,
    bool? accountConnected,
    bool? removeAds,
  }) {
    return AppSettings(
      language: language ?? this.language,
      vibrations: vibrations ?? this.vibrations,
      sounds: sounds ?? this.sounds,
      darkMode: darkMode ?? this.darkMode,
      accountConnected: accountConnected ?? this.accountConnected,
      removeAds: removeAds ?? this.removeAds,
    );
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    language: json['language'] as String? ?? 'en',
    vibrations: json['vibrations'] as bool? ?? true,
    sounds: json['sounds'] as bool? ?? true,
    darkMode: json['darkMode'] as bool? ?? false,
    accountConnected: json['accountConnected'] as bool? ?? false,
    removeAds: json['removeAds'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'language': language,
    'vibrations': vibrations,
    'sounds': sounds,
    'darkMode': darkMode,
    'accountConnected': accountConnected,
    'removeAds': removeAds,
  };
}
