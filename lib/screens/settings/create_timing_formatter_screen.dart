
import 'package:flutter/material.dart';

//=============================================================================
// CONSULTATION TIME RANGE
//=============================================================================

class _ConsultationTimeRange {

  bool enabled;

  int startHour;
  int startMinute;
  String startPeriod;

  int endHour;
  int endMinute;
  String endPeriod;

  _ConsultationTimeRange({
    required this.enabled,
    required this.startHour,
    required this.startMinute,
    required this.startPeriod,
    required this.endHour,
    required this.endMinute,
    required this.endPeriod,
  });

}


//=============================================================================
// CREATE TIMING FORMATTER SCREEN
//=============================================================================

class CreateTimingFormatterScreen extends StatefulWidget {

  const CreateTimingFormatterScreen({
    super.key,
  });

  @override
  State<CreateTimingFormatterScreen> createState() =>
      _CreateTimingFormatterScreenState();

}


class _CreateTimingFormatterScreenState
    extends State<CreateTimingFormatterScreen> {

  //-------------------------------------------------------------------------
  // Dropdown Values
  //-------------------------------------------------------------------------

  final List<int> _hours =
      List.generate(12, (index) => index + 1);

  final List<int> _minutes =
      List.generate(60, (index) => index);

  final List<String> _periods = [
    "AM",
    "PM",
  ];


  //-------------------------------------------------------------------------
  // Morning Consultation
  //-------------------------------------------------------------------------

  final _morning = _ConsultationTimeRange(

    enabled: true,

    startHour: 10,
    startMinute: 30,
    startPeriod: "AM",

    endHour: 1,
    endMinute: 30,
    endPeriod: "PM",

  );


  //-------------------------------------------------------------------------
  // Evening Consultation
  //-------------------------------------------------------------------------

  final _evening = _ConsultationTimeRange(

    enabled: true,

    startHour: 6,
    startMinute: 30,
    startPeriod: "PM",

    endHour: 8,
    endMinute: 30,
    endPeriod: "PM",

  );


  //-------------------------------------------------------------------------
  // Convert 12-Hour Time To Minutes
  //-------------------------------------------------------------------------

  int _toMinutes(
    int hour,
    int minute,
    String period,
  ) {

    int convertedHour = hour % 12;

    if (period == "PM") {
      convertedHour += 12;
    }

    return convertedHour * 60 + minute;

  }


  //-------------------------------------------------------------------------
  // Validate Consultation Session
  //-------------------------------------------------------------------------

  bool _isValidSession(
    _ConsultationTimeRange session,
  ) {

    final start = _toMinutes(
      session.startHour,
      session.startMinute,
      session.startPeriod,
    );

    final end = _toMinutes(
      session.endHour,
      session.endMinute,
      session.endPeriod,
    );

    return end > start;

  }


  //-------------------------------------------------------------------------
  // Format Individual Time
  //-------------------------------------------------------------------------

  String _formatTime(
    int hour,
    int minute,
    String period,
  ) {

    final formattedMinute =
        minute.toString().padLeft(2, '0');

    return "$hour:$formattedMinute ${period.toLowerCase()}";

  }


  //-------------------------------------------------------------------------
  // Format Consultation Session
  //-------------------------------------------------------------------------

  String _formatSession(
    String label,
    _ConsultationTimeRange session,
  ) {

    final start = _formatTime(
      session.startHour,
      session.startMinute,
      session.startPeriod,
    );

    final end = _formatTime(
      session.endHour,
      session.endMinute,
      session.endPeriod,
    );

    return "$label $start to $end";

  }


  //-------------------------------------------------------------------------
  // Generate Final Consultation Timing
  //-------------------------------------------------------------------------

  String _generateConsultationTiming() {

    final timings = <String>[];

    if (_morning.enabled) {

      timings.add(
        _formatSession(
          "Morn.",
          _morning,
        ),
      );

    }

    if (_evening.enabled) {

      timings.add(
        _formatSession(
          "Even.",
          _evening,
        ),
      );

    }

    return "${timings.join(" & ")}.";

  }


  //-------------------------------------------------------------------------
  // Dropdown Builder
  //-------------------------------------------------------------------------

  Widget _dropdown<T extends Object>({
    required T value,
    required List<T> values,
    required String Function(T) displayValue,
    required ValueChanged<T?> onChanged,
  }) {

    return Expanded(

      child: DropdownButtonFormField<T>(

        initialValue: value,

        isExpanded: true,

        decoration: const InputDecoration(

          border: OutlineInputBorder(),

          isDense: true,

          contentPadding: EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 12,
          ),

        ),

        items: values.map((item) {

          return DropdownMenuItem<T>(

            value: item,

            child: Text(
              displayValue(item),
              style: const TextStyle(
                fontSize: 14,
              ),
            ),

          );

        }).toList(),

        onChanged: onChanged,

      ),

    );

  }


  //-------------------------------------------------------------------------
  // Build Time Selection Row
  //-------------------------------------------------------------------------

  // Widget _buildTimeRow({

  //   required _ConsultationTimeRange session,

  //   required bool isStart,

  // }) {

  //   final hour = isStart
  //       ? session.startHour
  //       : session.endHour;

  //   final minute = isStart
  //       ? session.startMinute
  //       : session.endMinute;

  //   final period = isStart
  //       ? session.startPeriod
  //       : session.endPeriod;


  //   return Row(

  //     children: [

  //       // Hour
  //       _dropdown<int>(

  //         value: hour,

  //         values: _hours,

  //         displayValue: (value) =>
  //             value.toString(),

  //         onChanged: (value) {

  //           if (value == null) return;

  //           setState(() {

  //             if (isStart) {
  //               session.startHour = value;
  //             } else {
  //               session.endHour = value;
  //             }

  //           });

  //         },

  //       ),

  //       const Padding(
  //         padding: EdgeInsets.symmetric(horizontal: 8),
  //         child: Text(
  //           ":",
  //           style: TextStyle(
  //             fontSize: 20,
  //             fontWeight: FontWeight.bold,
  //           ),
  //         ),
  //       ),

  //       // Minutes
  //       _dropdown<int>(

  //         value: minute,

  //         values: _minutes,

  //         displayValue: (value) =>
  //             value.toString().padLeft(2, '0'),

  //         onChanged: (value) {

  //           if (value == null) return;

  //           setState(() {

  //             if (isStart) {
  //               session.startMinute = value;
  //             } else {
  //               session.endMinute = value;
  //             }

  //           });

  //         },

  //       ),

  //       const SizedBox(width: 8),

  //       // AM / PM
  //       _dropdown<String>(

  //         value: period,

  //         values: _periods,

  //         displayValue: (value) => value,

  //         onChanged: (value) {

  //           if (value == null) return;

  //           setState(() {

  //             if (isStart) {
  //               session.startPeriod = value;
  //             } else {
  //               session.endPeriod = value;
  //             }

  //           });

  //         },

  //       ),

  //     ],

  //   );

  // }


