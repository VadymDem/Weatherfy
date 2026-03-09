extension StringCasingExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    if (length == 1) return this.toUpperCase();
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}// TODO Implement this library.