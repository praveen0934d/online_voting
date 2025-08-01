import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:online_voting/models/candidate_model.dart';
import 'package:online_voting/models/election_model.dart';
import 'package:online_voting/controllers/candidate_controller.dart';

class WinnerScreen extends StatefulWidget {
  final Election election;

  const WinnerScreen({super.key, required this.election});

  @override
  State<WinnerScreen> createState() => _WinnerScreenState();
}

class _WinnerScreenState extends State<WinnerScreen> {
  Candidate? winner;
  List<Candidate> allCandidates = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchWinner();
  }

  Future<void> fetchWinner() async {
    final candidates = await CandidateController().getCandidates(widget.election.id);
    if (candidates.isNotEmpty) {
      candidates.sort((a, b) => b.totalVotes.compareTo(a.totalVotes));
      setState(() {
        winner = candidates.first;
        allCandidates = candidates;
        loading = false;
      });
    } else {
      setState(() {
        loading = false;
      });
    }
  }

  List<PieChartSectionData> _buildPieChartSections() {
  return allCandidates.map((candidate) {
    final isWinner = candidate.id == winner?.id;
    final color = isWinner ? Colors.deepPurple : Colors.grey;
    return PieChartSectionData(
      color: color,
      value: candidate.totalVotes.toDouble(),
      title: '',
    );
  }).toList();
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Election Results"),
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : winner == null
              ? const Center(child: Text("No candidates found."))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "Election Over",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      CircleAvatar(
                        radius: 60,
                        backgroundImage: NetworkImage(winner!.photo),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        winner!.name.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "${winner!.party.toUpperCase()} PARTY",
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.deepPurple.shade50,
                          border: Border.all(color: Colors.deepPurple, width: 1.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "Total Votes: ${winner!.totalVotes}",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      const Text(
                        "Vote Distribution",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 250,
                        child: PieChart(
                          PieChartData(
                            sections: _buildPieChartSections(),
                            sectionsSpace: 4,
                            centerSpaceRadius: 40,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: allCandidates.map((c) {
                            final isWinner = c.id == winner!.id;
                            final color = isWinner ? Colors.deepPurple : Colors.grey;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 14,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      '${c.name} - ${c.totalVotes} vote${c.totalVotes == 1 ? '' : 's'}',
                                      style: const TextStyle(fontSize: 16),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      SizedBox(height: 20,),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "← Back to Home",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
