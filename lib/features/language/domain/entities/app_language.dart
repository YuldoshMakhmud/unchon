enum AppLanguage {
  korean,
  uzbek,
  russian,
  vietnamese;

  String get code {
    switch (this) {
      case AppLanguage.korean:
        return 'ko';
      case AppLanguage.uzbek:
        return 'uz';
      case AppLanguage.russian:
        return 'ru';
      case AppLanguage.vietnamese:
        return 'vi';
    }
  }

  String get displayName {
    switch (this) {
      case AppLanguage.korean:
        return '한국어 (Korean)';
      case AppLanguage.uzbek:
        return "O'zbek (Uzbek)";
      case AppLanguage.russian:
        return 'Русский (Russian)';
      case AppLanguage.vietnamese:
        return 'Tiếng Việt (Vietnamese)';
    }
  }

  String get flag {
    switch (this) {
      case AppLanguage.korean:
        return '🇰🇷';
      case AppLanguage.uzbek:
        return '🇺🇿';
      case AppLanguage.russian:
        return '🇷🇺';
      case AppLanguage.vietnamese:
        return '🇻🇳';
    }
  }

  static AppLanguage fromCode(String code) {
    return AppLanguage.values.firstWhere(
      (l) => l.code == code,
      orElse: () => AppLanguage.korean,
    );
  }
}
