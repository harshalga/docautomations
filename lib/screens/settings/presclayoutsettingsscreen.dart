import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:docautomations/datamodels/master/image_asset.dart';

import 'package:docautomations/datamodels/master/prescription_layout.dart';
import 'package:docautomations/datamodels/master/prescription_theme.dart';

import 'package:docautomations/repositories/layout_repository.dart';
import 'package:docautomations/repositories/theme_repository.dart';

import 'package:docautomations/services/theme_cache/theme_cache_manager.dart';

import 'package:docautomations/services/logger_service.dart';

import 'dart:async';

import 'package:docautomations/controllers/application_controller.dart';
import 'package:docautomations/validationhandling/validation.dart';
import 'package:docautomations/validationhandling/validator.dart';

import 'package:docautomations/services/global_loader.dart';

// class PrescLayoutSettingsScreen extends StatefulWidget {
//   const PrescLayoutSettingsScreen({super.key});

//   @override
//   State<PrescLayoutSettingsScreen> createState() =>
//       _PrescLayoutSettingsScreenState();
// }

class PrescLayoutSettingsScreen extends StatefulWidget {
  final int resetVersion;

  const PrescLayoutSettingsScreen({
    super.key,
    this.resetVersion = 0,
  });

  @override
  State<PrescLayoutSettingsScreen> createState() =>
      _PrescLayoutSettingsScreenState();
}

class _PrescLayoutSettingsScreenState extends State<PrescLayoutSettingsScreen> {
  //===========================================================================
  // Dependencies
  //===========================================================================

  late final LayoutRepository _layoutRepository;
  late final ThemeRepository _themeRepository;
  late final ThemeCacheManager _themeCacheManager;

  //===========================================================================
  // State
  //===========================================================================

  bool _loading = true;
  bool _saving = false;
  bool _refreshingThemes = false;

  String? _errorMessage;

  PrescriptionLayout? _layout;

  List<PrescriptionTheme> _themes = [];

  String? _selectedThemeId;

  double _headerHeightCm = 5.5;
  double _footerHeightCm = 1.5;

  double _leftMarginCm = 1.0;
  double _rightMarginCm = 1.0;
  double _topMarginCm = 0.0;
  double _bottomMarginCm = 0.0;

  String _pageSize = "A4";

  bool _printLetterHead = true;
  bool _printSignature = true;
  bool _showPrescriptionQRCode = true;
  bool _showWatermark = false;
  bool _showPageNumber = false;


  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  

//===========================================================================
// DIMENSION FIELD FOCUS AND VALIDATION KEYS
//===========================================================================

final FocusNode _headerHeightFocusNode = FocusNode();
final FocusNode _footerHeightFocusNode = FocusNode();

final FocusNode _leftMarginFocusNode = FocusNode();
final FocusNode _rightMarginFocusNode = FocusNode();
final FocusNode _topMarginFocusNode = FocusNode();
final FocusNode _bottomMarginFocusNode = FocusNode();

final GlobalKey<FormFieldState<String>> _headerHeightFieldKey =
    GlobalKey<FormFieldState<String>>();

final GlobalKey<FormFieldState<String>> _footerHeightFieldKey =
    GlobalKey<FormFieldState<String>>();

final GlobalKey<FormFieldState<String>> _leftMarginFieldKey =
    GlobalKey<FormFieldState<String>>();

final GlobalKey<FormFieldState<String>> _rightMarginFieldKey =
    GlobalKey<FormFieldState<String>>();

final GlobalKey<FormFieldState<String>> _topMarginFieldKey =
    GlobalKey<FormFieldState<String>>();

final GlobalKey<FormFieldState<String>> _bottomMarginFieldKey =
    GlobalKey<FormFieldState<String>>();

