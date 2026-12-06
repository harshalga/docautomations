


import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';


/// base class for all validations.
abstract class Validation<T> {
  const Validation();

  /// Validates the given [value] and returns an error message if validation fails.
  /// 
  /// if the validation passes, it should return `null`.
  String? validate(BuildContext context, T? value);
}

class RequiredSwitchValidation<T> extends Validation<T> {
  final bool Function(T value)? isSelected;

  const RequiredSwitchValidation({this.isSelected});

  @override
  String? validate(BuildContext context, T? value) {
    if (value == null) {
      return 'Please make a selection';
    }

    if (isSelected != null && !isSelected!(value)) {
      return 'Please make a selection';
    }

    if (value is bool && value == false) {
      return 'Please make a selection';
    }

    return null;
  }
}

/// a validation that checks if the value is required.
class RequiredValidation<T> extends Validation<T> {
  
  const RequiredValidation({this.isExist});

 
  final bool Function(T value)? isExist;

  @override
  String? validate(BuildContext context, T? value) {
    if (value == null) {
      return 'This field is required';
    }

    if (isExist != null && !isExist!(value)) {
      return 'This field is required';
    }

    if (value is String && (value as String).trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }
}
class WebsiteValidation extends Validation<String> {
  const WebsiteValidation();

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final input = value.trim();

    final normalized = input.contains('://')
        ? input
        : 'https://$input';

    final uri = Uri.tryParse(normalized);

    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        !uri.host.contains('.') ||
        uri.host.startsWith('.') ||
        uri.host.endsWith('.')) {
      return 'Enter a valid website address';
    }

    return null;
  }
}
// class MobileNumberValidation extends Validation<String> {
//   const MobileNumberValidation();

//   @override
//   String? validate(BuildContext context, String? value) {
//     if (value == null || value.trim().isEmpty) {
//       return 'Contact number is required';
//     }

//     if (!RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
//       return 'Enter a valid 10-digit mobile number';
//     }

//     return null;
//   }
// }

class PeriodbasedValidation extends Validation<String>
{ String? selectedlabel;
   PeriodbasedValidation( {required this.selectedlabel});
  @override
  String? validate(BuildContext context,String?  value) {
    if (value == null) return null;


    try{
   // print('The value $selectedlabel??' );
    // TODO: implement validate
    if (selectedlabel=='days')
    {
      if (int.parse(value) >31)
      {
        return 'Days cannot be greater than 31 !!!';
      }
      else 
      {return null;}
    }
    else
    {
      if (int.parse(value)>12)
      {
        return 'Months cannot be greater than 12 !!!';
      }else 
      {return null;}
    }
   }on Exception
    catch (e)
    {
      print(e.toString());
      throw e.toString();
    } 
  }}

  class DosageValidation extends Validation<String> {
  final String medicineType;

  DosageValidation(this.medicineType);

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter dosage";
    }

    final num? dose = num.tryParse(value);
    if (dose == null) return "Enter a valid number";

    switch (medicineType) {
      case "Tablet":
      case "Capsule":
        if (dose < 1 || dose > 2000) {
          return "Tablet dosage must be between 1–2000 mg";
        }
        break;

      case "Syrup":
        if (dose < 1 || dose > 50) {
          return "Syrup dosage must be between 1–50 ml";
        }
        break;

      case "Drops":
        if (dose < 1 || dose > 10) {
          return "Drops must be between 1–10";
        }
        break;

      case "Inhalation":
        if (dose < 1 || dose > 10) {
          return "Puffs must be between 1–10";
        }
        break;

      default:
        return null; // Ointment / Others → No dosage
    }

    return null;
  }
}


class AgeValidation extends Validation<String> {
  const AgeValidation();

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final age = int.tryParse(value.trim());

    if (age == null || age < 0 || age > 120) {
      return 'Enter a valid age between 0 and 120 years';
    }

    return null;
  }
}
/// a validation that checks if the value is a valid email.
class NumericValidation extends Validation<String> {
  const NumericValidation();

  @override
  String? validate(BuildContext context, String? value) {
    final numericRegex = RegExp(r'^\d+$');

    if (value == null) return null;
    if (!numericRegex.hasMatch(value)) {
      return 'Please enter numeric value only!!!';
    }
    return null;
  }
}

