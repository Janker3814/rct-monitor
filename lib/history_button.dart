import 'package:material_ui/material_ui.dart';

import 'ui_text.dart';

class HistoryButton extends StatelessWidget {
  const HistoryButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SafeArea(
    minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
    child: FilledButton.tonalIcon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      icon: const Icon(Icons.history),
      label: const AppText('Verlauf'),
    ),
  );
}
