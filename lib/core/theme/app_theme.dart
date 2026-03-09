enum AppTheme {
  light,
  dark,
  winter,
  spring,
  summer,
  autumn;

  String get nameLocalized {
    switch (this) {
      case AppTheme.light: return 'Светлая';
      case AppTheme.dark: return 'Тёмная';
      case AppTheme.winter: return 'Зима';
      case AppTheme.spring: return 'Весна';
      case AppTheme.summer: return 'Лето';
      case AppTheme.autumn: return 'Осень';
    }
  }
}