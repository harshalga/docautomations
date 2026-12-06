
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:docautomations/datamodels/master/patient.dart';
import 'package:docautomations/datamodels/master/patient_search_result.dart';
import 'package:docautomations/repositories/patient_repository.dart';
import 'package:docautomations/commonwidget/ppid_qr_scanner_screen.dart';

class UpdatePatientAbhaScreen extends StatefulWidget {
  const UpdatePatientAbhaScreen({super.key});

  @override
  State<UpdatePatientAbhaScreen> createState() =>
      _UpdatePatientAbhaScreenState();
}

class _UpdatePatientAbhaScreenState
    extends State<UpdatePatientAbhaScreen> {

  final _ppidController = TextEditingController();
  final _abhaIdController = TextEditingController();

  final _searchFormKey = GlobalKey<FormState>();
final _abhaFormKey = GlobalKey<FormState>();

  Patient? _foundPatient;

  bool _isSearching = false;
  bool _isSaving = false;

  String? _errorMessage;
  String? _successMessage;

  @override
  void dispose() {
    _ppidController.dispose();
    _abhaIdController.dispose();
    super.dispose();
  }
String? _validatePpid(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Patient PPID is required.';
  }

  final ppid = value.trim().toUpperCase();

  if (!RegExp(r'^[A-F0-9]{12}$').hasMatch(ppid)) {
    return 'Enter a valid 12-character PPID.';
  }

  return null;
}
  //=======================================================================
  // SEARCH EXISTING PATIENT
  //=======================================================================

  Future<void> _searchPatient() async {

    if (_isSearching || _isSaving) return;

  if (!(_searchFormKey.currentState?.validate() ?? false)) {
    return;
  }

  final ppid = _ppidController.text.trim().toUpperCase();

    setState(() {
      _isSearching = true;
      _foundPatient = null;
      _abhaIdController.clear();
      _errorMessage = null;
      _successMessage = null;
    });

    try {

      final repository = context.read<PatientRepository>();

      final result = await repository.findPatientByPpid(ppid);

      if (!mounted) return;

      if (!result.success) {
        setState(() {
          _errorMessage = result.message.isNotEmpty
              ? result.message
              : 'Patient not found.';
        });
        return;
      }

      if (result.data is! PatientSearchResult) {
        setState(() {
          _errorMessage =
              'Invalid patient information received.';
        });
        return;
      }

      final searchResult =
          result.data as PatientSearchResult;

      final patient = searchResult.patient;

      setState(() {
        _foundPatient = patient;
      });

    } catch (error) {

      if (!mounted) return;

      setState(() {
        _errorMessage =
            'Unable to search for the patient. Please try again.';
      });

    } finally {

      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  //=======================================================================
  // EXTRACT ABHA ID FROM QR
  //=======================================================================

  String? _extractAbhaId(String rawValue) {

    String? hidn;

    try {

      final decoded = jsonDecode(rawValue);

      if (decoded is Map) {
        hidn = decoded['hidn']?.toString();
      }

    } catch (_) {
      // QR may contain the ABHA number directly.
    }

    hidn ??= rawValue.trim();

    final abhaId = hidn.replaceAll(
      RegExp(r'\D'),
      '',
    );

    if (!RegExp(r'^\d{14}$').hasMatch(abhaId)) {
      return null;
    }

    return abhaId;
  }

  //=======================================================================
  // SCAN ABHA CARD
  //=======================================================================

  Future<void> _scanAbhaCard() async {

    if (_foundPatient == null || _isSaving) return;

    FocusScope.of(context).unfocus();

    final scannedValue = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const PpidQrScannerScreen(),
      ),
    );

    if (!mounted ||
        scannedValue == null ||
        scannedValue.trim().isEmpty) {
      return;
    }

    final abhaId = _extractAbhaId(scannedValue);

    if (abhaId == null) {
      _showMessage(
        'Invalid ABHA QR code. Please scan again or enter manually.',
      );
      return;
    }

   setState(() {
  _abhaIdController.text = abhaId;
  _errorMessage = null;
  _successMessage = null;
});

_abhaFormKey.currentState?.validate();

_showMessage('ABHA ID scanned successfully.');
  }

  //=======================================================================
  // SAVE ABHA ID
  //=======================================================================

  Future<void> _saveAbhaId() async {
  final patient = _foundPatient;

  if (patient == null || _isSaving) return;

  if (patient.abhaId?.trim().isNotEmpty == true) {
    _showMessage('This patient already has an ABHA ID.');
    return;
  }

  if (!(_abhaFormKey.currentState?.validate() ?? false)) {
    return;
  }

  final abhaId = _abhaIdController.text.trim();

  if (patient.id.trim().isEmpty) {
    _showMessage(
      'Patient ID is unavailable. Cannot update ABHA ID.',
    );
    return;
  }

  FocusScope.of(context).unfocus();

  setState(() {
    _isSaving = true;
    _errorMessage = null;
    _successMessage = null;
  });

    try {

      final repository = context.read<PatientRepository>();

      final result = await repository.addPatientAbhaId(
        patientId: patient.id,
        abhaId: abhaId,
      );

      if (!mounted) return;

      if (!result.success) {
        setState(() {
          _errorMessage = result.message.isNotEmpty
              ? result.message
              : 'Unable to update ABHA ID.';
        });
        return;
      }

      if (result.data is! Patient) {
        setState(() {
          _errorMessage =
              'Updated patient information was not returned.';
        });
        return;
      }

      final updatedPatient = result.data as Patient;

      setState(() {
        _foundPatient = updatedPatient;
        _abhaIdController.text =
            updatedPatient.abhaId ?? '';
        _successMessage =
            'ABHA ID registered successfully.';
      });

    } catch (error) {

      if (!mounted) return;

      setState(() {
        _errorMessage =
            'Unable to update ABHA ID. Please try again.';
      });

    } finally {

      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  //=======================================================================
  // PATIENT NAME
  //=======================================================================

  String _patientName(Patient patient) {

    return [
      patient.firstName,
      patient.middleName,
      patient.lastName,
    ]
        .where((value) => value.trim().isNotEmpty)
        .join(' ');
  }

  //=======================================================================
  // MESSAGE
  //=======================================================================

  void _showMessage(String message) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }


//=======================================================================
// SCAN PATIENT PPID QR CODE
//=======================================================================

Future<void> _scanPatientPpid() async {

  if (_isSearching || _isSaving) {
    return;
  }

  FocusScope.of(context).unfocus();

  final scannedValue = await Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (_) => const PpidQrScannerScreen(),
    ),
  );

  if (!mounted ||
      scannedValue == null ||
      scannedValue.trim().isEmpty) {
    return;
  }

  // Patient QR is expected to contain the PPID.
  final ppid = scannedValue.trim().toUpperCase();