/// A validation that checks if the value is a strict valid double.
/// Only integers or proper decimals allowed (e.g., 12 or 12.34).
class DoubleValidation extends Validation<String> {
  const DoubleValidation();

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) return null;

    // Strict pattern: at least one digit, optional decimal with digits
    final strictDoubleRegex = RegExp(r'^\d+(\.\d+)?$');

    if (!strictDoubleRegex.hasMatch(value)) {
      return 'Please enter a valid number (e.g., 12 or 12.5)';
    }

    return null;
  }
}


// /// a validation that checks if the value is a valid email.
// class EmailValidation extends Validation<String> {
//   const EmailValidation();

//   @override
//   String? validate(BuildContext context, String? value) {
//     final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

//     if (value == null) return null;
//     if (!emailRegex.hasMatch(value)) {
//       return 'Please enter a valid email';
//     }
//     return null;
//   }
// }

// /// a validation that checks if the value is a valid phone number.
// class RoleValidation extends Validation<Role> {
//   const RoleValidation();

//   @override
//   String? validate(BuildContext context, Role? value) {
//     if (value == Role.member) {
//       return 'Require Admin or Editor role';
//     }

//     return null;
//   }
// }

//Validation for Next follow-up date must be greater than today\'s date
class FutureDateStringValidation extends Validation<String> {
  const FutureDateStringValidation();

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.isEmpty) return null;

try
{
  final parsed = DateFormat("dd/MM/yyyy").parseStrict(value);

    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final selected = DateTime(parsed.year, parsed.month, parsed.day);

    if (selected.isBefore(todayOnly)) {
      return "Next follow-up date must be after today";
    }
    if (selected.isAtSameMomentAs(todayOnly)) {
      return "Next follow-up date cannot be today";
    }

    return null;
}
catch(e)
{
  return "Enter date as DD/MM/YYYY";
}
    
  }
}

//We can perform server side validation by passing a function that returns the error message if any, otherwise null. This allows us to integrate async server checks into our validation flow.
class ServerValidation extends Validation<String> {
  final String? Function() errorProvider;

  const ServerValidation(this.errorProvider);

  @override
  String? validate(BuildContext context, String? value) {
    return errorProvider();
  }
}


//=============================================================================
// COMMON FIELD VALIDATIONS
//=============================================================================

/// Checks the maximum permitted number of characters.
/// Empty values are allowed; use RequiredValidation separately if necessary.
class MaxLengthValidation extends Validation<String> {
  final int maxLength;

  const MaxLengthValidation(this.maxLength);

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.isEmpty) return null;

    if (value.length > maxLength) {
      return 'Maximum $maxLength characters allowed';
    }

    return null;
  }
}

/// Checks the minimum permitted number of characters.
class MinLengthValidation extends Validation<String> {
  final int minLength;

  const MinLengthValidation(this.minLength);

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) return null;

    if (value.trim().length < minLength) {
      return 'Enter at least $minLength characters';
    }

    return null;
  }
}


//=============================================================================
// PATIENT DETAILS VALIDATIONS
//=============================================================================

/// Validates patient names.
/// Allows letters, spaces, apostrophes and hyphens.
class NameValidation extends Validation<String> {
  const NameValidation();

  static final RegExp _nameRegex =
      RegExp(r"^[\p{L}][\p{L}\s'-]*$", unicode: true);

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) return null;

    if (!_nameRegex.hasMatch(value.trim())) {
      return 'Enter a valid name. Numbers and special characters are not allowed';
    }

    return null;
  }
}


/// Validates Indian mobile numbers.
/// Set required = false for optional mobile fields.
class MobileNumberValidation extends Validation<String> {
  final bool required;

  const MobileNumberValidation({this.required = true});

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Contact number is required' : null;
    }

    if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(value.trim())) {
      return 'Enter a valid 10-digit mobile number';
    }

    return null;
  }
}


/// Validates a 14-digit ABHA ID.
/// Empty values are allowed when the patient does not have an ABHA ID.
class AbhaIdValidation extends Validation<String> {
  const AbhaIdValidation();

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) return null;

    if (!RegExp(r'^[0-9]{14}$').hasMatch(value.trim())) {
      return 'ABHA ID must contain exactly 14 digits';
    }

    return null;
  }
}


/// Validates a six-digit Indian PIN code.
class PinCodeValidation extends Validation<String> {
  const PinCodeValidation();

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) return null;

    if (!RegExp(r'^[1-9][0-9]{5}$').hasMatch(value.trim())) {
      return 'Enter a valid 6-digit PIN code';
    }

    return null;
  }
}


