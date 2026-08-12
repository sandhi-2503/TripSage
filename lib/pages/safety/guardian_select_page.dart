// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_1/models/emergency_contact_model.dart';
import 'package:flutter_application_1/services/emergency_contact_service.dart';

import '../models/emergency_contact_model.dart';
import '../services/emergency_contact_service.dart';

class GuardianSelectPage extends StatefulWidget {
  const GuardianSelectPage({super.key});

  @override
  State<GuardianSelectPage> createState() => _GuardianSelectPageState();
}

class _GuardianSelectPageState extends State<GuardianSelectPage> {

  final EmergencyContactService _contactService =
      EmergencyContactService();

  List<EmergencyContactModel> contacts = [];

  final Set<String> selected = {};

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadContacts();
  }

  Future<void> loadContacts() async {
    contacts = await _contactService.getContacts();

    setState(() {
      loading = false;
    });
  }

  Future<void> startGuardianMode() async {

    if (selected.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Select at least one guardian"),
        ),
      );

      return;
    }

    final uid = FirebaseAuth.instance.currentUser!.uid;

    final selectedContacts = contacts
        .where((c) => selected.contains(c.id))
        .map((c) => {
              "id": c.id,
              "name": c.name,
              "phone": c.phone,
              "relationship": c.relationship,
            })
        .toList();

    await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .collection("guardian_session")
        .doc("current")
        .set({

      "active": true,

      "startedAt": Timestamp.now(),

      "selectedGuardians": selectedContacts,

    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Guardian Mode Started"),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Select Guardians"),
      ),

      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Column(

              children: [

                Expanded(

                  child: ListView.builder(

                    itemCount: contacts.length,

                    itemBuilder: (context, index) {

                      final contact = contacts[index];

                      return CheckboxListTile(

                        value: selected.contains(contact.id),

                        title: Text(contact.name),

                        subtitle: Text(
                          "${contact.relationship}\n${contact.phone}",
                        ),

                        onChanged: (value) {

                          setState(() {

                            if (value!) {

                              selected.add(contact.id);

                            } else {

                              selected.remove(contact.id);

                            }
                          });
                        },
                      );
                    },
                  ),
                ),

                Padding(

                  padding: const EdgeInsets.all(16),

                  child: SizedBox(

                    width: double.infinity,

                    height: 55,

                    child: ElevatedButton(

                      onPressed: startGuardianMode,

                      child: const Text(
                        "Start Guardian Mode",
                      ),
                    ),
                  ),
                )
              ],
            ),
    );
  }
}