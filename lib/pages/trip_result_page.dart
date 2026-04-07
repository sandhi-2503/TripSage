import 'package:flutter/material.dart';

class TripResultPage extends StatelessWidget {
  final String tripPlan;

  const TripResultPage({
    Key? key,
    required this.tripPlan,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Your AI Trip Plan"),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Text(
          tripPlan,
          style: const TextStyle(
            fontSize: 16,
            height: 1.6,
          ),
        ),
      ),
    );
  }
}
