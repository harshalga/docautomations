import 'package:docautomations/commonwidget/ppid_qr_scanner_screen.dart';
import 'package:docautomations/controllers/application_controller.dart';
import 'package:docautomations/datamodels/master/patient_search_result.dart';
import 'package:docautomations/repositories/patient_repository.dart';
import 'package:docautomations/repositories/prescription_repository.dart';
import 'package:docautomations/services/error_handler.dart';
import 'package:docautomations/services/global_loader.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:docautomations/controllers/add_prescription_controller.dart';
import 'package:docautomations/datamodels/master/patient.dart';

import 'package:docautomations/datamodels/master/patient_doctor.dart';
import 'package:docautomations/datamodels/master/patient_mode.dart';

import 'package:docautomations/screens/prescription/add_prescription.dart';
import 'package:docautomations/datamodels/prescriptionData.dart';
import 'package:docautomations/datamodels/master/master_data.dart';

import 'package:docautomations/datamodels/snapshot/prescription_snapshot.dart';
import 'package:docautomations/device_assets/asset_manager.dart';
import 'package:docautomations/services/prescription_pdf_service.dart';
import 'package:docautomations/widgets/print_preview_screen.dart';
import 'package:flutter/services.dart';
import 'dart:convert';

import 'package:docautomations/validationhandling/validator.dart';
import 'package:docautomations/validationhandling/validation.dart';


class PatientPrescriptionScreen extends StatefulWidget {
  final PatientMode mode;

  final Patient? patient;

  final PatientDoctor? patientDoctor;

  final Map<String, dynamic>? prescription;

  final MasterData masterData;

  const PatientPrescriptionScreen({
    super.key,
    required this.mode,
    this.patient,
    this.patientDoctor,
    this.prescription,
    required this.masterData,
  });

  @override
  State<PatientPrescriptionScreen> createState() =>
      _PatientPrescriptionScreenState();
}

class _PatientPrescriptionScreenState extends State<PatientPrescriptionScreen> {
  late final AddPrescriptionController controller;

  late final PrescriptionPdfService pdfService;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Tracks every TextFormField created through _textField().
final Map<
    TextEditingController,
    GlobalKey<FormFieldState<String>>
> _textFieldKeys = {};

final Map<TextEditingController, FocusNode> _textFieldFocusNodes = {};

  bool _initialized = false;

  String? _selectedBloodGroup;

  static const List<String> _bloodGroups = [
    "A+",
    "A-",
    "B+",
    "B-",
    "AB+",
    "AB-",
    "O+",
    "O-",
  ];
  //-------------------------------------------------------------------------
  // Controllers for NEW patient master data
  //-------------------------------------------------------------------------

  final _abhaIdController = TextEditingController();

  final _firstNameController = TextEditingController();

  final _middleNameController = TextEditingController();

  final _lastNameController = TextEditingController();

  final _dobController = TextEditingController();

  final _mobileController = TextEditingController();

  final _loginEmailController = TextEditingController();

  final _address1Controller = TextEditingController();

  final _guardianPPIDController = TextEditingController();

  final _address2Controller = TextEditingController();

  final _cityController = TextEditingController();

  final _stateController = TextEditingController();

  final _pinCodeController = TextEditingController();

  //-------------------------------------------------------------------------
  // Consultation controllers
  //-------------------------------------------------------------------------

  final _chiefComplaintController = TextEditingController();

  final _examinationController = TextEditingController();

  final _diagnosisController = TextEditingController();

  final _adviceController = TextEditingController();

  final _remarksController = TextEditingController();

  final _followUpDateController = TextEditingController();

  final _heightFeetController = TextEditingController();

  final _heightInchesController = TextEditingController();

  final _weightController = TextEditingController();

  final _systolicBPController = TextEditingController();

  final _diastolicBPController = TextEditingController();


  final FocusNode _guardianFocusNode = FocusNode();


  String _gender = "Male";

  DateTime? _dob;

  DateTime? _followUpDate;

  // null = not selected, true = Yes, false = No
  bool? _hasAbhaId;

  // Selected country from MasterData
  String? _selectedCountryId;

  @override
  @override
  void initState() {
    super.initState();
    _guardianFocusNode.addListener(_onGuardianFocusChanged);
    controller = AddPrescriptionController(
      mode: widget.mode,
      patient: widget.patient,
      patientDoctor: widget.patientDoctor,
      existingPrescription: widget.prescription,
      prescriptionRepository: context.read<PrescriptionRepository>(),
      masterData: widget.masterData,
    );

    pdfService = PrescriptionPdfService(
      assetManager: context.read<AssetManager>(),
    );
  }

  void _initializeDefaultCountry() {
    if (_selectedCountryId != null && _selectedCountryId!.isNotEmpty) {
      return;
    }

    for (final country in widget.masterData.countries) {
      if (country.countryName.toLowerCase() == "india") {
        _selectedCountryId = country.id;
        return;
      }
    }
  }

  void _onGuardianFocusChanged() {
  if (!_guardianFocusNode.hasFocus) {
    final guardianIdentifier =
        _guardianPPIDController.text.trim();

    if (guardianIdentifier.isNotEmpty) {
      _loadGuardianDetails(guardianIdentifier);
    }
  }
}

  Future<void> _loadGuardianDetails(
    String guardianPPID,
  ) async {
    final ppid = guardianPPID.trim().toUpperCase();

    if (ppid.isEmpty) {
      return;
    }

    try {
      final repository = context.read<PatientRepository>();

      final result = await repository.findPatientByPpid(
        ppid,
      );

      if (!mounted) {
        return;
      }

      if (!result.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.message.isNotEmpty
                  ? result.message
                  : "Guardian not found.",
            ),
          ),
        );

