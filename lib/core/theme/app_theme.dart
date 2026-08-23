enum AppTheme {
  light,
  dark,
  winter,
  spring,
  summer,
  autumn;

  String get nameLocalized {
    switch (this) {
      case AppTheme.light: return 'Світла';
      case AppTheme.dark: return 'Темна';
      case AppTheme.winter: return 'Зима';
      case AppTheme.spring: return 'Весна';
      case AppTheme.summer: return 'Літо';
      case AppTheme.autumn: return 'Осінь';
    }
  }
}