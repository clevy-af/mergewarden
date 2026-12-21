import 'package:flutter/material.dart';
import 'package:mergewarden/utils/colors.dart';

class ChangelogPage extends StatelessWidget {
  const ChangelogPage({super.key});
/*
Coming soon

calculate storage of items, capacities etc.




 */
  // Widget _buildComingSoon({
  //   required String title,
  //   required String brief,
  //   required IconData icon,
  // }) {
  //   return Container(
  //     margin: const EdgeInsets.symmetric(vertical: 12),
  //     padding: const EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       color: cLightBackground,
  //       borderRadius: BorderRadius.circular(20),
  //       // Dashed border look
  //       border: Border.all(
  //         color: Colors.grey[300]!,
  //         width: 0.5,
  //         style: BorderStyle.solid,
  //       ),
  //     ),
  //     child: Row(
  //       children: [
  //         Container(
  //           padding: const EdgeInsets.all(10),
  //           decoration: BoxDecoration(
  //             color:  Colors.lightGreen[100],
  //             borderRadius: BorderRadius.circular(12),
  //           ),
  //           child: Icon(icon, color: Colors.lightGreen[400]),
  //         ),
  //         const SizedBox(width: 16),
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(title,
  //                   style: const TextStyle(
  //                       fontWeight: FontWeight.bold,
  //                       color: Colors.black,
  //                       letterSpacing: 0.5
  //                   )
  //               ),
  //               const SizedBox(height: 4),
  //               Text(brief,
  //                   style: TextStyle(fontSize: 13, color: Colors.black, fontStyle: FontStyle.italic)
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }


  @override
  Widget build(BuildContext context) {
    return Card(
      color: cBackground,
      child: Container(
        constraints:  BoxConstraints(maxWidth: 600), // Perfect for Web
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            Row(mainAxisAlignment:MainAxisAlignment.end,children: [CloseButton()],),

            Expanded(
              child: ListView(
                shrinkWrap: true,
                children: [
                  //
                  // _buildComingSoon(brief: 'Interactive Quest list!',icon: Icons.timer, title: 'What\'s Brewing?'),
                  // const SizedBox(height: 20),
                  const Text("Ledger of the Keeper", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4A5D4A))),
                  const SizedBox(height: 20),
                  _buildLogEntry(
                    date: "Dec 2026",
                    version: "v1.9.0",
                    title: "Capacity & Hotfix",
                    description: "Added capacity option in calculator, select all stages(with count) and see what your limit is without filling it up! Also applies to items with resource value like nectar, gems etc. Facebook gardeners ran into url issue which has now been fixed.",
                    icon: Icons.bug_report,
                    color: Colors.red,
                  ),const SizedBox(height: 20),_buildLogEntry(
                    date: "Dec 2026",
                    version: "v1.8.7",
                    title: "Contributions & Error Reporting",
                    description: "Added dual catalog contribution options and flexible bug reporting, among other bug fixes and UI tweaks.",
                    icon: Icons.data_array_outlined,
                    color: Colors.yellow,
                  ),const SizedBox(height: 20),
                  _buildLogEntry(
                    date: "Nov 2026",
                    version: "v1.8.3",
                    title: "New Chains & More!",
                    description: "Say hello to Japanese Maples and Kokeshi Dolls.👋 Info added to ledger. Stepper in goals has got an upgrade! Long press to increase/decrease count faster. mobile UI issues fixed.",
                    icon: Icons.forest,
                    color: Colors.deepOrange,
                  ),
                  const SizedBox(height: 20),
                  _buildLogEntry(
                    date: "Aug 2026",
                    version: "v1.8.0",
                    title: "Warden Chronicles",
                    description: "You can view all masterpieces and track your progress. Added garden vibes for aesthetics. Also fixed caching banner not clearing.",
                    icon: Icons.yard_outlined,
                    color: Colors.lightGreen,
                  ),
                  _buildLogEntry(
                    date: "Jul 2026",
                    version: "v1.7.0",
                    title: "The OG Ledger, Outpost Server, & Active Issue tracker",
                    description: "You can view all chain info and stages in one place! Similar in format to the purple book."
                        "Also, this has extensive data regarding costs and usages, so this info will be crowdsourced from players in Discord: Outpost Server(Link in Sidebar/ Drawer bottom). "
                        "This release also has an option to pre-cache images for offline use. Do it once; use always or until an update is made to them(very rare). Active issue tracks breaking changes/ bugs in the live version of Merge Gardens.",
                    icon: Icons.book_outlined,
                    color: Colors.pink,
                  ),
                   _buildLogEntry(
                    date: "May 2026",
                    version: "v1.6.5",
                    title: "The Photogenic Wildlife",
                    description: "Added images for wildlife, the ones wiki had at least, so that you can appreciate their LOOKS!",
                    icon: Icons.phone_android_outlined,
                    color: Colors.lightBlueAccent,
                  ),
                  _buildLogEntry(
                    date: "May 2026",
                    version: "v1.6.1",
                    title: "Goals Remastered",
                    description: "Listened to feedback and made the goal updating experience better.",
                    icon: Icons.update,
                    color: Colors.cyan,
                  ),
                  _buildLogEntry(
                    date: "Apr 2026",
                    version: "v1.6.0",
                    title: "The Workbench Journal",
                    description: "Say hello to \n1.Goals: you can adjust your calculations with items you have in game or made later."
                        "\n2.Bug Reports: If you see any issues, report it back to me."
                        "\n3.Choice Memory: The website opens to where you last left from and remembers your merge5 preference too."
                        "\nAlso, the calculator engine got corroded, needed some greasing!",
                    icon: Icons.bookmark,
                    color: Colors.deepPurple,
                  ),
                  _buildLogEntry(
                    date: "Apr 2026",
                    version: "v1.5.2",
                    title: "Pest Control",
                    description: "Tongue-eating Louse caused Stage number to be replaced by stage name; found it, squished it. ",
                    icon: Icons.bug_report_outlined,
                    color: Colors.redAccent,
                  ),
                  _buildLogEntry(
                    date: "March 2026",
                    version: "v1.2.0",
                    title: "Potions & Whimsy",
                    description: "All chain items aesthetics captured. Potion addition to calculations, along with option to decide whether to include merge3 or not.",
                    icon: Icons.phone_iphone,
                    color: Colors.lightBlueAccent,
                  ),
                  _buildLogEntry(
                    date: "Feb 2026",
                    version: "v1.0.0",
                    title: "Let's Calculate",
                    description: "Initial launch of assitant platform for MG. Merge calculator tailored for MG rocked the show. Happy merging!",
                    icon: Icons.local_florist,
                    color: Colors.greenAccent,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogEntry({
    required String date,
    required String version,
    required String title,
    required String description,
    required IconData icon,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The Timeline indicator
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.7),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              Container(
                width: 2,
                height: 100, // Fixed height or use IntrinsicHeight
                color: Colors.grey[200],
              ),
            ],
          ),
          const SizedBox(width: 16),
          // The Content Card
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(version, style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.bold, fontSize: 12)),
                      Text(date, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3E2D))),
                  const SizedBox(height: 8),
                  Text(description, style: TextStyle(color: Colors.grey[600], height: 1.4)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}