        return;
      }

      if (result.data is! PatientSearchResult) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Invalid guardian information received.",
            ),
          ),
        );

        return;
      }

      final searchResult = result.data as PatientSearchResult;

      final guardian = searchResult.patient;

      _populateFromGuardian(
        guardian,
      );
    } catch (error) {
      debugPrint(
        "GUARDIAN PPID LOOKUP ERROR: $error",
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Unable to retrieve guardian information.",
          ),
        ),
      );
    }
  }

 void _populateFromGuardian(Patient guardian) {
  setState(() {
    // Guardian contact details
    _mobileController.text = guardian.mobile;
    _loginEmailController.text = guardian.loginEmail;

    // Guardian address details
    _address1Controller.text = guardian.addressLine1;
    _address2Controller.text = guardian.addressLine2;
    _cityController.text = guardian.city;
    _stateController.text = guardian.state;
    _pinCodeController.text = guardian.pinCode;

    // Country
    _selectedCountryId = guardian.countryId;
  });
}

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) {
      return;
    }

    _initialized = true;

    _initialize();
  }

  Future<void> _initialize() async {
    try {
      await controller.initialize();

      if (!mounted) {
        return;
      }

      _populateScreenFromController();

      if (widget.mode == PatientMode.newPatient &&
          (_selectedCountryId == null || _selectedCountryId!.isEmpty)) {
        _initializeDefaultCountry();
      }

      setState(() {});
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Unable to initialize prescription: $error",
          ),
        ),
      );
    }
  }

  //-------------------------------------------------------------------------
  // Populate UI
  //-------------------------------------------------------------------------

  void _populateScreenFromController() {
    final patient = controller.currentPatient;

    if (patient != null) {
      _firstNameController.text = patient.firstName;

      _middleNameController.text = patient.middleName;

      _lastNameController.text = patient.lastName;

      _guardianPPIDController.text = patient.guardianPPID ?? "";

      _mobileController.text = patient.mobile;

      _loginEmailController.text = patient.loginEmail;

      _address1Controller.text = patient.addressLine1;

      _address2Controller.text = patient.addressLine2;

      _cityController.text = patient.city;

      _stateController.text = patient.state;

      _pinCodeController.text = patient.pinCode;

      _gender = patient.gender;

      _dob = patient.dob;

      if (_dob != null) {
        _dobController.text = _formatDate(_dob!);
      }

      _selectedCountryId = patient.countryId;
    }

    final prescription = controller.prescription;

    _chiefComplaintController.text = prescription.chiefComplaint;

    _examinationController.text = prescription.examination;

    _diagnosisController.text = prescription.diagnosis;

    _adviceController.text = prescription.advice;

    _remarksController.text = prescription.remarks;

    // _followUpDate = prescription.followUpDate;

    // if (_followUpDate != null) {
    //   _followUpDateController.text = _formatDate(_followUpDate!);
    // }
    // Always start with a blank follow-up date.
    // The doctor must assign a new date for this prescription.
    _followUpDate = null;
    _followUpDateController.clear();
  }

  String _formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/"
        "${date.month.toString().padLeft(2, '0')}/"
        "${date.year}";
  }

  //-------------------------------------------------------------------------
  // Dispose
  //-------------------------------------------------------------------------

  @override
  void dispose() {
    controller.dispose();
    _abhaIdController.dispose();
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _dobController.dispose();
    _mobileController.dispose();
    _loginEmailController.dispose();
    _address1Controller.dispose();
    _address2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pinCodeController.dispose();
    _guardianPPIDController.dispose();
    _chiefComplaintController.dispose();
    _examinationController.dispose();
    _diagnosisController.dispose();
    _adviceController.dispose();
    _remarksController.dispose();
    _followUpDateController.dispose();
    _heightFeetController.dispose();
    _heightInchesController.dispose();
    _weightController.dispose();
    _systolicBPController.dispose();
    _diastolicBPController.dispose();

    _guardianFocusNode.removeListener(_onGuardianFocusChanged);
    _guardianFocusNode.dispose();

    // Dispose dynamically registered text field FocusNodes.
      for (final focusNode in _textFieldFocusNodes.values) {
        focusNode.dispose();
      }

      _textFieldFocusNodes.clear();
      _textFieldKeys.clear();

    super.dispose();
  }

  //-------------------------------------------------------------------------
  // Build
  //-------------------------------------------------------------------------
@override
Widget build(BuildContext context) {
  return ChangeNotifierProvider.value(
    value: controller,
    child: Consumer<AddPrescriptionController>(
      builder: (
        context,
        controller,
        child,
      ) {
        // Always keep the Patient Prescription screen mounted.
        // GlobalLoaderOverlay handles loading and interaction blocking.

        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.mode == PatientMode.newPatient
                  ? "New Prescription"
                  : "Patient Prescription",
            ),
          ),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildPatientSection(),
                    const SizedBox(height: 16),
                    _buildConsultationSection(),
                    const SizedBox(height: 16),
                    _buildMedicineSection(),
                    const SizedBox(height: 24),
                    _buildGenerateButton(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

  // @override
  // Widget build(BuildContext context) {
  //   return ChangeNotifierProvider.value(
  //     value: controller,
  //     child: Consumer<AddPrescriptionController>(
  //       builder: (
  //         context,
  //         controller,
  //         child,
  //       ) {
  //         if (controller.isLoading) {
  //           return const Scaffold(
  //             body: Center(
  //               child: CircularProgressIndicator(),
  //             ),
  //           );
  //         }

  //         return Scaffold(
  //           appBar: AppBar(
  //             title: Text(
  //               widget.mode == PatientMode.newPatient
  //                   ? "New Prescription"
  //                   : "Patient Prescription",
  //             ),
  //           ),
  //           body: SafeArea(
  //               child: Form(
  //               key: _formKey,
  //               child: SingleChildScrollView(
  //                 padding: const EdgeInsets.all(16),
  //                 child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.stretch,
  //                 children: [
  //                   _buildPatientSection(),
  //                   const SizedBox(height: 16),
  //                   _buildConsultationSection(),
  //                   const SizedBox(height: 16),
  //                   _buildMedicineSection(),
  //                   const SizedBox(height: 24),
  //                   _buildGenerateButton(),
  //                 ],
  //               ),
  //             ),
  //           ),
  //           ),
  //         );
  //       },
  //     ),
  //   );
  // }

  //-------------------------------------------------------------------------
  // Patient Section
  //-------------------------------------------------------------------------

  Widget _buildPatientSection() {
    final isNew = widget.mode == PatientMode.newPatient;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isNew ? "Patient Details" : "Patient",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            if (!isNew)
              _buildExistingPatientHeader()
            else
              _buildNewPatientForm(),
          ],
        ),
      ),
    );
  }

  //-------------------------------------------------------------------------
  // Existing patient
  //-------------------------------------------------------------------------

  


