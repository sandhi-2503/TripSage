// ignore_for_file: unused_import, strict_top_level_inference

import 'package:flutter/material.dart';
import 'package:flutter_application_1/pages/guardian_setup_page.dart';

import 'emergency_contact_page.dart';
import 'emergency_sos_page.dart';
import 'live_tracking_page.dart';
import 'geofence_page.dart';
import 'incident_report_page.dart';
import 'emergency_dashboard_page.dart';
import 'guardian_home_page.dart';class SafetyCenterPage extends StatefulWidget {
  const SafetyCenterPage({super.key});

  @override
  State<SafetyCenterPage> createState() => _SafetyCenterPageState();
}

class _SafetyCenterPageState extends State<SafetyCenterPage> {
  final Color primaryColor = const Color(0xFF00C2A8);

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 700;

    return Scaffold(
      backgroundColor: const Color(0xFF08111F),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF08111F),

        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Safety Center",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
            SizedBox(height: 2),
            Text(
              "Your safety, our priority.",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
          const SizedBox(width: 8),
          const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFF00C2A8),
            child: Text(
              "S",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 16 : 24,
          vertical: 20,
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // SOS Banner
           _buildSOSBanner(isMobile),

            const SizedBox(height: 30),

            const Text(
              "Safety Tools",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // Tool Cards
            _buildSafetyTools(isMobile),

            const SizedBox(height: 30),

            const Text(
              "Your Safety Status",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // Status Cards
            _buildSafetyStatus(isMobile),

            const SizedBox(height: 25),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF111C2D),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [

                  const Icon(
                    Icons.lightbulb,
                    color: Colors.amber,
                  ),

                  const SizedBox(width: 12),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      "Always share your live location with your family while travelling.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                      ),
                    ),
                  ),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                    ),
                    onPressed: () {},
                    child: const Text(
                      "Learn More",
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSOSBanner(bool isMobile) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(
        colors: [
          Color(0xFF561628),
          Color(0xFF29131E),
        ],
      ),
      border: Border.all(
        color: Colors.redAccent.withValues(alpha: 0.4),
      ),
    ),
    child: isMobile
        ? Column(
            children: [
              // SOS Circle
              Container(
                width: 95,
                height: 95,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red.shade900,
                ),
                child: Center(
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.redAccent,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.redAccent.withValues(alpha: 0.6),
                          blurRadius: 18,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        "SOS",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 26,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "In Emergency?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                "Get help instantly by calling your emergency contacts and sharing your live location.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                  height: 1.6,
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EmergencySOSPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.call, color: Colors.white),
                  label: const Text(
                    "EMERGENCY SOS",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                "Press and hold for 3 seconds",
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // SOS Circle
              Container(
                width: 95,
                height: 95,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red.shade900,
                ),
                child: Center(
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.redAccent,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.redAccent.withValues(alpha: 0.6),
                          blurRadius: 18,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        "SOS",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 26,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 25),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "In Emergency?",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Get help instantly by calling your emergency contacts and sharing your live location.",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 20),

              Column(
                children: [
                  SizedBox(
                    width: 220,
                    height: 55,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const EmergencySOSPage(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.call, color: Colors.white),
                      label: const Text(
                        "EMERGENCY SOS",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Press and hold for 3 seconds",
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
  );
}

  
Widget _buildSafetyTools(bool mobile) {
  final tools = [
    {
      "title": "Emergency Contacts",
      "subtitle": "Add, manage and call your emergency contacts.",
      "icon": Icons.groups,
      "color": const Color(0xFF10B981),
      "page": const EmergencyContactPage(),
    },
    {
      "title": "Emergency SOS",
      "subtitle": "Send SOS alert with your live location.",
      "icon": Icons.sos,
      "color": const Color(0xFFEF4444),
      "page": const EmergencySOSPage(),
    },
    {
      "title": "Live GPS Tracking",
      "subtitle": "Share your live location securely.",
      "icon": Icons.location_on,
      "color": const Color(0xFF3B82F6),
      "page": const LiveTrackingPage(),
    },
    {
      "title": "Geo-Fencing",
      "subtitle": "Create safe zones and receive alerts.",
      "icon": Icons.shield,
      "color": const Color(0xFFF59E0B),
      "page": const GeofencePage(),
    },
    {
      "title": "Incident Reporting",
      "subtitle": "Report emergencies with photos.",
      "icon": Icons.warning_amber_rounded,
      "color": const Color(0xFFA855F7),
      "page": const IncidentReportPage(),
    },
    {
      "title": "Emergency Dashboard",
      "subtitle": "View safety summary and recent activity.",
      "icon": Icons.dashboard_customize,
      "color": const Color(0xFF06B6D4),
      "page": const EmergencyDashboardPage(),
    },
    {
  "title": "Guardian Mode",
  "subtitle": "Connect a trusted guardian to monitor your trip.",
  "icon": Icons.shield_moon,
  "color": const Color(0xFF14B8A6),
"page": const GuardianHomePage(),},
  ];

  return GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: tools.length,
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: mobile ? 1 : 3,
      crossAxisSpacing: 18,
      mainAxisSpacing: 18,
      childAspectRatio: mobile ? 2.8 : 2.2,
    ),
    itemBuilder: (context, index) {
      final item = tools[index];

      return InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => item["page"] as Widget,
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF111C2D),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white10,
            ),
          ),
          child: Row(
            children: [

              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: item["color"] as Color,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  item["icon"] as IconData,
                  color: Colors.white,
                  size: 30,
                ),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      item["title"] as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      item["subtitle"] as String,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white38,
                size: 18,
              ),
            ],
          ),
        ),
      );
    },
  );
}

  Widget _buildSafetyStatus(bool mobile) {
  return GridView.count(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    crossAxisCount: mobile ? 1 : 2,
    crossAxisSpacing: 18,
    mainAxisSpacing: 18,
    childAspectRatio: mobile ? 3.3 : 2.9,
    children: [

      _statusCard(
        title: "Overall Status",
        value: "Safe",
        icon: Icons.verified_user_rounded,
        color: Colors.green,
      ),

      _statusCard(
        title: "Current Location",
        value: "Location Available",
        icon: Icons.location_on,
        color: Colors.blue,
      ),

      _statusCard(
        title: "Geo Fence",
        value: "Safe Zone Active",
        icon: Icons.shield,
        color: Colors.orange,
      ),

      _statusCard(
        title: "SOS Status",
        value: "No Active Alert",
        icon: Icons.sos,
        color: Colors.redAccent,
      ),

      _statusCard(
        title: "Emergency Contacts",
        value: "3 Contacts Added",
        icon: Icons.people,
        color: Colors.teal,
      ),

      _statusCard(
        title: "Incident Reports",
        value: "No Incidents",
        icon: Icons.report_problem,
        color: Colors.purple,
      ),
    ],
  );
}

Widget _statusCard({
  required String title,
  required String value,
  required IconData icon,
  required Color color,
}) {
  return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFF111C2D),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: Colors.white10,
      ),
    ),
    child: Row(
      children: [

        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(
            icon,
            color: color,
            size: 32,
          ),
        ),

        const SizedBox(width: 18),

        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                value,
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

}

class GuardianHomePage {
  const GuardianHomePage();
}