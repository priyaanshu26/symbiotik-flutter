import 'package:flutter/material.dart';

/// Displayed while jobs are being fetched from the network.
///
/// Uses [CircularProgressIndicator] as specified in the requirement document.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }
}