Widget _buildExistingPatientHeader() {
  final patient = controller.currentPatient;

  if (patient == null) {
    return const Text(
      "Patient information unavailable.",
    );
  }

  final hasAbhaId =
      patient.abhaId != null &&
      patient.abhaId!.trim().isNotEmpty;

  final identifierLabel = hasAbhaId ? 'ABHA ID' : 'PPID';

  final identifierValue = hasAbhaId
      ? patient.abhaId!
      : patient.ppid;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // ABHA ID / PPID — FIRST ROW
      if (identifierValue.trim().isNotEmpty) ...[
        Text(
          '$identifierLabel: $identifierValue',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
      ],

      // PATIENT NAME — SECOND ROW
      Text(
        patient.fullName,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),

      const SizedBox(height: 16),

      _patientInfoRow(
        "DOB",
        patient.dob == null ? "-" : _formatDate(patient.dob!),
      ),

      _patientInfoRow(
        "Gender",
        patient.gender,
      ),

      _patientInfoRow(
        "Mobile",
        patient.mobile,
      ),

      _patientInfoRow(
        "Address",
        [
          patient.addressLine1,
          patient.addressLine2,
          patient.city,
          patient.state,
          patient.pinCode,
        ]
            .where((value) => value.trim().isNotEmpty)
            .join(", "),
      ),
    ],
  );
}


  Widget _patientInfoRow(
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 6,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? "-" : value,
            ),
          ),
        ],
      ),
    );
  }



//-------------------------------------------------------------------------
// Extract ABHA ID from ABHA Card QR content
//-------------------------------------------------------------------------

String? _extractAbhaId(String rawValue) {
  String? hidnValue;

  // First, try parsing the QR content as JSON.
  try {
    final decoded = jsonDecode(rawValue);

    if (decoded is Map) {
      hidnValue = decoded["hidn"]?.toString();
    }
  } catch (_) {
    // Try extracting hidn from JSON-like content.
  }

  // Fallback for JSON-like content.
  if (hidnValue == null || hidnValue.isEmpty) {
    final match = RegExp(
      r'"hidn"\s*:\s*"([^"]+)"',
    ).firstMatch(rawValue);

    hidnValue = match?.group(1);
  }

  // If the QR is not JSON, accept only a standalone number.
  if (hidnValue == null || hidnValue.isEmpty) {
    final standaloneValue = rawValue.trim();

    final normalized = standaloneValue.replaceAll(
      RegExp(r'[\s-]'),
      '',
    );

    if (!RegExp(r'^\d{14}$').hasMatch(normalized)) {
      return null;
    }

    return normalized;
  }

  // Normalize the hidn value.
  final abhaId = hidnValue.replaceAll(
    RegExp(r'[\s-]'),
    '',
  );

  if (!RegExp(r'^\d{14}$').hasMatch(abhaId)) {
    return null;
  }

  return abhaId;
}



DateTime? _parseAbhaDob(String? value) {
  if (value == null || value.trim().isEmpty) {
    return null;
  }

  final input = value.trim();

  // Supports DD-MM-YYYY and DD/MM/YYYY.
  final parts = input.split(RegExp(r'[-/]'));

  if (parts.length == 3) {
    final first = int.tryParse(parts[0]);
    final second = int.tryParse(parts[1]);
    final third = int.tryParse(parts[2]);

    if (first != null && second != null && third != null) {
      int day;
      int month;
      int year;

      if (parts[0].length == 4) {
        // YYYY-MM-DD
        year = first;
        month = second;
        day = third;
      } else {
        // DD-MM-YYYY
        day = first;
        month = second;
        year = third;
      }

      if (year >= 1900 &&
          month >= 1 &&
          month <= 12 &&
          day >= 1 &&
          day <= 31) {
        final date = DateTime(year, month, day);

        // Reject invalid dates such as 31 February.
        if (date.year == year &&
            date.month == month &&
            date.day == day) {
          return date;
        }
      }
    }
  }

  return null;
}

String? _mapAbhaGender(String? value) {
  switch (value?.trim().toUpperCase()) {
    case 'M':
    case 'MALE':
      return 'Male';

    case 'F':
    case 'FEMALE':
      return 'Female';

    case 'O':
    case 'OTHER':
      return 'Other';

    default:
      return null;
  }
}