/// Validates an email address, with a maximum length of 254 characters.
class EmailValidation extends Validation<String> {
  const EmailValidation();

  static final RegExp _emailRegex =
      RegExp(r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$");

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final email = value.trim();

    if (email.length > 254) {
      return 'Email address cannot exceed 254 characters';
    }

    if (!_emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address';
    }

    return null;
  }
}


//=============================================================================
// NUMERIC VALIDATIONS
//=============================================================================

/// Validates a numeric value within a specified range.
class NumericRangeValidation extends Validation<String> {
  final num min;
  final num max;
  final String fieldName;

  const NumericRangeValidation({
    required this.min,
    required this.max,
    required this.fieldName,
  });

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final number = num.tryParse(value.trim());

    if (number == null) {
      return 'Enter a valid $fieldName';
    }

    if (number < min || number > max) {
      return '$fieldName must be between $min and $max';
    }

    return null;
  }
}


/// Validates decimal numbers and restricts decimal places.
class DecimalPrecisionValidation extends Validation<String> {
  final int decimalPlaces;
  final String fieldName;

  const DecimalPrecisionValidation({
    this.decimalPlaces = 2,
    this.fieldName = 'Value',
  });

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final pattern = RegExp(
      decimalPlaces == 0
          ? r'^[0-9]+$'
          : '^[0-9]+(\\\\.[0-9]{1,$decimalPlaces})?\$',
    );

    if (!pattern.hasMatch(value.trim())) {
      return '$fieldName can have up to $decimalPlaces decimal places';
    }

    return null;
  }
}


//=============================================================================
// HEIGHT VALIDATIONS
//=============================================================================

/// Validates height in feet.
class HeightFeetValidation extends Validation<String> {
  const HeightFeetValidation();

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final feet = int.tryParse(value.trim());

    if (feet == null || feet < 0 || feet > 8) {
      return 'Enter height between 0 and 8 feet';
    }

    return null;
  }
}


/// Validates height in inches.
class HeightInchesValidation extends Validation<String> {
  const HeightInchesValidation();

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final inches = int.tryParse(value.trim());

    if (inches == null || inches < 0 || inches > 11) {
      return 'Inches must be between 0 and 11';
    }

    return null;
  }
}


//=============================================================================
// DATE OF BIRTH VALIDATION
//=============================================================================

/// Validates date of birth in DD/MM/YYYY format.
/// Does not allow future dates or ages exceeding 120 years.
class DateOfBirthValidation extends Validation<String> {
  const DateOfBirthValidation();

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) return null;

    try {
      final parsed = DateFormat('dd/MM/yyyy').parseStrict(value.trim());

      final today = DateTime.now();
      final todayOnly = DateTime(today.year, today.month, today.day);

      final dob = DateTime(parsed.year, parsed.month, parsed.day);

      if (dob.isAfter(todayOnly)) {
        return 'Date of birth cannot be in the future';
      }

      final earliestAllowed = DateTime(
        today.year - 120,
        today.month,
        today.day,
      );

      if (dob.isBefore(earliestAllowed)) {
        return 'Enter a valid date of birth';
      }

      return null;
    } catch (_) {
      return 'Enter date as DD/MM/YYYY';
    }
  }
}

/// a validation that checks if the value is a valid password.
class PasswordValidation extends Validation<String> {
  const PasswordValidation({
    this.minLength = 8,
    this.number = false,
    this.upperCase = false,
    this.specialChar = false,
  });

  final int minLength;
  final bool number;
  final bool upperCase;
  final bool specialChar;

  static final _numberRegex = RegExp(r'[0-9]');
  static final _upperCaseRegex = RegExp(r'[A-Z]');
  static final _specialCharRegex = RegExp(r'[!@#$%^&*(),.?":{}|<>]');

  @override
  String? validate(BuildContext context, String? value) {
    if (value?.isEmpty == true) return null;

    if (value!.length < minLength) {
      return 'Password must be at least $minLength characters';
    }

    if (number && !_numberRegex.hasMatch(value)) {
      return 'Password must contain at least one number';
    }

    if (upperCase && !_upperCaseRegex.hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }

    if (specialChar && !_specialCharRegex.hasMatch(value)) {
      return 'Password must contain at least one special character';
    }

    return null;
  }
}