Widget _buildTimeRow({
  required _ConsultationTimeRange session,
  required bool isStart,
  bool fixedPm = false,
}) {
  final hour = isStart
      ? session.startHour
      : session.endHour;

  final minute = isStart
      ? session.startMinute
      : session.endMinute;

  final period = isStart
      ? session.startPeriod
      : session.endPeriod;

  return Row(
    children: [
      // Hour
      _dropdown<int>(
        value: hour,
        values: _hours,
        displayValue: (value) => value.toString(),
        onChanged: (value) {
          if (value == null) return;

          setState(() {
            if (isStart) {
              session.startHour = value;
            } else {
              session.endHour = value;
            }
          });
        },
      ),

      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          ":",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // Minutes
      _dropdown<int>(
        value: minute,
        values: _minutes,
        displayValue: (value) =>
            value.toString().padLeft(2, '0'),
        onChanged: (value) {
          if (value == null) return;

          setState(() {
            if (isStart) {
              session.startMinute = value;
            } else {
              session.endMinute = value;
            }
          });
        },
      ),

      const SizedBox(width: 8),

      // AM / PM
      Expanded(
        child: fixedPm
            ? InputDecorator(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                child: const Text(
                  "PM",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            : DropdownButtonFormField<String>(
                initialValue: period,
                isExpanded: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 12,
                  ),
                ),
                items: _periods.map((value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(
                      value,
                      style: const TextStyle(fontSize: 14),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    if (isStart) {
                      session.startPeriod = value;
                    } else {
                      session.endPeriod = value;
                    }
                  });
                },
              ),
      ),
    ],
  );
}



  //-------------------------------------------------------------------------
  // Build Consultation Session Card
  //-------------------------------------------------------------------------

  Widget _buildSessionCard({
  required String title,
  required _ConsultationTimeRange session,
  bool fixedPm = false,
}) {

    return Card(

      margin: const EdgeInsets.only(bottom: 16),

      child: Padding(

        padding: const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // Session Heading

            CheckboxListTile(

              contentPadding: EdgeInsets.zero,

              title: Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium,
              ),

              value: session.enabled,

              controlAffinity:
                  ListTileControlAffinity.leading,

              onChanged: (value) {

                setState(() {
                  session.enabled = value ?? false;
                });

              },

            ),

            if (session.enabled) ...[

              const SizedBox(height: 8),

              const Text(
                "From",
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 8),

              _buildTimeRow(
  session: session,
  isStart: true,
  fixedPm: fixedPm,
),

              const SizedBox(height: 16),

              const Text(
                "To",
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 8),

              _buildTimeRow(
  session: session,
  isStart: false,
  fixedPm: fixedPm,
),

            ],

            if (!session.enabled)

              const Padding(

                padding: EdgeInsets.only(
                  top: 4,
                  bottom: 8,
                ),

                child: Text(
                  "This consultation session is disabled.",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),

              ),

          ],

        ),

      ),

    );

  }


  //-------------------------------------------------------------------------
  // Return Formatted Timing
  //-------------------------------------------------------------------------

  void _useTiming() {

    // At least one session must be enabled.

    if (!_morning.enabled && !_evening.enabled) {

      _showMessage(
        "Please enable at least one consultation session.",
      );

      return;

    }


    // Validate Morning Session.

    if (_morning.enabled &&
        !_isValidSession(_morning)) {

      _showMessage(
        "Morning end time must be later than start time.",
      );

      return;

    }


    // Validate Evening Session.

    if (_evening.enabled &&
        !_isValidSession(_evening)) {

      _showMessage(
        "Evening end time must be later than start time.",
      );

      return;

    }


    // Generate final string.

    final consultationTiming =
        _generateConsultationTiming();


    // Return to Manage Profile.

    Navigator.pop(
      context,
      consultationTiming,
    );

  }


  //-------------------------------------------------------------------------
  // Show Message
  //-------------------------------------------------------------------------

  void _showMessage(String message) {

    ScaffoldMessenger.of(context).showSnackBar(

      SnackBar(
        content: Text(message),
      ),

    );

  }


  //-------------------------------------------------------------------------
  // Build
  //-------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {

    final preview = _generateConsultationTiming();

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          "Create Timing Formatter",
        ),
      ),

      body: SafeArea(

        child: ListView(

          padding: const EdgeInsets.all(16),

          children: [

            // Morning Session

            _buildSessionCard(

              title: "Morning Consultation",

              session: _morning,

            ),


            // Evening Session

            _buildSessionCard(

              title: "Evening Consultation",

              session: _evening,
              
              fixedPm: true,
            ),


            // Formatted Preview

            Card(

              color: Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest,

              margin: const EdgeInsets.only(
                bottom: 20,
              ),

              child: Padding(

                padding: const EdgeInsets.all(16),

                child: Column(

                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    Row(

                      children: [

                        const Icon(
                          Icons.preview_outlined,
                        ),

                        const SizedBox(width: 8),

                        Text(
                          "Formatted Preview",
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium,
                        ),

                      ],

                    ),

                    const SizedBox(height: 12),

                    Text(
                      preview,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.6,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                  ],

                ),

              ),

            ),


            // Action Buttons

            Row(

              children: [

                Expanded(

                  child: OutlinedButton(

                    onPressed: () {
                      Navigator.pop(context);
                    },

                    child: const Text("Cancel"),

                  ),

                ),

                const SizedBox(width: 12),

                
Expanded(
  child: FilledButton.icon(
    onPressed: _useTiming,
    icon: const Icon(
      Icons.check_circle_outline,
      size: 20,
    ),
    label: const Text(
      "Use This Timing",
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.visible,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    ),
    style: FilledButton.styleFrom(
      padding: const EdgeInsets.symmetric(
        horizontal: 6,
        vertical: 16,
      ),
    ),
  ),
),


              ],

            ),

          ],

        ),

      ),

    );

  }

}
