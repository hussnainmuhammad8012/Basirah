/// Lets any descendant force a full rebuild of the widget tree below this
/// point, including re-running an ancestor's `build`-time state from
/// scratch.
///
/// Used after a backup restore replaces the on-disk database file (plan
/// section 7.13, "App restarts database connection"): Flutter has no
/// built-in "restart the app" API, so the standard lightweight pattern is
/// to wrap the app in a widget keyed by a value that can be changed to
/// force everything below it — including [AppBootstrapper]'s one-shot
/// async initialization — to run again.
library;

import 'package:flutter/widgets.dart';

class RestartWidget extends StatefulWidget {
  const RestartWidget({super.key, required this.builder});

  final WidgetBuilder builder;

  /// Forces the nearest ancestor [RestartWidget] to rebuild its subtree
  /// from scratch.
  static void restartApp(BuildContext context) {
    context.findAncestorStateOfType<_RestartWidgetState>()?.restartApp();
  }

  @override
  State<RestartWidget> createState() => _RestartWidgetState();
}

class _RestartWidgetState extends State<RestartWidget> {
  Key _key = UniqueKey();

  void restartApp() {
    setState(() {
      _key = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(key: _key, child: widget.builder(context));
  }
}