void _populateFromAbhaQr(String rawValue) {
  try {
    final decoded = jsonDecode(rawValue);

    if (decoded is! Map) {
      throw const FormatException('Invalid ABHA QR data.');
    }

    final data = Map<String, dynamic>.from(decoded);

    final abhaId = _extractAbhaId(rawValue);

    if (abhaId == null) {
      throw const FormatException('Invalid ABHA ID.');
    }

    //===============================================================
    // NAME
    //===============================================================

    final fullName = data['name']?.toString().trim() ?? '';

    final nameParts = fullName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    final firstName = nameParts.isNotEmpty ? nameParts.first : '';
    final lastName = nameParts.length > 1 ? nameParts.last : '';
    final middleName = nameParts.length > 2
        ? nameParts.sublist(1, nameParts.length - 1).join(' ')
        : '';

    //===============================================================
    // ADDRESS
    //===============================================================

    final address = data['address']?.toString().trim() ?? '';

    final addressParts = address
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();

    final addressLine1 =
        addressParts.isNotEmpty ? addressParts.first : '';

    final addressLine2 = addressParts.length > 1
        ? addressParts.sublist(1).join(', ')
        : '';

    //===============================================================
    // DATE OF BIRTH
    //===============================================================

    final dob = _parseAbhaDob(data['dob']?.toString());

    //===============================================================
    // POPULATE FORM
    //===============================================================

    setState(() {
      _hasAbhaId = true;

      _abhaIdController.text = abhaId;

      _firstNameController.text = firstName;
      _middleNameController.text = middleName;
      _lastNameController.text = lastName;

      
      final scannedGender = _mapAbhaGender(data['gender']?.toString());

      if (scannedGender != null) {
        _gender = scannedGender;
      }

      _dob = dob;
      _dobController.text =
          dob == null ? '' : _formatDate(dob);

      _mobileController.text =
          data['mobile']?.toString() ?? '';

      _address1Controller.text = addressLine1;
      _address2Controller.text = addressLine2;

      _cityController.text =
          data['district_name']?.toString() ?? '';

      _stateController.text =
          data['state name']?.toString() ?? '';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'ABHA details scanned and populated successfully.',
        ),
      ),
    );
  } catch (error) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Unable to read ABHA card details. Please scan again.',
        ),
      ),
    );
  }
}



//-------------------------------------------------------------------------
// Scan ABHA Card QR Code
//-------------------------------------------------------------------------

