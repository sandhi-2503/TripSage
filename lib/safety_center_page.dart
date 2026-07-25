import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
// QR image generated via external service URL (no package required)

class SafetyCenterPage extends StatefulWidget {
  const SafetyCenterPage({Key? key}) : super(key: key);

  @override
  State<SafetyCenterPage> createState() => _SafetyCenterPageState();
}

class _SafetyCenterPageState extends State<SafetyCenterPage> {
  String _name = 'Traveller';
  String? _photoUrl;
  String _blood = 'O+';
  String _emergency = 'Not set';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = FirebaseAuth.instance.currentUser;
    final prefs = await SharedPreferences.getInstance();
    String name = user?.displayName ?? prefs.getString('name') ?? 'Traveller';
    String? photo = user?.photoURL ?? prefs.getString('photo_url');
    String blood = prefs.getString('safety_blood') ?? 'O+';
    String emergency = prefs.getString('safety_emergency') ?? 'Not set';

    // Try to load from Firestore if user is signed in
    try {
      if (user != null) {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (doc.exists) {
          final data = doc.data();
          if (data != null) {
            name = data['name'] ?? name;
            photo = data['photo_url'] ?? photo;
            blood = data['safety_blood'] ?? blood;
            emergency = data['safety_emergency'] ?? emergency;
          }
        }
      }
    } catch (_) {}

    setState(() {
      _name = name;
      _photoUrl = photo;
      _blood = blood;
      _emergency = emergency;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.dialogTheme.backgroundColor ?? theme.cardColor;
    final subtitleColor = theme.textTheme.bodyMedium?.color?.withOpacity(0.8);

    final qrData = '{"name":"$_name","blood":"$_blood","emergency":"$_emergency"}';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Safety Center'),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.textTheme.bodyLarge?.color),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Align(alignment: Alignment.centerLeft, child: Text('Digital Tourist ID', style: TextStyle(color: theme.textTheme.bodyLarge?.color, fontSize: 18, fontWeight: FontWeight.w800))),
                const SizedBox(height: 18),
                Container(
                  decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withOpacity(0.04))),
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: _photoUrl != null
                            ? Image.network(_photoUrl!, width: 120, height: 120, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholderImage())
                            : _placeholderImage(),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(_name, style: TextStyle(color: theme.textTheme.bodyLarge?.color, fontSize: 20, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 6),
                          Text('Blood Group: $_blood', style: TextStyle(color: subtitleColor, fontSize: 14)),
                          const SizedBox(height: 6),
                          Text('Emergency: $_emergency', style: TextStyle(color: subtitleColor, fontSize: 14)),
                          const SizedBox(height: 12),
                          Row(children: [
                            ElevatedButton.icon(
                              onPressed: () => _showEditDialog(),
                              icon: const Icon(Icons.edit, size: 16),
                              label: const Text('Edit'),
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF009688)),
                            ),
                            const SizedBox(width: 12),
                            Text('Share', style: TextStyle(color: subtitleColor)),
                          ])
                        ]),
                      ),

                      const SizedBox(width: 18),

                      Container(
                        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.all(8),
                        child: SizedBox(
                          width: 110,
                          height: 110,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.network(
                              'https://api.qrserver.com/v1/create-qr-code/?size=220x220&data=${Uri.encodeComponent(qrData)}',
                              width: 110,
                              height: 110,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text('Keep this ID handy for emergency support. Use the edit button to update blood group and emergency contact. The QR contains essential info.', style: TextStyle(color: subtitleColor, fontSize: 13)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _placeholderImage() => Container(width: 120, height: 120, color: Colors.grey.shade800, child: const Icon(Icons.person, size: 56, color: Colors.white24));

  Future<void> _showEditDialog() async {
    final bloodCtrl = TextEditingController(text: _blood);
    final emCtrl = TextEditingController(text: _emergency);
    final result = await showDialog<bool>(context: context, builder: (ctx) {
      return AlertDialog(
        backgroundColor: Theme.of(context).dialogBackgroundColor,
        title: const Text('Edit ID'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: bloodCtrl, decoration: const InputDecoration(labelText: 'Blood Group')),
          TextField(controller: emCtrl, decoration: const InputDecoration(labelText: 'Emergency Contact')),
        ],),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save'))],
      );
    });

    if (result == true) {
      final prefs = await SharedPreferences.getInstance();
      final newBlood = bloodCtrl.text.trim();
      final newEm = emCtrl.text.trim();
      await prefs.setString('safety_blood', newBlood);
      await prefs.setString('safety_emergency', newEm);

      // Also sync to Firestore if signed in
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
            'safety_blood': newBlood,
            'safety_emergency': newEm,
            'name': _name,
            'photo_url': _photoUrl,
          }, SetOptions(merge: true));
        }
      } catch (_) {}

      setState(() {
        _blood = newBlood;
        _emergency = newEm;
      });
    }
  }
}

// Using remote QR image service; no local painter required.
