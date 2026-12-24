/// Your return rules. The number of days is RETURN_DAYS on the server. Customers will hold you to what is written here.
/// Anything left empty is not shown.
class ReturnRules {
  /// Example: 'Unused, in the original box'
  static const String condition = '';

  /// Example: ['The piece is damaged or broken', 'You got the wrong piece']
  static const List<String> accepted = [];

  /// Example: ['It has been worn, or it got wet', 'The box is missing']
  static const List<String> notAccepted = [];
}