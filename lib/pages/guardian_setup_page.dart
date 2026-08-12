import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/guardian_model.dart';
import '../services/guardian_service.dart';

class GuardianSetupPage extends StatefulWidget {
  const GuardianSetupPage({super.key});

  @override
  State<GuardianSetupPage> createState() => _GuardianSetupPageState();
}

class _GuardianSetupPageState extends State<GuardianSetupPage> {
  final _formKey = GlobalKey<FormState>();

  final GuardianService _guardianService = GuardianService();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  String relationship = "Brother";

  bool loading = false;

  final List<String> relationships = [
    "Father",
    "Mother",
    "Brother",
    "Sister",
    "Friend",
    "Husband",
    "Wife",
    "Other",
  ];

  Future<void> saveGuardian() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      loading = true;
    });

    try {
      final guardian = GuardianModel(
        id: "",
        guardianName: nameController.text.trim(),
        guardianPhone: phoneController.text.trim(),
        guardianEmail: emailController.text.trim(),
        relationship: relationship,
        guardianUid: null,
        hasTripSage: false,
        isActive: false,
        createdAt: Timestamp.now(),
      );

      await _guardianService.saveGuardian(guardian);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Guardian Added Successfully"),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff08111F),
      appBar: AppBar(
        backgroundColor: const Color(0xff08111F),
        title: const Text("Guardian Setup"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [

              const SizedBox(height: 20),

              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Guardian Name",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v!.isEmpty ? "Enter Guardian Name" : null,
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Phone Number",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v!.isEmpty ? "Enter Phone Number" : null,
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: "Email Address",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v!.isEmpty ? "Enter Email" : null,
              ),

              const SizedBox(height: 18),

              DropdownButtonFormField(
                value: relationship,
                items: relationships
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(e),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  relationship = v.toString();
                },
                decoration: const InputDecoration(
                  labelText: "Relationship",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 35),

              SizedBox(
                height: 55,
                child: ElevatedButton(
                  onPressed: loading ? null : saveGuardian,
                  child: loading
                      ? const CircularProgressIndicator()
                      : const Text(
                          "Save Guardian",
                          style: TextStyle(fontSize: 18),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}