Future<void> _scanAbhaCard() async {
  FocusScope.of(context).unfocus();

  final scannedValue = await Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (_) => const PpidQrScannerScreen(title: 'Scan ABHA Card',
  instruction: 'Place the ABHA card QR code inside the frame.',
),
    ),
  );

  if (!mounted) {
    return;
  }

  if (scannedValue == null || scannedValue.trim().isEmpty) {
    return;
  }
    _populateFromAbhaQr(scannedValue);
  

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text("ABHA ID scanned successfully."),
    ),
  );
}
  Future<void> _scanGuardianIdentifier() async {
  FocusScope.of(context).unfocus();

  final scannedValue = await Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (_) => const PpidQrScannerScreen(
        title: 'Scan Guardian ID',
        instruction: 'Place the Guardian PPID or ABHA QR code inside the frame.',
      ),
    ),
  );

  if (!mounted || scannedValue == null || scannedValue.trim().isEmpty) {
    return;
  }

  // ABHA QR codes contain JSON with the "hidn" field.
  // A standalone 14-digit ABHA number is also accepted.
  final abhaId = _extractAbhaId(scannedValue);

  String guardianIdentifier;

  if (abhaId != null) {
    guardianIdentifier = abhaId;
  } else {
    // Otherwise, treat the scanned content as a PPID.
    final rawIdentifier = scannedValue.trim();

    // Do not submit an unrecognized JSON payload as a PPID.
    if (rawIdentifier.startsWith('{')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid ABHA or PPID QR code. Please scan again.'),
        ),
      );
      return;
    }

    guardianIdentifier = rawIdentifier.toUpperCase();
  }

  setState(() {
    _guardianPPIDController.text = guardianIdentifier;
  });

  await _loadGuardianDetails(guardianIdentifier);
}

  //-------------------------------------------------------------------------
  // New Patient Form
  //-------------------------------------------------------------------------

  Widget _buildNewPatientForm() {
  return Column(
    children: [

      //===============================================================
      // ABHA ID - FIRST CONTROL
      //===============================================================

      DropdownButtonFormField<bool>(
        initialValue: _hasAbhaId,
        isExpanded: true,
        decoration: const InputDecoration(
          labelText: "Does the patient have an ABHA ID? *",
          border: OutlineInputBorder(),
        ),
        hint: const Text("Select Yes or No"),
        items: const [
          DropdownMenuItem<bool>(
            value: true,
            child: Text("Yes"),
          ),
          DropdownMenuItem<bool>(
            value: false,
            child: Text("No"),
          ),
        ],
        onChanged: controller.isLoading
            ? null
            : (value) {
                setState(() {
                  _hasAbhaId = value;

                  if (value != true) {
                    _abhaIdController.clear();
                  }
                });
              },
      ),

      if (_hasAbhaId == true) ...[
        const SizedBox(height: 12),

        TextFormField(
          controller: _abhaIdController,
          enabled: !controller.isLoading,
          keyboardType: TextInputType.number,
          maxLength: 14,
          validator: Validator.apply<String>(
              context,
              [
                const RequiredValidation<String>(),
                const AbhaIdValidation(),
                const MaxLengthValidation(14),
              ],
            ),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          decoration: InputDecoration(
            labelText: "ABHA ID *",
            hintText: "Enter 14-digit ABHA ID",
            helperText: "Enter manually or scan the ABHA card.",
            counterText: "",
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.badge_outlined),
            suffixIcon: IconButton(
              tooltip: "Scan ABHA Card QR Code",
              icon: const Icon(Icons.qr_code_scanner),
              onPressed: controller.isLoading
                  ? null
                  : _scanAbhaCard,
            ),
          ),
        ),
      ],

      const SizedBox(height: 12),

      //===============================================================
      // PATIENT NAME
      //===============================================================

      

_textField(
  "First Name",
  _firstNameController,
  required: true,
  maxLength: 50,
  validations: [
    const NameValidation(),
  ],
),

_textField(
  "Middle Name",
  _middleNameController,
  maxLength: 50,
  validations: [
    const NameValidation(),
  ],
),

_textField(
  "Last Name",
  _lastNameController,
  required: true,
  maxLength: 50,
  validations: [
    const NameValidation(),
  ],
),



        const SizedBox(height: 12),




       TextFormField(
  controller: _guardianPPIDController,
  focusNode: _guardianFocusNode,
  enabled: !controller.isLoading,
  textCapitalization: TextCapitalization.characters,
  autocorrect: false,
  maxLength: 14,
inputFormatters: [
  LengthLimitingTextInputFormatter(14),
],

  onFieldSubmitted: (_) {
    FocusScope.of(context).unfocus();
  },

  decoration: InputDecoration(
    labelText: "Guardian / Head of Family ID",
    labelStyle: TextStyle(fontSize: 15),
    hintText: "Enter or scan PPID / ABHA ID",
    helperText:
        "Optional. Enter or scan the guardian's ID to retrieve address and contact details.",
        helperMaxLines: 2,
    prefixIcon: const Icon(Icons.family_restroom),
    suffixIcon: IconButton(
      tooltip: "Scan Guardian PPID / ABHA QR Code",
      icon: const Icon(Icons.qr_code_scanner_rounded),
      onPressed: controller.isLoading
          ? null
          : _scanGuardianIdentifier,
    ),
    border: const OutlineInputBorder(),
  ),
),

 // Date of Birth — full width

 _dateField(
  "Date of Birth",
  _dobController,
  onTap: _selectDob,
  validator: Validator.apply<String>(
    context,
    [
      const DateOfBirthValidation(),
    ],
  ),
),

 // Gender and Blood Group — side by side

 Row(
   children: [
     Expanded(
       child: DropdownButtonFormField<String>(
         initialValue: _gender,
         isExpanded: true,
         decoration: const InputDecoration(
           labelText: "Gender",
           border: OutlineInputBorder(),
         ),
         items: const [
           DropdownMenuItem(
             value: "Male",
             child: Text("Male"),
           ),
           DropdownMenuItem(
             value: "Female",
             child: Text("Female"),
           ),
           DropdownMenuItem(
             value: "Other",
             child: Text("Other"),
           ),
         ],
         onChanged: (value) {
           if (value != null) {
             setState(() {
               _gender = value;
             });
           }
         },
       ),
     ),

     const SizedBox(width: 12),

     Expanded(
       child: DropdownButtonFormField<String>(
         initialValue: _selectedBloodGroup,
         isExpanded: true,
         decoration: const InputDecoration(
           labelText: "Blood Group",
           labelStyle: TextStyle(fontSize: 15),
          //floatingLabelStyle: TextStyle(fontSize: 20),
           border: OutlineInputBorder(),
         ),
         items: _bloodGroups
             .map(
               (bg) => DropdownMenuItem(
                 value: bg,
                 child: Text(bg),
               ),
             )
             .toList(),
         onChanged: (value) {
           setState(() {
             _selectedBloodGroup = value;
           });
         },
       ),
     ),
   ],
 ),

 const SizedBox(height: 12),

        

        const SizedBox(height: 12),

        _textField(
            "Mobile",
            _mobileController,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            validations: [
              const MobileNumberValidation(required: false),
            ],
          ),

          _textField(
          "Email",
          _loginEmailController,
          keyboardType: TextInputType.emailAddress,
          maxLength: 254,
          validations: [
            const EmailValidation(),
          ],
        ),

        _textField(
          "Address Line 1",
          _address1Controller,
           maxLength: 100,
        ),

        _textField(
          "Address Line 2",
          _address2Controller,
           maxLength: 100,
        ),

        Row(
          children: [
            Expanded(
              child: _textField(
                "City",
                _cityController,
                 maxLength: 50,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _textField(
                "State",
                _stateController,
                 maxLength: 50,
              ),
            ),
          ],
        ),
        const SizedBox(height: 0),

// Country
        DropdownButtonFormField<String>(
          initialValue: _selectedCountryId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: "Country *",
            border: OutlineInputBorder(),
          ),
          items: widget.masterData.countries
              .map(
                (country) => DropdownMenuItem<String>(
                  value: country.id,
                  child: Text(
                    country.countryName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: controller.isLoading
              ? null
              : (value) {
                  setState(() {
                    _selectedCountryId = value;
                  });
                },
        ),

        const SizedBox(height: 12),
        _textField(
        "PIN Code",
        _pinCodeController,
        keyboardType: TextInputType.number,
        maxLength: 6,
        inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        ],
        validations: [
        const PinCodeValidation(),
        ],
        ),
      ],
    );
  }

  //-------------------------------------------------------------------------
  // Consultation
  //-------------------------------------------------------------------------

  
Widget _buildConsultationSection() {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Consultation",
            style: Theme.of(context).textTheme.titleLarge,
          ),

          const SizedBox(height: 12),

          //===============================================================
          // HEIGHT SECTION
          //===============================================================

          const Text(
            "Height",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: _textField(
                  "Feet (ft)",
                  _heightFeetController,
                  keyboardType: TextInputType.number,
                  maxLength: 1,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  validations: [
                    const HeightFeetValidation(),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _textField(
                  "Inches (in)",
                  _heightInchesController,
                  keyboardType: TextInputType.number,
                  maxLength: 2,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  validations: [
                    const HeightInchesValidation(),
                  ],
                ),
              ),
            ],
          ),

          //===============================================================
          // WEIGHT SECTION — FULL WIDTH
          //===============================================================

                      _textField(
              "Weight (kg)",
              _weightController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              maxLength: 6,
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r'^\d{0,3}(\.\d{0,2})?$'),
                ),
              ],
              validations: [
                const NumericRangeValidation(
                  min: 0.1,
                  max: 300,
                  fieldName: 'Weight',
                ),
                const DecimalPrecisionValidation(
                  decimalPlaces: 2,
                  fieldName: 'Weight',
                ),
              ],
            ),

          const SizedBox(height: 12),

          //===============================================================
          // BLOOD PRESSURE
          //===============================================================

          Row(
            children: [
              Expanded(
                child: _textField(
                  "Systolic BP",
                  _systolicBPController,
                  keyboardType: TextInputType.number,
                  maxLength: 3,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  validations: [
                    const NumericRangeValidation(
                      min: 50,
                      max: 300,
                      fieldName: 'Systolic BP',
                    ),
                  ],
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  "/",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Expanded(
                child: _textField(
                  "Diastolic BP",
                  _diastolicBPController,
                  keyboardType: TextInputType.number,
                  maxLength: 3,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  validations: [
                    const NumericRangeValidation(
                      min: 30,
                      max: 200,
                      fieldName: 'Diastolic BP',
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          //===============================================================
          // CONSULTATION DETAILS
          //===============================================================

          _textField(
            "Chief Complaint",
            _chiefComplaintController,
            maxLines: 3,
            maxLength: 500,
          ),

          _textField(
            "Examination",
            _examinationController,
            maxLines: 3,
             maxLength: 1000,
          ),

          _textField(
            "Diagnosis",
            _diagnosisController,
            maxLines: 3,
            maxLength: 500,
          ),

          _textField(
            "Advice",
            _adviceController,
            maxLines: 3,
            maxLength: 1000,
          ),

          _dateField(
            "Follow-up Date",
            _followUpDateController,
            onTap: _selectFollowUpDate,
          ),

          _textField(
            "Remarks",
            _remarksController,
            maxLines: 3,
            maxLength: 500,
          ),
        ],
      ),
    ),
  );
}


  //-------------------------------------------------------------------------
  // Medicines
  //-------------------------------------------------------------------------

  Widget _buildMedicineSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Medicines",
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                FilledButton.icon(
                  onPressed: _addMedicine,
                  icon: const Icon(
                    Icons.add,
                  ),
                  label: const Text(
                    "Add Medicine",
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (controller.prescriptions.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(
                  vertical: 20,
                ),
                child: Center(
                  child: Text(
                    "No medicines added.",
                  ),
                ),
              )
            else
              ...controller.prescriptions.asMap().entries.map(
                    (entry) => _medicineTile(
                      entry.key,
                      entry.value,
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _medicineTile(
    int index,
    Prescriptiondata medicine,
  ) {
    return Card(
      margin: const EdgeInsets.only(
        bottom: 8,
      ),
      child: ListTile(
        title: Text(
          medicine.drugName,
        ),
        subtitle: Text(
          medicine.remarks,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(
                Icons.edit,
              ),
              onPressed: () => _editMedicine(
                index,
                medicine,
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.delete,
              ),
              onPressed: () => _deleteMedicine(
                index,
              ),
            ),
          ],
        ),
      ),
    );
  }

  //-------------------------------------------------------------------------
  // Add medicine
  //-------------------------------------------------------------------------

  Future<void> _addMedicine() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddPrescription(
          title: "Add Medicine",
        ),
      ),
    );

    if (result == null) {
      return;
    }

    controller.addMedicine(
      result,
    );

    setState(() {});
  }

  //-------------------------------------------------------------------------
  // Edit medicine
  //-------------------------------------------------------------------------

  Future<void> _editMedicine(
    int index,
    Prescriptiondata medicine,
  ) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddPrescription(
          title: "Edit Medicine",
          existingPrescription: medicine,
        ),
      ),
    );

    if (result == null) {
      return;
    }

    controller.updateMedicine(
      index,
      result,
    );

    setState(() {});
  }

  //-------------------------------------------------------------------------
  // Delete medicine
  //-------------------------------------------------------------------------

  void _deleteMedicine(
    int index,
  ) {
    controller.deleteMedicine(
      index,
    );

    setState(() {});
  }

  double? _getHeightCm() {
    final feetText = _heightFeetController.text.trim();

    final inchesText = _heightInchesController.text.trim();

    if (feetText.isEmpty && inchesText.isEmpty) {
      return null;
    }

    final feet = double.tryParse(feetText) ?? 0;

    final inches = double.tryParse(inchesText) ?? 0;

    if (feet < 0 || inches < 0) {
      return null;
    }

    return ((feet * 12) + inches) * 2.54;
  }

  double? _getWeightKg() {
    final value = _weightController.text.trim();

    if (value.isEmpty) {
      return null;
    }

    return double.tryParse(value);
  }

  int? _getSystolicBP() {
    final value = _systolicBPController.text.trim();

    if (value.isEmpty) {
      return null;
    }

    return int.tryParse(value);
  }

  int? _getDiastolicBP() {
    final value = _diastolicBPController.text.trim();

    if (value.isEmpty) {
      return null;
    }

    return int.tryParse(value);
  }
  //-------------------------------------------------------------------------
  // Generate
  //-------------------------------------------------------------------------

  

  Widget _buildGenerateButton() {
  return SizedBox(
    height: 52,
    child: FilledButton.icon(
      onPressed: controller.canGenerateNext
          ? _generatePrescription
          : null,
      icon: const Icon(Icons.print),
      label: const Text('Generate Prescription'),
    ),
  );
}



  Patient _buildNewPatient() {
    return Patient(
      id: "",
      ppid: "",
       abhaId: _hasAbhaId == true
      ? _abhaIdController.text.trim()
      : null,
      firstName: _firstNameController.text.trim(),
      middleName: _middleNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      guardianPPID: _guardianPPIDController.text.trim().isEmpty
          ? null
          : _guardianPPIDController.text.trim().toUpperCase(),
      dob: _dob,
      gender: _gender,
      mobile: _mobileController.text.trim(),
      loginEmail: _loginEmailController.text.trim(),
      bloodGroup: _selectedBloodGroup,
      addressLine1: _address1Controller.text.trim(),
      addressLine2: _address2Controller.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      countryId: _selectedCountryId!,
      pinCode: _pinCodeController.text.trim(),
    );
  }

  
