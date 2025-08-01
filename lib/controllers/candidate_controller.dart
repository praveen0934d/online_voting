import 'dart:convert';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter/material.dart';
import 'package:online_voting/global_variables.dart';
import 'package:online_voting/models/candidate_model.dart';
import 'package:http/http.dart' as http;
import 'package:online_voting/services/manage_http_response.dart';

class CandidateController {
  Future<void> addCandidate({
    required context,
    required name,
    required party,
    required photo,
    required String election,
  }) async {
    try {
      final cloudinary = CloudinaryPublic("dz9wql9so", "bali0vfk");
      CloudinaryResponse imageResponse = await cloudinary.uploadFile(
        CloudinaryFile.fromBytesData(
          photo,
          identifier: 'photo',
          folder: 'Candidate',
        ),
      );

      String image = imageResponse.secureUrl;

      Candidate candidate = Candidate(
        id: "",
        name: name,
        party: party,
        photo: image,
        election: election,
        totalVotes: 0,
      );
      print('📤 Sending candidate: ${candidate.toJson()}');
      http.Response response = await http.post(
        Uri.parse('$uri/api/candidate'),
        body: candidate.toJson(),
        headers: <String, String>{
          "Content-Type": 'application/json; charset=UTF-8',
        },
      );
      manageHttpResponse(
        response: response,
        context: context,
        onSuccess: () {
          Navigator.pop(context);
        },
      );
    } catch (e) {
      print("Error is $e");
      showSnackBar(context, "Something went wrong: $e");
      Navigator.pop(context);
    }
  }

  Future<List<Candidate>> fetchCandidatesByElectionId(String electionId) async {
    try {
      final response = await http.get(
        Uri.parse('$uri/api/candidate/$electionId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> body = json.decode(response.body);
        return body
            .map((json) => Candidate.fromMap(json as Map<String, dynamic>))
            .toList();
      } else {
        print("Error fetching candidates: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("Exception fetching candidates: $e");
      return [];
    }
  }

  Future<Map<String, dynamic>> voteForCandidate(String candidateId, String userId) async {
  final response = await http.post(
    Uri.parse('$uri/api/vote'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'candidateId': candidateId, 'userId': userId}),
  );

    return jsonDecode(response.body);
  }

  Future<List<Candidate>> getCandidates(String electionId) async {
    try {
      final response = await http.get(
        Uri.parse('$uri/api/candidate/$electionId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data
          .map((json) => Candidate.fromMap(json as Map<String, dynamic>))
          .toList();
      } else {
        throw Exception('Failed to fetch candidates');
      }
    } catch (e) {
      print('Error in getCandidates: $e');
      return [];
    }
  }

}
