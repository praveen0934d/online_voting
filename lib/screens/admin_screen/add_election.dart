import 'package:flutter/material.dart';
import 'package:online_voting/controllers/election_controller.dart';
import 'package:online_voting/models/candidate_model.dart';
import 'package:online_voting/screens/home_screen.dart';

class AddElection extends StatefulWidget {
  const AddElection({super.key});

  @override
  State<AddElection> createState() => _AddEleccionState();
}

class _AddEleccionState extends State<AddElection> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ElectionController _electionController = ElectionController();

  late String title = '';
  late String description = '';
  late bool isActive = true;
  bool isLoading = false;

  DateTime? startDate;
  DateTime? endDate;

  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();

  Future<void> addElection() async {
    setState(() => isLoading = true);

    await _electionController
        .createElection(
          context: context,
          title: title,
          description: description,
          startDate: startDate!,
          endDate: endDate!,
          isActive: true,
          candidates: <Candidate>[],
        )
        .whenComplete(() {
          setState(() => isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ Election added successfully!')),
          );
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => HomeScreen()),
          );
        });
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🗳 Add Election"),
        backgroundColor: Colors.deepPurple,
        elevation: 4,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 10,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Election Details",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Title
                  TextFormField(
                    onChanged: (value) => title = value,
                    validator: (value) => value!.isEmpty ? "Enter Title" : null,
                    decoration: _inputDecoration("Title"),
                  ),
                  const SizedBox(height: 16),

                  // Description
                  TextFormField(
                    onChanged: (value) => description = value,
                    validator: (value) =>
                        value!.isEmpty ? "Enter Description" : null,
                    decoration: _inputDecoration("Description"),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),

                  // Start Date
                  TextFormField(
                    readOnly: true,
                    controller: _startDateController,
                    decoration: _inputDecoration(
                      "Start Date",
                      icon: Icons.calendar_today,
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2024),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() {
                          startDate = picked;
                          _startDateController.text =
                              "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                        });
                      }
                    },
                    validator: (_) =>
                        startDate == null ? "Select a start date" : null,
                  ),
                  const SizedBox(height: 16),

                  // End Date
                  TextFormField(
                    readOnly: true,
                    controller: _endDateController,
                    decoration: _inputDecoration(
                      "End Date",
                      icon: Icons.calendar_today,
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: startDate ?? DateTime.now(),
                        firstDate: startDate ?? DateTime.now(),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() {
                          endDate = picked;
                          _endDateController.text =
                              "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                        });
                      }
                    },
                    validator: (_) =>
                        endDate == null ? "Select an end date" : null,
                  ),
                  const SizedBox(height: 30),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      icon: isLoading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            )
                          : const Icon(Icons.add),
                      label: Text(
                        isLoading ? "Adding..." : "Add Election",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          addElection();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, {IconData? icon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null ? Icon(icon) : null,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
      ),
    );
  }
}
