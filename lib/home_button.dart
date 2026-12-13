import 'package:material_ui/material_ui.dart';

import 'ui_text.dart';

class HomeButton extends StatelessWidget {
  const HomeButton({super.key, this.toPrevious = false});

  final bool toPrevious;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.tr('Startseite'),
    icon: const Icon(Icons.home_outlined),
    onPressed: () {
      final navigator = Navigator.of(context);
      if (toPrevious) {
        navigator.maybePop();
      } else {
        navigator.popUntil((route) => route.isFirst);
      }
    },
  );
}
