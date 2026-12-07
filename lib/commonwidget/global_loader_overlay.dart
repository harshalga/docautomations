
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// import '../services/global_loader.dart';

// class GlobalLoaderOverlay extends StatelessWidget {
//   final Widget child;

//   const GlobalLoaderOverlay({
//     super.key,
//     required this.child,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<GlobalLoader>(
//       builder: (context, loader, _) {
//         return Stack(
//           children: [

//             // ---------------------------------------------------------
//             // APPLICATION CONTENT
//             // ---------------------------------------------------------

//             Positioned.fill(
//               child: AbsorbPointer(
//                 absorbing: loader.isLoading,
//                 child: child,
//               ),
//             ),

//             // ---------------------------------------------------------
//             // GLOBAL LOADING MASK
//             // ---------------------------------------------------------

//             if (loader.isLoading)
//               Positioned.fill(
//                 child: ModalBarrier(
//                   dismissible: false,
//                   color: Colors.black.withValues(alpha: 0.40),
//                 ),
//               ),

//             // ---------------------------------------------------------
//             // PROGRESS INDICATOR
//             // ---------------------------------------------------------

//             if (loader.isLoading)
//               Positioned.fill(
//                 child: Center(
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 32,
//                       vertical: 28,
//                     ),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(16),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withValues(alpha: 0.15),
//                           blurRadius: 20,
//                           offset: const Offset(0, 5),
//                         ),
//                       ],
//                     ),
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [

//                         const SizedBox(
//                           height: 42,
//                           width: 42,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 4,
//                           ),
//                         ),

//                         const SizedBox(height: 20),

//                         Text(
//                           loader.message,
//                           textAlign: TextAlign.center,
//                           style: const TextStyle(
//                             fontSize: 15,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),

//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//           ],
//         );
//       },
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/global_loader.dart';

class GlobalLoaderOverlay extends StatelessWidget {
  final Widget child;

  const GlobalLoaderOverlay({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final loader = context.read<GlobalLoader>();

    return AnimatedBuilder(
      animation: loader,

      // Keep the application Navigator outside
      // the loader's rebuild process.
      child: child,

      builder: (context, app) {
        return Stack(
          fit: StackFit.expand,
          children: [

            //=========================================================
            // APPLICATION
            //=========================================================

            app ?? const SizedBox.shrink(),

            //=========================================================
            // GLOBAL LOADING OVERLAY
            //=========================================================

            if (loader.isLoading)
              Positioned.fill(
                child: Stack(
                  children: [

                    // Screen dimming and interaction blocking
                    const ModalBarrier(
                      dismissible: false,
                      color: Color(0x66000000),
                    ),

                    //=================================================
                    // LOADING CARD
                    //=================================================

                    Center(
                      child: Material(
                        color: Colors.white,
                        elevation: 12,
                        borderRadius: BorderRadius.circular(16),

                        child: Container(
                          width: 240,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 28,
                          ),

                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                          ),

                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [

                              SizedBox(
                                width: 44,
                                height: 44,

                                child: CircularProgressIndicator(
                                  strokeWidth: 4,
                                  color: Theme.of(context)
                                      .colorScheme.primary,
                                ),
                              ),

                              const SizedBox(height: 20),

                              Text(
                                loader.message,
                                textAlign: TextAlign.center,

                                style: const TextStyle(
                                  color: Color(0xFF424242),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
