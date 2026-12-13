import 'dart:io';
import 'dart:typed_data';
import 'package:docautomations/common/appcolors.dart';
import 'package:docautomations/services/error_handler.dart';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:docautomations/services/global_loader.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PrintPreviewScreen extends StatefulWidget {
  final Uint8List pdfBytes; // The generated PDF bytes
  const PrintPreviewScreen({super.key, required this.pdfBytes});

  @override
  State<PrintPreviewScreen> createState() => _PrintPreviewScreenState();
}

class _PrintPreviewScreenState extends State<PrintPreviewScreen> {
  final bool _isSharing = false;

Future<Uint8List> _buildPdf(format) async {
  try {
    final bytes = widget.pdfBytes;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<GlobalLoader>().hide();
    });

    return bytes;

  } catch (e, s) {

    if (mounted) {
      context.read<GlobalLoader>().hide();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to load PDF: $e'),
        ),
      );
    }

    ErrorHandler.handle(e, stack: s);

    rethrow;
  }
}
  

  Future<void> _sharePdf() async {
  final loader = context.read<GlobalLoader>();

  try {
    await loader.run(() async {
      final dir = await getTemporaryDirectory();

      final file = File(
        '${dir.path}/prescription_preview.pdf',
      );

      await file.writeAsBytes(widget.pdfBytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Prescription from Prescriptor',
      );
    }, message: 'Sharing prescription...');

  } catch (e, s) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error sharing PDF: $e')),
    );

    ErrorHandler.handle(e, stack: s);
  }
}

  // 🔹 Helper Widget for PDF Preview Area


Widget buildPreviewContent() {
  return Container(
    margin: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.25),
          blurRadius: 15,
          offset: Offset.zero,
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: SfPdfViewer.memory(
        widget.pdfBytes,
        canShowScrollHead: true,
        canShowScrollStatus: true,
        enableDoubleTapZooming: true,
        initialZoomLevel: 1.0,
        maxZoomLevel: 4.0,
        pageLayoutMode: PdfPageLayoutMode.continuous,
      ),
    ),
  );
}


  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.secondary,
        title: Text(
          "Prescriptor",
          style: Theme.of(context).textTheme.titleLarge!.copyWith(
                color: Theme.of(context).colorScheme.onSecondary,
              ),
        ),
        centerTitle: true,
        elevation: 5,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // 🔹 Subtitle Bar
              Container(
                color: AppColors.colorDarkPrimary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Print Preview",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    IconButton(
                      icon: _isSharing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.share, color: Colors.blueAccent),
                      onPressed: _isSharing ? null : _sharePdf,
                      tooltip: "Share PDF",
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // 🔹 PDF Preview
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.7,
                child: buildPreviewContent(),
              ),

              // Buttons (Back / Next Patient / Print)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    // BACK BUTTON
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade400,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                        label: const Text(
                          "Back",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    // NEXT PATIENT BUTTON
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).popUntil(
                            (route) => route.isFirst,
                          );
                        },
                        icon: const Icon(Icons.person_search, size: 18),
                        label: const Text(
                          "Next Patient",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    // PRINT BUTTON
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          final loader = context.read<GlobalLoader>();

                          try {
                            await loader.run(
                              () async {
                                await Printing.layoutPdf(
                                  onLayout: (format) async => widget.pdfBytes,
                                );
                              },
                              message: 'Preparing prescription for printing...',
                            );
                          } catch (e, s) {
                            if (!context.mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Printing failed: $e'),
                              ),
                            );

                            ErrorHandler.handle(e, stack: s);
                          }
                        },
                        icon: const Icon(Icons.print, size: 18),
                        label: const Text(
                          "Print",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              
            ],
          ),
        ),
      ),
    );
  }
}

  
