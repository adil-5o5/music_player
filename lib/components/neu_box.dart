import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:spotify_clone/theme/theme_provider.dart';

class NeuBox extends StatelessWidget {
  final Widget? child;
  const NeuBox({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    //is dark mode
    bool isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: isDarkMode ? Colors.black.withOpacity(0.3) : Colors.grey.shade400.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(2, 2),
          ),

          //lighter shadow on to left
          BoxShadow(
            color: isDarkMode ? Colors.grey.shade800.withOpacity(0.2) : Colors.white.withOpacity(0.5),
            blurRadius: 8,
            offset: Offset(-2, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: child,
    );
  }
}