  //===========================================================================
  // Initialization
  //===========================================================================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initialize();
    });
  }

  Future<void> _initialize() async {
    _layoutRepository = context.read<LayoutRepository>();
    _themeRepository = context.read<ThemeRepository>();
    _themeCacheManager = context.read<ThemeCacheManager>();

    await _loadSettings();
  }

  bool get _selectedThemeIsAvailable {
    if (_selectedThemeId == null) return true;

    return _themes.any(
      (theme) => theme.id == _selectedThemeId,
    );
  }
  //===========================================================================
  // Load Settings
  //===========================================================================

  Future<void> _loadSettings() async {
    try {
      //-------------------------------------------------------------------------
// TEMPORARY: Clear old theme cache
//-------------------------------------------------------------------------
// await LoggerService.debug(
//   "Temporary clearing theme cache...",
// );
// await _themeCacheManager.clearCache();

// await LoggerService.debug(
//   "Temporary clearing after theme cache...",
// );

      //-------------------------------------------------------------------------
      // Load cached themes first
      //-------------------------------------------------------------------------

      final cachedThemes = await _themeCacheManager.loadCachedThemes();

      await LoggerService.debug(
        "Refreshing themes from backend...",
      );

      if (!mounted) return;

      setState(() {
        _themes = cachedThemes;
      });

      //-------------------------------------------------------------------------
      // Load Doctor Layout
      //-------------------------------------------------------------------------

      final layoutResult = await _layoutRepository.getDoctorLayout();

      if (!layoutResult.success) {
        throw Exception(layoutResult.message);
      }

      final layout = layoutResult.data as PrescriptionLayout;

      if (!mounted) return;

      setState(() {
        _layout = layout;
        _applyLayout(layout);
      });

      //-------------------------------------------------------------------------
      // Refresh Themes from Backend
      //-------------------------------------------------------------------------
      
      await _refreshThemes();
      
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }


  @override
void didUpdateWidget(
  covariant PrescLayoutSettingsScreen oldWidget,
) {
  super.didUpdateWidget(oldWidget);

  if (widget.resetVersion != oldWidget.resetVersion &&
      _layout != null) {
    setState(() {
      _applyLayout(_layout!);
      _errorMessage = null;
      _formKey.currentState?.reset();
    });
  }
}

  //===========================================================================
  // Apply Layout
  //===========================================================================

  void _applyLayout(PrescriptionLayout layout) {
    _headerHeightCm = layout.headerHeightCm;
    _footerHeightCm = layout.footerHeightCm;

    _leftMarginCm = layout.leftMarginCm;
    _rightMarginCm = layout.rightMarginCm;
    _topMarginCm = layout.topMarginCm;
    _bottomMarginCm = layout.bottomMarginCm;

    _pageSize = layout.pageSize;

    _printLetterHead = layout.printLetterHead;
    _printSignature = layout.printSignature;
    _showPrescriptionQRCode = layout.showPrescriptionQRCode;
    _showWatermark = layout.showWatermark;
    _showPageNumber = layout.showPageNumber;

    _selectedThemeId = layout.selectedTheme?.id;
  }

  //===========================================================================
  // Refresh Themes
  //===========================================================================

  Future<void> _refreshThemes() async {
    if (_refreshingThemes) return;

    setState(() {
      _refreshingThemes = true;
    });

    try {
      final themes = await _themeCacheManager.synchronize(
        fetchThemes: () async {
          final result = await _themeRepository.getAllThemes();

          if (!result.success) {
            throw Exception(result.message);
          }

          return List<PrescriptionTheme>.from(
            result.data as List,
          );
        },
      );

      // unawaited(
      //   LoggerService.debug(
      //     "THEMES LOADED: ${themes.length}",
      //   ),
      // );

      // for (final theme in themes) {
      //   unawaited(
      //     LoggerService.debug(
      //       "THEME: ${theme.name}",
      //     ),
      //   );

      //   unawaited(
      //     LoggerService.debug(
      //       "HEADER LENGTH: ${theme.headerBackgroundImage?.imageData.length}",
      //     ),
      //   );

      //   unawaited(
      //     LoggerService.debug(
      //       "FOOTER LENGTH: ${theme.footerBackgroundImage?.imageData.length}",
      //     ),
      //   );
      // }

      if (!mounted) return;

      setState(() {
        // Update the catalogue only.
        // Do not change _selectedThemeId here.
        _themes = themes;
      });
    } catch (error) {
      // Keep cached themes when the network is unavailable.
      if (_themes.isEmpty && mounted) {
        setState(() {
          _errorMessage = "Unable to load prescription themes: $error";
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _refreshingThemes = false;
        });
      }
    }
  }

  //===========================================================================
  // Save Layout
  //===========================================================================

Future<void> _saveLayout() async {

  //===============================================================
  // PREVENT DUPLICATE SAVE
  //===============================================================

  if (_layout == null || _saving) return;



 //===============================================================
// FORM VALIDATION AND FIRST INVALID FIELD FOCUS
//===============================================================

if (!_formKey.currentState!.validate()) {

  if (_headerHeightFieldKey.currentState?.hasError ?? false) {
    _headerHeightFocusNode.requestFocus();
  }

  else if (_footerHeightFieldKey.currentState?.hasError ?? false) {
    _footerHeightFocusNode.requestFocus();
  }

  else if (_leftMarginFieldKey.currentState?.hasError ?? false) {
    _leftMarginFocusNode.requestFocus();
  }

  else if (_rightMarginFieldKey.currentState?.hasError ?? false) {
    _rightMarginFocusNode.requestFocus();
  }

  else if (_topMarginFieldKey.currentState?.hasError ?? false) {
    _topMarginFocusNode.requestFocus();
  }

  else if (_bottomMarginFieldKey.currentState?.hasError ?? false) {
    _bottomMarginFocusNode.requestFocus();
  }

  return;
}

  //===============================================================
  // THEME VALIDATION
  //===============================================================

  if (_selectedThemeId != null &&
      !_themes.any(
        (theme) => theme.id == _selectedThemeId,
      )) {

    _showMessage("Please select an available theme.");

    return;
  }

  FocusScope.of(context).unfocus();

  //===============================================================
  // GLOBAL LOADER
  //===============================================================

  final loader = context.read<GlobalLoader>();

  setState(() {
    _saving = true;
  });

  await loader.run(
    () async {

      try {

        //=========================================================
        // BUILD LAYOUT REQUEST
        //=========================================================

        final request = <String, dynamic>{
          "_id": _layout!.id,
          "doctorId": _layout!.doctorId,
          "headerHeightCm": _headerHeightCm,
          "footerHeightCm": _footerHeightCm,
          "leftMarginCm": _leftMarginCm,
          "rightMarginCm": _rightMarginCm,
          "topMarginCm": _topMarginCm,
          "bottomMarginCm": _bottomMarginCm,
          "pageSize": _pageSize,
          "printLetterHead": _printLetterHead,
          "printSignature": _printSignature,
          "showPrescriptionQRCode": _showPrescriptionQRCode,
          "showWatermark": _showWatermark,
          "showPageNumber": _showPageNumber,
          "selectedThemeId": _selectedThemeId,
        };

        //=========================================================
        // UPDATE DOCTOR LAYOUT
        //=========================================================

        final result =
            await _layoutRepository.updateDoctorLayout(request);

        if (!result.success) {
          throw Exception(result.message);
        }

        //=========================================================
        // EXTRACT UPDATED LAYOUT
        //=========================================================

        final updatedLayout =
            result.data as PrescriptionLayout;

        if (!mounted) return;

        //=========================================================
        // UPDATE APPLICATION CONTROLLER
        //=========================================================

        context
            .read<ApplicationController>()
            .updatePrescriptionLayout(updatedLayout);

        //=========================================================
        // UPDATE LOCAL LAYOUT
        //=========================================================

        setState(() {
          _layout = updatedLayout;
          _applyLayout(updatedLayout);
        });

        //=========================================================
        // SUCCESS MESSAGE
        //=========================================================

        _showMessage(result.message);

      } catch (error, stackTrace) {

        debugPrint(
          'Prescription layout save failed: $error',
        );

        debugPrintStack(stackTrace: stackTrace);

        if (mounted) {
          _showMessage(
            "Unable to save layout: $error",
          );
        }
      }
    },
    message: 'Saving prescription layout...',
  );

  //===============================================================
  // RESET SAVE STATE
  //===============================================================

  if (mounted) {
    setState(() {
      _saving = false;
    });
  }
}

  

  //===========================================================================
  // Reset Layout
  //===========================================================================

  Future<void> _resetLayout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Reset Prescription Layout"),
        content: const Text(
          "This will restore your default prescription layout settings. "
          "Do you want to continue?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Reset"),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _saving = true;
    });

    try {
      final result = await _layoutRepository.resetDoctorLayout();

      if (!result.success) {
        throw Exception(result.message);
      }

      final layout = result.data as PrescriptionLayout;

      

      if (!mounted) return;
      context.read<ApplicationController>().updatePrescriptionLayout(layout);

      setState(() {
        _layout = layout;
        _applyLayout(layout);
      });

      _showMessage(result.message);
    } catch (error) {
      _showMessage("Unable to reset layout: $error");
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }


  @override
