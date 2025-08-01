import 'package:flutter/material.dart';
import 'package:online_voting/controllers/election_controller.dart';
import 'package:online_voting/models/election_model.dart';
import 'package:online_voting/screens/admin_screen/add_election.dart';
import 'package:online_voting/screens/election_result_screen.dart';
import 'package:online_voting/screens/voting_screen.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../services/auth_storage.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ElectionController electionController = ElectionController();

  late Future<List<Election>> _electionsFuture;

  @override
  void initState() {
    super.initState();
    _electionsFuture = electionController.fetchElections();
  }



  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = Provider.of<UserProvider>(context).user;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: Text("Welcome ${user?.name ?? ''}"),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              context.read<UserProvider>().clearUser();
              await AuthStorage.clearUser();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Election>>(
        future: _electionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          final elections = snapshot.data ?? [];
          if (elections.isEmpty) {
            return Center(child: Text("no elections"));
          }

          return ListView.builder(
            itemCount: elections.length,
            itemBuilder: (context, index) {
              final election = elections[index];
              return Card(
                margin: EdgeInsets.all(8),
                elevation: 2,
                child: ListTile(
                  title: Text(election.title),
                  subtitle: Text(election.description),
                  trailing: Text(
                    election.isCurrentlyActive ? 'Active' : 'Inactive',
                    style: TextStyle(
                      color: election.isCurrentlyActive ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: () {
                    if (election.isCurrentlyActive) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => VotingScreen(
                            electionId: election.id,
                            isAdmin: false,
                          ),
                        ),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => WinnerScreen(election: election), // ✅ redirect here
                        ),
                      );
                    }
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: userProvider.isAdmin
        ? FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddElection()),
              );
            },
            label: const Text(
              "Add Election",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            icon: const Icon(Icons.add,color: Colors.white),
            backgroundColor: Colors.deepPurple,
          )
        : null,
    );
  }
}
