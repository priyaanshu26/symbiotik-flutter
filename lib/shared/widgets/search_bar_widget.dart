import 'package:flutter/material.dart';

/// Reusable animated search bar widget.
///
/// Accepts external [controller] and [onChanged] so it has no internal state
/// and remains a pure presentation component.
class SearchBarWidget extends StatelessWidget {
  const SearchBarWidget({
    super.key,
    required this.controller,
    required this.onChanged,
    this.onClear,
    this.hint = 'Search by title or company...',
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, value, __) {
              return AnimatedOpacity(
                duration: const Duration(milliseconds: 150),
                opacity: value.text.isEmpty ? 0 : 1,
                child: IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    controller.clear();
                    onClear?.call();
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
