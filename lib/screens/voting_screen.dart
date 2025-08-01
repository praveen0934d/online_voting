import 'package:flutter/material.dart';
import 'package:online_voting/controllers/candidate_controller.dart';
import 'package:online_voting/models/candidate_model.dart';
import 'package:online_voting/providers/user_provider.dart';
import 'package:online_voting/screens/admin_screen/add_candidate.dart';
import 'package:provider/provider.dart';

class VotingScreen extends StatefulWidget {
  final String electionId;
  final bool isAdmin;
  const VotingScreen({super.key, required this.electionId,required this.isAdmin});
  @override
  State<VotingScreen> createState() => _VotingScreenState();
}

class _VotingScreenState extends State<VotingScreen> {
  final CandidateController _candidateController = CandidateController();
  late Future<List<Candidate>> _candidateFuture;


  @override
  void initState() {
    super.initState();
    print("Is Admin: ${widget.isAdmin}");
    _candidateFuture = _candidateController.fetchCandidatesByElectionId(
      widget.electionId,
    );
  }

  void voteForCandidate(String candidateId) async {
  final userProvider = Provider.of<UserProvider>(context, listen: false);
  final userId = userProvider.user!.id;

  try {
    final response = await _candidateController.voteForCandidate(candidateId, userId);

    if (response['msg'] == 'Vote recorded') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ Vote successfully recorded!")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ ${response['msg']}")),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("❌ Error: $e")),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.deepPurple, title: Text("vote here")),
      body: FutureBuilder(
        future: _candidateFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final candidates = snapshot.data ?? [];
          if (candidates.isEmpty) {
            return Center(child: Text("No candidate"));
          }

          print("Candidates loaded: ${candidates.length}");

          return ListView.builder(
            itemCount: candidates.length,
            itemBuilder: (context, index) {
              final candidate = candidates[index];
              return Card(
                margin: EdgeInsets.all(8),
                elevation: 2,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: NetworkImage(candidate.photo),
                  ),
                  title: Text(candidate.name),
                  subtitle: Text(candidate.party),
                  trailing: ElevatedButton(
                    onPressed: () => voteForCandidate(candidate.id),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: Text("Vote",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),),
                  ),
                ),
              );
            },
          );
        }
      ),
      
      floatingActionButton: userProvider.isAdmin
        ? FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddCandidate(electionId: widget.electionId)),
              );
            },
            label: const Text(
              "Add Candidate",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            icon: const Icon(Icons.add,color: Colors.white),
            backgroundColor: Colors.deepPurple,
          )
        : null,
    );
  }
}