Future<bool> _validateVitals() async {
  final systolic = _systolicBPController.text.trim();
  final diastolic = _diastolicBPController.text.trim();

  //===============================================================
  // BLOOD PRESSURE VALIDATION
  //===============================================================

  if (systolic.isEmpty && diastolic.isEmpty) {
    // Both fields are optional.
  } else if (systolic.isEmpty || diastolic.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Please enter both systolic and diastolic BP.",
        ),
      ),
    );

    return false;
  }

  if (systolic.isNotEmpty && diastolic.isNotEmpty) {
  final systolicValue = int.tryParse(systolic);
  final diastolicValue = int.tryParse(diastolic);

  if (systolicValue != null &&
      diastolicValue != null &&
      systolicValue <= diastolicValue) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Systolic BP must be greater than diastolic BP.",
        ),
      ),
    );

    return false;
  }
}

  //===============================================================
  // FOLLOW-UP DATE CONFIRMATION
  //===============================================================

  if (_followUpDate == null) {
    final proceed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Follow-up Date Missing"),
          content: const Text(
            "You have not entered a follow-up date.\n\n"
            "Are you sure you want to generate this "
            "prescription without a follow-up date?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text("Go Back"),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text("Continue"),
            ),
          ],
        );
      },
    );

    if (!mounted) {
  return false;
}

