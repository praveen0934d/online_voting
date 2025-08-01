import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:online_voting/controllers/candidate_controller.dart';
import 'package:online_voting/models/election_model.dart';
import 'package:file_picker/file_picker.dart';
import 'package:online_voting/screens/voting_screen.dart';

class AddCandidate extends StatefulWidget {
  final dynamic electionId;
  const AddCandidate({super.key, required this.electionId});
  @override
  State<AddCandidate> createState() => _AddCandidateState();
}

class _AddCandidateState extends State<AddCandidate> {
  final GlobalKey<FormState> _formkey = GlobalKey<FormState>();
  final CandidateController _candidateController = CandidateController();
  List<Election> elections = [];

  bool isLoading = true;
  bool imagePicked = false;
  bool isCandidateLoading = false;

  late String name;
  late String party;
  Uint8List? pickedImageBytes;

  @override
  void initState() {
    super.initState();
  }

  void pickImage() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result != null && result.files.single.bytes != null) {
      setState(() {
        pickedImageBytes = result.files.single.bytes;
        imagePicked = true;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No image selected or failed to load image bytes.")),
      );
    }
  }

 Future<void> addCandidate() async {
  setState(() => isCandidateLoading = true);

  try {
    await _candidateController.addCandidate(
      context: context,
      name: name,
      party: party,
      photo: pickedImageBytes,
      election: widget.electionId,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Candidate added successfully!')),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => VotingScreen(
          electionId: widget.electionId,
          isAdmin: true,
        ),
      ),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('❌ Failed to add candidate: $e')),
    );
  } finally {
    setState(() => isCandidateLoading = false);
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Candidate"),
        backgroundColor: Colors.deepPurple,
        elevation: 4,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Card(
            elevation: 5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formkey,
                child: Column(
                  children: [
                    const Text(
                      "Candidate Details",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      onChanged: (value) => name = value,
                      validator: (value) =>
                          value!.isEmpty ? "Enter Name" : null,
                      decoration: _inputDecoration("Name"),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      onChanged: (value) => party = value,
                      validator: (value) =>
                          value!.isEmpty ? "Enter Party" : null,
                      decoration: _inputDecoration("Party"),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: pickImage,
                          child: Container(
                            height: 180,
                            width: 150,
                            color: Colors.grey,
                            child: Center(
                              child: imagePicked && pickedImageBytes != null
                                  ? Image.memory(
                                      pickedImageBytes!,
                                      width: 150,
                                      height: 180,
                                      fit: BoxFit.cover,
                                    )
                                  : const Text(
                                      "Pick Image",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            elevation: 5,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: pickImage,
                          child: const Text(
                            "Pick Image",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        icon: isCandidateLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              )
                            : const Icon(Icons.add),
                        onPressed: () {
                          if (_formkey.currentState!.validate()) {
                            if (pickedImageBytes == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("⚠ Please select an image"),
                                ),
                              );
                              return;
                            }
                            addCandidate();
                          }
                        },
                        label: Text(
                          isCandidateLoading ? "Adding..." : "Add Candidate",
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
                      ),
                    ),
                  ],
                ),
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
