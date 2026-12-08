import 'package:docautomations/screens/settings/manage_profile_screen.dart';
import 'package:flutter/material.dart';

import 'package:docautomations/screens/home/doctorwelcomescreen.dart';
import 'package:docautomations/screens/assetmanagement/doctor_asset_management_screen.dart';
import 'package:docautomations/screens/auth/sharelogsscreen.dart';
import 'package:provider/provider.dart';
import 'package:docautomations/repositories/doctor_repository.dart';
import 'package:docautomations/controllers/application_controller.dart';
import 'package:docautomations/screens/settings/presclayoutsettingsscreen.dart';
import 'package:docautomations/screens/patient/update_patient_abha_screen.dart';



class Menubar extends StatefulWidget {
  final Widget body;
  final VoidCallback onLogout;

  const Menubar({
    super.key,
    required this.body,
    required this.onLogout,
  });

  static _MenubarState? of(BuildContext context) {
    return context.findAncestorStateOfType<_MenubarState>();
  }

  @override
  State<Menubar> createState() => _MenubarState();
}

class _MenubarState extends State<Menubar> {
  //===========================================================================
  // STATE
  //===========================================================================

  int _selectedIndex = 0;

  int _layoutResetVersion = 0;

  // String _doctorName = 'Dr. Prescriptor';
  // String _doctorInitials = 'DP';

  late final List<Widget> _screens;

  //===========================================================================
  // LIFECYCLE
  //===========================================================================

  @override
  void initState() {
    super.initState();

    _screens = [
      // Index 0: Home
      const DoctorWelcomeScreen(),
       // Index 1: Find Patient
      // Initial screen supplied by AppEntryPoint.
      widget.body,
     
//Index 2: Update ABHA ID
UpdatePatientAbhaScreen(),
      // Index 3: Manage Profile Settings
  ManageProfileScreen(
    doctorRepository: context.read<DoctorRepository>(),
  ),

 // Index 4: Clinic Logo & Signature
  const DoctorAssetManagementScreen(),
    
      // const DoctorMaster(
      //   title: 'Profile Settings',
      // ),

      //Ondex 5: Layout Settings
      // const PrescLayoutSettingsScreen(
      //   title: 'Layout Settings',    
    const PrescLayoutSettingsScreen(),
// Index 6: Share Logs
      ShareLogsScreen(),
    ];

    ///_loadDoctorInfo();
  }

  //===========================================================================
  // DOCTOR INFORMATION
  //===========================================================================

  
 
// void _loadDoctorInfo()  {
  

//   final masterData = context.read<MasterData>();

//   final name =
//       masterData.doctorProfile.doctor.doctorName.trim();

//   final doctorName =
//       name.isNotEmpty ? name : 'Prescriptor';

//   setState(() {
//     _doctorName = 'Dr. $doctorName';
//     _doctorInitials = _getInitials(doctorName);
//   });
// }


  String _getInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'DP';

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return (
      parts.first[0] + parts.last[0]
    ).toUpperCase();
  }

  //===========================================================================
  // SCREEN NAVIGATION
  //===========================================================================

  
void changeScreen(int index) {

  if (index < 0 || index >= _screens.length) return;

  setState(() {

    //=============================================================
    // Recreate Find Patient screen whenever it is opened.
    //=============================================================

    if (index == 1) {
      _screens[1] = KeyedSubtree(
        key: UniqueKey(),
        child: widget.body,
      );
    }

    //=============================================================
    // Recreate Update ABHA ID screen whenever it is opened.
    //=============================================================

    if (index == 2) {
      _screens[2] = UpdatePatientAbhaScreen(
        key: UniqueKey(),
      );
    }
    if (index == 3 && _selectedIndex != 3) {
      _screens[3] = ManageProfileScreen(
        key: UniqueKey(),
        doctorRepository: context.read<DoctorRepository>(),
      );
    }
    //=============================================================
    // Recreate Prescription Layout screen whenever it is opened.
    //=============================================================

    

    if (index == 5 && _selectedIndex != 5) {
  _screens[5] = PrescLayoutSettingsScreen(
    resetVersion: ++_layoutResetVersion,
  );
}

    //=============================================================
    // UPDATE SELECTED SCREEN
    //=============================================================

    _selectedIndex = index;
  });
}