final validationError = _validatePpid(ppid);

if (validationError != null) {
  _showMessage(
    'Invalid patient QR code. $validationError',
  );
  return;
}

  setState(() {
    _ppidController.text = ppid;
  });

  // Automatically search after scanning.
  await _searchPatient();
}


  //=======================================================================
  // BUILD
  //=======================================================================

  @override
  Widget build(BuildContext context) {

    final patient = _foundPatient;

    final hasAbhaId =
        patient?.abhaId?.trim().isNotEmpty == true;

    return Scaffold(

      appBar: AppBar(
        title: const Text('Update Patient ABHA ID'),
      ),

      body: SafeArea(

        child: SingleChildScrollView(

          padding: const EdgeInsets.all(16),

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [

              //=========================================================
              // SEARCH EXISTING PATIENT
              //=========================================================

              Text(
                'Search Existing Patient',
                style: Theme.of(context).textTheme.titleLarge,
              ),

              const SizedBox(height: 12),

   Form(
  key: _searchFormKey,
  child: TextFormField(
    controller: _ppidController,
    enabled: !_isSearching && !_isSaving,
    textCapitalization: TextCapitalization.characters,
    decoration: InputDecoration(
      labelText: 'Patient PPID',
      hintText: 'Enter PPID or scan patient QR code',
      prefixIcon: const Icon(Icons.badge_outlined),
      border: const OutlineInputBorder(),
      suffixIcon: IconButton(
        tooltip: 'Scan Patient PPID',
        icon: const Icon(Icons.qr_code_scanner),
        onPressed: _isSearching || _isSaving
            ? null
            : _scanPatientPpid,
      ),
    ),
    validator: _validatePpid,
    onChanged: (_) {
      if (_errorMessage != null || _successMessage != null) {
        setState(() {
          _errorMessage = null;
          _successMessage = null;
        });
      }
    },
    onFieldSubmitted: (_) => _searchPatient(),
  ),
),           
// TextField(
//   controller: _ppidController,
//   enabled: !_isSearching && !_isSaving,
//   textCapitalization: TextCapitalization.characters,
//   decoration: InputDecoration(
//     labelText: 'Patient PPID',
//     hintText: 'Enter PPID or scan patient QR code',
//     prefixIcon: const Icon(Icons.badge_outlined),
//     border: const OutlineInputBorder(),
//     suffixIcon: IconButton(
//       tooltip: 'Scan Patient PPID',
//       icon: const Icon(Icons.qr_code_scanner),
//       onPressed: _isSearching || _isSaving
//           ? null
//           : _scanPatientPpid,
//     ),
//   ),
//   onSubmitted: (_) => _searchPatient(),
// ),


              const SizedBox(height: 12),

              SizedBox(
                height: 48,

                child: FilledButton.icon(

                  onPressed: _isSearching || _isSaving
                      ? null
                      : _searchPatient,

                  icon: _isSearching
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.search),

                  label: Text(
                    _isSearching
                        ? 'Searching...'
                        : 'Search Patient',
                  ),
                ),
              ),

              //=========================================================
              // ERROR MESSAGE
              //=========================================================

              if (_errorMessage != null) ...[

                const SizedBox(height: 16),

                Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],

              //=========================================================
              // FOUND PATIENT
              //=========================================================

              if (patient != null) ...[

                const SizedBox(height: 24),

                Card(

                  child: Padding(

                    padding: const EdgeInsets.all(16),

                    child: Column(

                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        Text(
                          'Patient Details',
                          style: Theme.of(context)
                              .textTheme.titleLarge,
                        ),

                        const SizedBox(height: 16),

                        Text(
                          _patientName(patient),
                          style: Theme.of(context)
                              .textTheme.titleMedium,
                        ),

                        const SizedBox(height: 10),

                        Text('PPID: ${patient.ppid}'),

                        const SizedBox(height: 8),

                        Text(
                          hasAbhaId
                              ? 'ABHA ID: ${patient.abhaId}'
                              : 'ABHA ID: Not registered',
                        ),
                      ],
                    ),
                  ),
                ),

                //=====================================================
                // ABHA REGISTRATION
                //=====================================================

                if (!hasAbhaId) ...[

                  const SizedBox(height: 24),

                  Text(
                    'Register ABHA ID',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),

                  const SizedBox(height: 12),

                  // TextFormField(

                  //   controller: _abhaIdController,

                  //   enabled: !_isSaving,

                  //   keyboardType: TextInputType.number,

                  //   maxLength: 14,

                  //   inputFormatters: [
                  //     FilteringTextInputFormatter.digitsOnly,
                  //   ],

                  //   decoration: InputDecoration(

                  //     labelText: 'ABHA ID',

                  //     hintText: 'Enter 14-digit ABHA ID',

                  //     border: const OutlineInputBorder(),

                  //     counterText: '',

                  //     suffixIcon: IconButton(
                  //       tooltip: 'Scan ABHA Card',
                  //       icon: const Icon(
                  //         Icons.qr_code_scanner,
                  //       ),
                  //       onPressed:
                  //           _isSaving ? null : _scanAbhaCard,
                  //     ),
                  //   ),
                  // ),
                Form(
                  key: _abhaFormKey,
                  child: TextFormField(
                    controller: _abhaIdController,
                    enabled: !_isSaving,
                    keyboardType: TextInputType.number,
                    maxLength: 14,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(14),
                    ],
                    decoration: InputDecoration(
                      labelText: 'ABHA ID',
                      hintText: 'Enter 14-digit ABHA ID',
                      border: const OutlineInputBorder(),
                      counterText: '',
                      suffixIcon: IconButton(
                        tooltip: 'Scan ABHA Card',
                        icon: const Icon(Icons.qr_code_scanner),
                        onPressed: _isSaving ? null : _scanAbhaCard,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'ABHA ID is required.';
                      }

                      if (!RegExp(r'^\d{14}$').hasMatch(value.trim())) {
                        return 'ABHA ID must contain exactly 14 digits.';
                      }

                      return null;
                    },
                    onChanged: (_) {
                      if (_errorMessage != null || _successMessage != null) {
                        setState(() {
                          _errorMessage = null;
                          _successMessage = null;
                        });
                      }
                    },
                  ),
                ),
                  const SizedBox(height: 16),

                  SizedBox(
                    height: 50,

                    child: FilledButton.icon(

                      onPressed:
                          _isSaving ? null : _saveAbhaId,

                      icon: _isSaving
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.save),

                      label: Text(
                        _isSaving
                            ? 'Updating...'
                            : 'Update ABHA ID',
                      ),
                    ),
                  ),
                ],

                //=====================================================
                // SUCCESS
                //=====================================================

                if (_successMessage != null) ...[

                  const SizedBox(height: 20),

                  Card(

                    child: Padding(

                      padding: const EdgeInsets.all(16),

                      child: Row(

                        children: [

                          const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              _successMessage!,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                //=====================================================
                // ALREADY REGISTERED
                //=====================================================

                if (hasAbhaId && _successMessage == null) ...[

                  const SizedBox(height: 16),

                  const Text(
                    'This patient already has an ABHA ID registered.',
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
