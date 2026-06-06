import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_constants.dart';

/// Fixed bottom "Apply Now" button that launches the job URL in a browser.
class ApplyButton extends StatelessWidget {
  const ApplyButton({super.key, required this.jobUrl});

  final String jobUrl;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spacing16,
          AppConstants.spacing8,
          AppConstants.spacing16,
          AppConstants.spacing16,
        ),
        child: ElevatedButton.icon(
          onPressed: () => _handleApply(context),
          icon: const Icon(Icons.open_in_new_rounded),
          label: const Text('Apply Now'),
        ),
      ),
    );
  }

  Future<void> _handleApply(BuildContext context) async {
    if (jobUrl.trim().isEmpty) {
      _showError('No application URL was provided for this job.');
      return;
    }

    final uri = Uri.tryParse(jobUrl);
    if (uri == null || !uri.hasScheme) {
      _showError('The application URL appears to be invalid.');
      return;
    }

    try {
      final canOpen = await canLaunchUrl(uri);
      if (!canOpen) {
        _showError('Could not open the URL on this device.');
        return;
      }
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      _showError('Something went wrong while opening the link.');
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Unable to Open Link',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme.colorScheme.errorContainer,
      colorText: Get.theme.colorScheme.onErrorContainer,
      icon: const Icon(Icons.error_outline_rounded),
      margin: const EdgeInsets.all(AppConstants.spacing16),
      borderRadius: AppConstants.radiusLarge,
      duration: const Duration(seconds: 3),
    );
  }
}