// void changeScreen(int index) {
//   if (index < 0 || index >= _screens.length) return;

//   setState(() {

//     // Recreate Find Patient screen whenever it is opened.
//     if (index == 1) {
//       _screens[1] = KeyedSubtree(
//         key: UniqueKey(),
//         child: widget.body,
//       );
//     }

//     // Recreate Update ABHA ID screen whenever it is opened.
//     if (index == 2) {
//       _screens[2] = UpdatePatientAbhaScreen(
//         key: UniqueKey(),
//       );
//     }

//     _selectedIndex = index;
//   });
// }



  void _onMenuItemSelected(int index) {
    Navigator.of(context).pop();
    changeScreen(index);
  }

  //===========================================================================
  // BACK BUTTON
  //===========================================================================

  Future<bool> _handleBack() async {
    // If not on Home, return to Home first.
    if (_selectedIndex != 0) {
      changeScreen(0);
      return false;
    }

    // Already on Home: allow normal system back behavior.
    return true;
  }

  //===========================================================================
  // BUILD
  //===========================================================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _selectedIndex != 0) {
          changeScreen(0);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Prescriptor'),
          centerTitle: false,
        ),

        drawer: _buildDrawer(),

        body: SafeArea(
          child: IndexedStack(
            index: _selectedIndex,
            children: _screens,
          ),
        ),
      ),
    );
  }

  //===========================================================================
  // DRAWER
  //===========================================================================

  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          _buildDrawerHeader(),

          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildMenuItem(
                  index: 0,
                  title: 'Home',
                  icon: Icons.home,
                ),

                _buildMenuItem(
                  index: 1,
                  title: 'Find Patient',
                  icon: Icons.search,
                ),

                 _buildMenuItem(
                  index: 2,
                  title: 'Update ABHA ID',
                  icon: Icons.badge_outlined,
                  
                ),

                _buildMenuItem(
                  index: 3,
                  title: 'Manage Profile',
                  icon: Icons.medical_services,
                ),

                _buildMenuItem(
                  index: 4,
                  title: 'Clinic Logo & Signature',
                  icon: Icons.draw,
                ),
                _buildMenuItem(
                  index: 5,
                  title: 'Layout Settings',
                  icon: Icons.settings,
                ),

                _buildMenuItem(
                  index: 6,
                  title: 'Share Logs',
                  icon: Icons.bug_report,
                ),

                const Divider(),

                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Logout'),
                  onTap: () {
                    Navigator.of(context).pop();
                    widget.onLogout();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  //===========================================================================
  // DRAWER HEADER
  //===========================================================================

  
Widget _buildDrawerHeader() {
  // final masterData =
  //     context.watch<ApplicationController>().masterData;



       final applicationController =
      context.watch<ApplicationController>();

  if (!applicationController.initialized) {
    return const SizedBox(
      height: 220,
      child: DrawerHeader(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }

  final masterData = applicationController.masterData;

  final name =
      masterData.doctorProfile.doctor.doctorName.trim();

  final doctorName =
      name.isNotEmpty ? 'Dr. $name' : 'Dr. Prescriptor';

  final doctorInitials =
      _getInitials(name.isNotEmpty ? name : 'Prescriptor');

  return SizedBox(
    height: 220,
    child: DrawerHeader(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('images/healthcare_2.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.lightBlue,
              child: ClipOval(
                child: Image.asset(
                  'assets/icon/app_logo.png',
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Text(
                        doctorInitials,
                        style: const TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                doctorName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}


  //===========================================================================
  // MENU ITEM
  //===========================================================================

  Widget _buildMenuItem({
    required int index,
    required String title,
    required IconData icon,
  }) {
    final selected = _selectedIndex == index;

    return ListTile(
      leading: Icon(
        icon,
        size: 26,
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 18),
      ),
      selected: selected,
      selectedTileColor:
          Theme.of(context).colorScheme.primaryContainer,
      selectedColor:
          Theme.of(context).colorScheme.onPrimaryContainer,
      onTap: () => _onMenuItemSelected(index),
    );
  }
}