if (proceed != true) {
  // Return focus to the Follow-up Date field
  await Future.delayed(
    const Duration(milliseconds: 200),
  );

  if (!mounted) {
    return false;
  }

  await _selectFollowUpDate();

  return false;
}
  }

  return true;
}


Future<void> _generatePrescription() async {

  //===============================================================
  // FORM VALIDATION
  //===============================================================

  FocusScope.of(context).unfocus();

if (!_formKey.currentState!.validate()) {

  await _focusFirstInvalidTextField();

  return;
}

  //===============================================================
  // VITALS AND FOLLOW-UP VALIDATION
  //===============================================================

  final isValid = await _validateVitals();

if (!mounted || !isValid) {
  return;
}

//=========================================================================
// Apply Latest Application Layout
//=========================================================================

    final applicationController = context.read<ApplicationController>();

    final latestLayout = applicationController.prescriptionLayout;

    controller.updatePrescriptionLayout(
      latestLayout,
    );

    // =========================================================================
    // Build patient from NEW patient form
    // =========================================================================

    if (widget.mode == PatientMode.newPatient) {
      if (_firstNameController.text.trim().isEmpty ||
          _lastNameController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "First Name and Last Name are required.",
            ),
          ),
        );

        return;
      }

      //-----------------------------------------------------------------
// ABHA ID validation
//-----------------------------------------------------------------

if (_hasAbhaId == null) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        "Please indicate whether the patient has an ABHA ID.",
      ),
    ),
  );

  return;
}

if (_hasAbhaId == true) {
  final abhaId = _abhaIdController.text.trim();

  if (!RegExp(r'^\d{14}$').hasMatch(abhaId)) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Please enter a valid 14-digit ABHA ID.",
        ),
      ),
    );

    return;
  }
}

      if (_selectedCountryId == null || _selectedCountryId!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Please select a country.",
            ),
          ),
        );

        return;
      }

      final patient = _buildNewPatient();

      controller.setPatient(patient);
    }

    // =========================================================================
    // Copy UI values into the prescription ViewModel
    // =========================================================================

    controller.prescription
      ..chiefComplaint = _chiefComplaintController.text.trim()
      ..examination = _examinationController.text.trim()
      ..diagnosis = _diagnosisController.text.trim()
      ..advice = _adviceController.text.trim()
      ..remarks = _remarksController.text.trim()
      ..followUpDate = _followUpDate
      ..heightCm = _getHeightCm()
      ..weightKg = _getWeightKg()
      ..systolicBP = _getSystolicBP()
      ..diastolicBP = _getDiastolicBP();

    controller.prescription.printLetterHead = controller.printLetterhead;

    
    // =========================================================================
    // Activate Global Loader
    // All interactive validation is now complete.
    // =========================================================================

    final loader = context.read<GlobalLoader>();

    loader.show(
      message: 'Generating prescription...',
    );

    await WidgetsBinding.instance.endOfFrame;

    Uint8List? pdfBytes;

    try {
      // =========================================================================
      // Persist prescription
      // =========================================================================

      final result = await controller.generatePrescription();

      if (!mounted) return;

      if (!result.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
          ),
        );

        return;
      }

      // =========================================================================
      // Extract backend response
      // =========================================================================

      if (result.data is! Map) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Prescription was saved, but PDF data was not returned.",
            ),
          ),
        );

        return;
      }

      final data = Map<String, dynamic>.from(
        result.data as Map,
      );

      // =========================================================================
      // Extract persisted snapshot
      // =========================================================================

      final snapshotJson = data["snapshot"];

      if (snapshotJson is! Map) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Prescription was saved, but its snapshot was not returned.",
            ),
          ),
        );

        return;
      }

      final snapshot = PrescriptionSnapshot.fromJson(
        Map<String, dynamic>.from(snapshotJson),
      );

      // =========================================================================
      // Prescription date
      // =========================================================================

      final prescriptionDate = data["prescriptionDate"]?.toString();

      if (prescriptionDate == null || prescriptionDate.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Prescription was saved, but its date was not returned.",
            ),
          ),
        );

        return;
      }

      // =========================================================================
      // Patient QR
      // =========================================================================

      final patientIdentifier =
          snapshot.patient.abhaId?.trim().isNotEmpty == true
              ? snapshot.patient.abhaId!.trim()
              : snapshot.patient.ppid;

      final prescriptionQrData =
          _buildPatientQrData(patientIdentifier);

      // =========================================================================
      // Generate PDF
      // =========================================================================

      final doctorId = applicationController.currentDoctorId;

      final doctorProfile =
          applicationController.masterData.doctorProfile;

      if (doctorId == null || doctorId.isEmpty) {
        throw Exception('Doctor ID is not available.');
      }

      pdfBytes = await pdfService.generatePrescriptionPdf(
        doctorId: doctorId,
        doctorProfile: doctorProfile,
        snapshot: snapshot,
        selectedTheme: latestLayout.selectedTheme,
        prescriptionQrData: prescriptionQrData,
        prescriptionDate: _formatPrescriptionDate(
          prescriptionDate,
        ),
      );

    } catch (error, stackTrace) {
      ErrorHandler.handle(error, stack: stackTrace);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Unable to generate prescription: $error",
            ),
          ),
        );
      }

      return;

    } finally {
      // Always hide the loader, including on failure or early return.
      loader.hide();
    }

    // =========================================================================
    // Open Print Preview
    // Loader is already hidden because the PDF is ready.
    // =========================================================================

    if (!mounted || pdfBytes == null) {
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PrintPreviewScreen(
          pdfBytes: pdfBytes!,
        ),
      ),
    );
}
    



  String _buildPatientQrData(
    String ppid,
  ) {
    return ppid.trim();
  }

  String _formatPrescriptionDate(
    String value,
  ) {
    final date = DateTime.tryParse(value);

    if (date == null) {
      return value;
    }

    return _formatDate(date);
  }
  //-------------------------------------------------------------------------
  // Date picker
  //-------------------------------------------------------------------------

  Future<void> _selectDob() async {
  final today = DateUtils.dateOnly(DateTime.now());

  // Patient cannot be older than 120 years.
  final earliestAllowedDate = DateTime(
    today.year - 120,
    today.month,
    today.day,
  );

  final date = await showDatePicker(
    context: context,
    firstDate: earliestAllowedDate,
    lastDate: today,
    initialDate: _dob ?? DateTime(1990),
  );

  if (date == null || !mounted) {
    return;
  }

  setState(() {
    _dob = date;
    _dobController.text = _formatDate(date);
  });
}

  //-------------------------------------------------------------------------
