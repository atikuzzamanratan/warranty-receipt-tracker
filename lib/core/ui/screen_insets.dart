import 'package:flutter/material.dart';

/// Shared padding helpers so scroll content clears system bars / FABs.
abstract final class ScreenInsets {
  /// List/scroll padding including the system navigation bar inset.
  static EdgeInsets scroll({
    required BuildContext context,
    double horizontal = 16,
    double top = 16,
    double bottom = 16,
  }) {
    final systemBottom = MediaQuery.paddingOf(context).bottom;
    return EdgeInsets.fromLTRB(
      horizontal,
      top,
      horizontal,
      bottom + systemBottom,
    );
  }

  /// Extra space so the last list item clears an extended FAB.
  static EdgeInsets scrollWithFab({
    required BuildContext context,
    double horizontal = 0,
    double top = 0,
    double fabClearance = 88,
  }) {
    return scroll(
      context: context,
      horizontal: horizontal,
      top: top,
      bottom: fabClearance,
    );
  }
}

/// Pads only the bottom (and optionally sides) for system gesture/nav bars.
/// Use under an [AppBar] so the status bar is not double-padded.
class BottomSafeArea extends StatelessWidget {
  const BottomSafeArea({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(top: false, maintainBottomViewPadding: true, child: child);
  }
}
