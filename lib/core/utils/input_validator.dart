class InputValidator {
  static bool isValidCityName(String input) {
    // Разрешаем буквы, пробелы, скобки, запятые и дефис для формата "Город (Страна)"
    return RegExp(r'^[a-zA-Zа-яА-ЯёЁ\s(),\-]+$').hasMatch(input);
  }

  static String extractCityNameFromFormatted(String input) {
    // Извлекает название города из формата "Город (Страна)"
    return input.split('(')[0].trim();
  }

  static String extractLastThreeChars(String input) {
    if (input.length < 3) return input;
    return input.substring(input.length - 3);
  }
}