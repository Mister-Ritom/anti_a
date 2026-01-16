import 'package:flutter/material.dart';


import '../screens/add_transaction_screen.dart'; // Will use this

class ImpulseButton extends StatefulWidget {
  const ImpulseButton({super.key});

  @override
  State<ImpulseButton> createState() => _ImpulseButtonState();
}

class _ImpulseButtonState extends State<ImpulseButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  void _navigate(BuildContext context, bool isImpulse) {
    _toggle(); // Close menu
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(initialIsImpulse: isImpulse),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_isExpanded) ...[
          // Option: Resisted (Green)
          _buildOption(
            context,
            color: const Color(0xFF00FF94),
            icon: Icons.shield_outlined,
            label: 'Resisted',
            onTap: () => _navigate(context, true),
          ),
          const SizedBox(height: 12),
          // Option: Spent (Red)
          _buildOption(
            context,
            color: const Color(0xFFFF005C),
            icon: Icons.money_off,
            label: 'Spent',
            onTap: () => _navigate(context, false),
          ),
          const SizedBox(height: 12),
        ],
        FloatingActionButton(
          onPressed: _toggle,
          backgroundColor: Colors.white,
          child: AnimatedIcon(
            icon: AnimatedIcons.menu_close,
            progress: _controller,
            color: Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required Color color,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 10,
                  spreadRadius: 2,
                )
              ],
            ),
            child: Icon(icon, color: Colors.black),
          ),
        ],
      ),
    );
  }
}
