import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';
import '../widgets/neon_card.dart';

class SavingsGoalScreen extends StatefulWidget {
  const SavingsGoalScreen({super.key});

  @override
  State<SavingsGoalScreen> createState() => _SavingsGoalScreenState();
}

class _SavingsGoalScreenState extends State<SavingsGoalScreen> {
  final _goalController = TextEditingController(text: 'New Laptop');
  final _targetAmountController = TextEditingController(text: '2000');
  bool _isEditing = false;

  @override
  void dispose() {
    _goalController.dispose();
    _targetAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firestoreService = context.watch<FirestoreService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Impulse Goal'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.check : Icons.edit),
            onPressed: () {
              setState(() {
                _isEditing = !_isEditing;
              });
            },
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreService.streamTransactions(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          double currentSavings = 0.0;
          for (var doc in snapshot.data!.docs) {
             final data = doc.data() as Map<String, dynamic>;
             if (data['isImpulseSave'] == true) {
               currentSavings += (data['amount'] as num).toDouble();
             }
          }

          final targetAmount = double.tryParse(_targetAmountController.text) ?? 1000.0;
          final progress = (currentSavings / targetAmount).clamp(0.0, 1.0);

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                NeonCard(
                  child: Column(
                    children: [
                      if (_isEditing)
                        TextField(
                          controller: _goalController,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          decoration: const InputDecoration(labelText: 'Goal Name'),
                        )
                      else
                        Text(
                          _goalController.text,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      const SizedBox(height: 20),
                      if (_isEditing)
                         TextField(
                          controller: _targetAmountController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF00FF94)),
                          decoration: const InputDecoration(labelText: 'Target Amount', prefixText: '\$'),
                        )
                      else
                        Text(
                          '\$${currentSavings.toStringAsFixed(0)} / \$${targetAmount.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00FF94),
                          ),
                        ),
                      const SizedBox(height: 20),
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 20,
                        backgroundColor: Colors.white10,
                        color: const Color(0xFF00FF94),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${(progress * 100).toStringAsFixed(1)}% Funded',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  "Every impulse you resist gets you closer to this goal!",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