void dispose() {
  _headerHeightFocusNode.dispose();
  _footerHeightFocusNode.dispose();

  _leftMarginFocusNode.dispose();
  _rightMarginFocusNode.dispose();
  _topMarginFocusNode.dispose();
  _bottomMarginFocusNode.dispose();

  super.dispose();
}

  //===========================================================================
  // Message
  //===========================================================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  //===========================================================================
  // Build
  //===========================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Prescription Layout Settings"),
        actions: [
          IconButton(
            tooltip: "Refresh themes",
            onPressed: _refreshingThemes ? null : _refreshThemes,
            icon: _refreshingThemes
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: _loading
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _saving ? null : _resetLayout,
                        child: const Text("Reset"),
                      ),
                    ),
                    const SizedBox(width: 12),

                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _saving ? null : _saveLayout,

                          icon: const Icon(
                            Icons.save,
                          ),

                          label: const Text("Save"),
                        ),
                      ),

                    
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_layout == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 40),
              const SizedBox(height: 12),
              Text(
                _errorMessage ?? "Unable to load prescription layout.",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  setState(() {
                    _loading = true;
                    _errorMessage = null;
                  });
                  _loadSettings();
                },
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

    return  Form(
  key: _formKey,
  child: ListView(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
    children: [
      if (_errorMessage != null) ...[
        _buildWarning(_errorMessage!),
        const SizedBox(height: 16),
      ],
      if (!_selectedThemeIsAvailable) ...[
        _buildWarning(
          "Your previously selected theme is no longer available. "
          "Please select another active theme before saving.",
        ),
        const SizedBox(height: 16),
      ],
      _buildThemeSection(),
      const SizedBox(height: 24),
      _buildPageSection(),
      const SizedBox(height: 24),
      _buildDimensionsSection(),
      const SizedBox(height: 24),
      _buildPrintOptionsSection(),
    ],
  ),
    );
  }

  //===========================================================================
  // Theme Selection
  //===========================================================================

  Widget _buildThemeSection() {
    return _section(
      title: "Prescription Theme",
      subtitle: "Select a theme with its matching header and footer.",
      child: _themes.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: Text("No active themes are available."),
            )
          : Column(
              children: _themes.map(_buildThemeCard).toList(),
            ),
    );
  }

  Widget _buildThemeCard(PrescriptionTheme theme) {
    final selected = theme.id == _selectedThemeId;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).dividerColor,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          // setState(() {
          //   _selectedThemeId = theme.id;
          // });
          if (_selectedThemeId != theme.id) {
            setState(() {
              _selectedThemeId = theme.id;
            });
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Radio<String>(
                    value: theme.id,
                    groupValue: _selectedThemeId,
                    onChanged: (value) {
                      setState(() {
                        _selectedThemeId = value;
                      });
                    },
                  ),
                  Expanded(
                    child: Text(
                      theme.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  _buildPremiumBadge(theme.isPremium),
                  if (selected) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.check_circle,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildThemeImage(
                      label: "Header",
                      asset: theme.headerBackgroundImage,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildThemeImage(
                      label: "Footer",
                      asset: theme.footerBackgroundImage,
                    ),
                  ),
                ],
              ),
              if (theme.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  theme.description,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  
  Widget _buildThemeImage({
    required String label,
    required ImageAsset? asset,
  }) {
    final bytes = asset?.bytes;

    

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: 6),
        Container(
          height: 95,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Theme.of(context).dividerColor,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: bytes == null || bytes.isEmpty
              ? const Center(
                  child: Text("No image"),
                )
              : Image.memory(
                  bytes,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    unawaited(
                      LoggerService.error(
                        "Failed to render $label image",
                        error: error,
                        stack: stackTrace,
                      ),
                    );

                    return const Center(
                      child: Icon(Icons.broken_image_outlined),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPremiumBadge(bool isPremium) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: isPremium
            ? Colors.amber.withValues(alpha: 0.15)
            : Colors.green.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isPremium ? "PREMIUM" : "FREE",
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isPremium ? Colors.orange.shade800 : Colors.green.shade800,
        ),
      ),
    );
  }

  //===========================================================================
  // Page Settings
  //===========================================================================

  Widget _buildPageSection() {
    return _section(
      title: "Page Settings",
      child: DropdownButtonFormField<String>(
        initialValue: _pageSize,
        decoration: const InputDecoration(
          labelText: "Page Size",
          border: OutlineInputBorder(),
        ),
        items: const [
          DropdownMenuItem(value: "A4", child: Text("A4")),
          DropdownMenuItem(value: "LETTER", child: Text("Letter")),
          DropdownMenuItem(value: "LEGAL", child: Text("Legal")),
        ],
        onChanged: (value) {
          if (value != null) {
            setState(() {
              _pageSize = value;
            });
          }
        },
      ),
    );
  }

  //===========================================================================
  // Dimensions
  //===========================================================================

  Widget _buildDimensionsSection() {
    return _section(
      title: "Layout Dimensions",
      subtitle: "All measurements are in centimetres (cm).",
      child: Column(
        children: [
                    _buildNumberField(
            label: "Header Height",
            value: _headerHeightCm,
            maxValue: 8,
            focusNode: _headerHeightFocusNode,
            fieldKey: _headerHeightFieldKey,
            onChanged: (value) => _headerHeightCm = value,
          ),

          _buildNumberField(
            label: "Footer Height",
            value: _footerHeightCm,
            maxValue: 5,
            focusNode: _footerHeightFocusNode,
            fieldKey: _footerHeightFieldKey,
            onChanged: (value) => _footerHeightCm = value,
          ),

          const Divider(),

          _buildNumberField(
            label: "Left Margin",
            value: _leftMarginCm,
            maxValue: 5,
            focusNode: _leftMarginFocusNode,
            fieldKey: _leftMarginFieldKey,
            onChanged: (value) => _leftMarginCm = value,
          ),

          _buildNumberField(
            label: "Right Margin",
            value: _rightMarginCm,
            maxValue: 5,
            focusNode: _rightMarginFocusNode,
            fieldKey: _rightMarginFieldKey,
            onChanged: (value) => _rightMarginCm = value,
          ),

          _buildNumberField(
            label: "Top Margin",
            value: _topMarginCm,
            maxValue: 5,
            focusNode: _topMarginFocusNode,
            fieldKey: _topMarginFieldKey,
            onChanged: (value) => _topMarginCm = value,
          ),

          _buildNumberField(
            label: "Bottom Margin",
            value: _bottomMarginCm,
            maxValue: 5,
            focusNode: _bottomMarginFocusNode,
            fieldKey: _bottomMarginFieldKey,
            onChanged: (value) => _bottomMarginCm = value,
          ),
        ],
      ),
    );
  }

  Widget _buildNumberField({
  required String label,
  required double value,
  required double maxValue,
  required ValueChanged<double> onChanged,
  required FocusNode focusNode,
  required GlobalKey<FormFieldState<String>> fieldKey,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: TextFormField(
      key: fieldKey,
      focusNode: focusNode,
      initialValue: value.toString(),

      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
      ),

      decoration: InputDecoration(
        labelText: label,
        suffixText: "cm",
        border: const OutlineInputBorder(),
      ),

      validator: Validator.apply<String>(
        context,
        [
          RequiredValidation<String>(),
          DoubleValidation(),
          NumericRangeValidation(
            min: 0,
            max: maxValue,
            fieldName: label,
          ),
        ],
      ),

      onChanged: (text) {
        final parsed = double.tryParse(text);

        if (parsed != null && parsed.isFinite && parsed >= 0) {
          onChanged(parsed);
        }
      },
    ),
  );
}

  //===========================================================================
  // Print Options
  //===========================================================================

  Widget _buildPrintOptionsSection() {
    return _section(
      title: "Print Options",
      child: Column(
        children: [
          _buildSwitch(
            title: "Print Custome Letterhead",
            value: _printLetterHead,
            onChanged: (value) => _printLetterHead = value,
          ),
          _buildSwitch(
            title: "Print Signature",
            value: _printSignature,
            onChanged: (value) => _printSignature = value,
          ),
          _buildSwitch(
            title: "Show Prescription QR Code",
            value: _showPrescriptionQRCode,
            onChanged: (value) => _showPrescriptionQRCode = value,
          ),
          // _buildSwitch(
          //   title: "Show Watermark",
          //   value: _showWatermark,
          //   onChanged: (value) => _showWatermark = value,
          // ),
          _buildSwitch(
            title: "Show Page Number",
            value: _showPageNumber,
            onChanged: (value) => _showPageNumber = value,
          ),
        ],
      ),
    );
  }

  Widget _buildSwitch({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      value: value,
      onChanged: (newValue) {
        setState(() {
          onChanged(newValue);
        });
      },
    );
  }

  //===========================================================================
  // Shared Widgets
  //===========================================================================

  Widget _section({
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildWarning(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded),
          const SizedBox(width: 8),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}