// Focus First Invalid Text Field
//-------------------------------------------------------------------------

Future<void> _focusFirstInvalidTextField() async {

  // Allow validation errors to be rendered first.
  await WidgetsBinding.instance.endOfFrame;

  if (!mounted) return;

  // Map preserves insertion order, matching the order in which
  // the text fields are constructed in the form.
  for (final entry in _textFieldKeys.entries) {

    final fieldState = entry.value.currentState;

    if (fieldState?.hasError == true) {

      _textFieldFocusNodes[entry.key]?.requestFocus();

      return;
    }
  }
}

  Future<void> _selectFollowUpDate() async {
  final today = DateUtils.dateOnly(DateTime.now());

  final firstAllowedDate = today.add(
    const Duration(days: 1),
  );

  final date = await showDatePicker(
    context: context,
    firstDate: firstAllowedDate,
    lastDate: today.add(
      const Duration(days: 3650),
    ),
    initialDate: _followUpDate ?? firstAllowedDate,
  );

  if (date == null || !mounted) {
    return;
  }

  setState(() {
    _followUpDate = date;
    _followUpDateController.text = _formatDate(date);
  });
}

  //-------------------------------------------------------------------------
  // Common Text Field
  //-------------------------------------------------------------------------
  Widget _textField(
  String label,
  TextEditingController controller, {
  bool required = false,
  int maxLines = 1,
  TextInputType? keyboardType,
  double? labelFontSize,
  int? maxLength,
  List<Validation<String>> validations = const [],
  List<TextInputFormatter> inputFormatters = const [],
}) {

  final fieldKey = _textFieldKeys.putIfAbsent(
  controller,
  () => GlobalKey<FormFieldState<String>>(),
);

final fieldFocusNode = _textFieldFocusNodes.putIfAbsent(
  controller,
  () => FocusNode(),
);

  final fieldValidations = <Validation<String>>[
    if (required) const RequiredValidation<String>(),
    ...validations,
  ];

  return Padding(
    padding: const EdgeInsets.only(
      bottom: 12,
    ),
   child: TextFormField(
  key: fieldKey,
  controller: controller,
  focusNode: fieldFocusNode,
  
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      inputFormatters: [
        ...inputFormatters,
        if (maxLength != null)
          LengthLimitingTextInputFormatter(maxLength),
      ],
      validator: fieldValidations.isEmpty
          ? null
          : Validator.apply<String>(
              context,
              fieldValidations,
            ),
      decoration: InputDecoration(
        labelText: required ? "$label *" : label,
        labelStyle: labelFontSize == null
            ? null
            : TextStyle(fontSize: labelFontSize),
        floatingLabelStyle: labelFontSize == null
            ? null
            : TextStyle(
                fontSize: labelFontSize,
                color: Theme.of(context).colorScheme.primary,
              ),
        counterText: "",
        border: const OutlineInputBorder(),
      ),
    ),
  );
}



Widget _dateField(
  String label,
  TextEditingController controller, {
  required VoidCallback onTap,
  FormFieldValidator<String>? validator,
}) {
  return Padding(
    padding: const EdgeInsets.only(
      bottom: 12,
    ),
    child: TextFormField(
      controller: controller,
      readOnly: true,
      showCursor: false,
      enableInteractiveSelection: false,
      onTap: onTap,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          tooltip: 'Select $label',
          icon: const Icon(Icons.calendar_today),
          onPressed: onTap,
        ),
      ),
    ),
  );
}


  
}
