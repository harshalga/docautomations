
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:docautomations/services/logger_service.dart';
import 'package:docautomations/services/support_api_service.dart';

class ShareLogsScreen extends StatefulWidget {
  const ShareLogsScreen({super.key});

  @override
  State<ShareLogsScreen> createState() => _ShareLogsScreenState();
}

class _ShareLogsScreenState extends State<ShareLogsScreen> {

  //===========================================================================
  // STATE
  //===========================================================================

  bool _isSubmittingLogs = false;

  //===========================================================================
  // SHARE APPLICATION LOGS
  //===========================================================================

  Future<void> _shareLogs() async {

    if (_isSubmittingLogs) return;

    setState(() {
      _isSubmittingLogs = true;
    });

    try {

      //-----------------------------------------------------------------------
      // Retrieve Application Logs
      //-----------------------------------------------------------------------

      final content = await LoggerService.getLogContent();

      if (!mounted) return;

      if (content == null || content.trim().isEmpty) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No application logs are available.',
            ),
          ),
        );

        return;
      }

      //-----------------------------------------------------------------------
      // Submit Logs Using Authenticated API
      //-----------------------------------------------------------------------

      await context.read<SupportApiService>().sendAuthenticatedLogs(
        logContent: content,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Diagnostic logs sent successfully to Prescriptor Support.',
          ),
        ),
      );

    } catch (error) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to send logs. Please try again later.',
          ),
        ),
      );

    } finally {

      if (mounted) {
        setState(() {
          _isSubmittingLogs = false;
        });
      }

    }
  }

  //===========================================================================
  // BUILD
  //===========================================================================

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            //-----------------------------------------------------------------
            // Screen Heading
            //-----------------------------------------------------------------

            Text(
              'Share App Logs',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Help us troubleshoot technical issues by sharing '
              'application diagnostic logs with Prescriptor Support.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 28),

            //-----------------------------------------------------------------
            // Information Card
            //-----------------------------------------------------------------

            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),

              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      children: [

                        Icon(
                          Icons.description_outlined,
                          size: 30,
                          color: theme.colorScheme.primary,
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Text(
                            'Application Diagnostic Logs',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                      ],
                    ),

                    const SizedBox(height: 16),

                    Text(
                      'The diagnostic file contains application '
                      'events and technical error information that '
                      'can help our support team investigate problems.',
                      style: theme.textTheme.bodyMedium,
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Your logs will be securely submitted to '
                      'Prescriptor Support using your authenticated '
                      'account.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),

                  ],
                ),
              ),
            ),

            const SizedBox(height: 28),

            //-----------------------------------------------------------------
            // Submit Button
            //-----------------------------------------------------------------

            SizedBox(
              width: double.infinity,
              height: 52,

              child: ElevatedButton.icon(

                onPressed: _isSubmittingLogs ? null : _shareLogs,

                icon: _isSubmittingLogs
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.send),

                label: Text(
                  _isSubmittingLogs
                      ? 'Sending Logs...'
                      : 'Share Logs with Support',
                ),

              ),
            ),

            const SizedBox(height: 16),

            //-----------------------------------------------------------------
            // Privacy Information
            //-----------------------------------------------------------------

            Center(
              child: Text(
                'Diagnostic information is shared only '
                'to help resolve technical issues.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}
