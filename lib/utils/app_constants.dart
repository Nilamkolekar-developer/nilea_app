class AppConstants {
  static const double tabletBreakpoint = 700;
  static const double desktopBreakpoint = 900;
  static const double wideBreakpoint = 1100;

  /// Largest order for cash on delivery. Keep the same as COD_LIMIT
  /// on the server.
  static const int codLimit = 199999;

  static bool isDesktop(double width) => width >= desktopBreakpoint;

  /// Fewer than [gridColumns], because the filters are next to the products.
  static int shopColumns(double width) {
    if (width >= 1500) return 4;
    if (width >= wideBreakpoint) return 3;
    if (width >= desktopBreakpoint) return 2;
    return gridColumns(width);
  }

  static int gridColumns(double width) {
    if (width >= wideBreakpoint) return 4;
    if (width >= tabletBreakpoint) return 3;
    return 2;
  }
}