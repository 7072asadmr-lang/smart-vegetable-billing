import 'package:flutter/material.dart';

class LargeMenuButton extends StatelessWidget {
  const LargeMenuButton({super.key, required this.icon, required this.label, required this.onTap, this.color});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: color ?? scheme.primary,
        foregroundColor: scheme.onPrimary,
        minimumSize: const Size.fromHeight(86),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),
      onPressed: onTap,
      child: Row(
        children: [
          Icon(icon, size: 34),
          const SizedBox(width: 18),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900))),
          const Icon(Icons.chevron_right, size: 30),
        ],
      ),
    );
  }
}
