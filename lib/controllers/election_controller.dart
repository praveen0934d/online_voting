import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:online_voting/global_variables.dart';
import 'package:online_voting/models/candidate_model.dart';
import 'package:online_voting/models/election_model.dart';
import 'package:http/http.dart' as http;
import 'package:online_voting/services/manage_http_response.dart';

class ElectionController {
  Future<void> createElection({
    required BuildContext context,
    required String title,
    required String description,
    required DateTime startDate,
    required DateTime endDate,
    required bool isActive,
    required List<Candidate> candidates,
  }) async {
    try {
      final Election election = Election(
        id: '',
        title: title,
        description: description,
        startDate: startDate,
        endDate: endDate,
        isActive: isActive,
        candidates: candidates,
      );
      http.Response response = await http.post(
        Uri.parse('$uri/api/elections'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: election.toJson(),
      );
      manageHttpResponse(
        response: response,
        context: context,
        onSuccess: () {
          showSnackBar(context, "Election is added");
        },
      );
    } catch (e) {
      showSnackBar(context, "Error: $e");
    }
  }

  

  Future<List<Election>> fetchElections() async {
    try {
      final response = await http.get(
        Uri.parse('$uri/api/elections'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> body = json.decode(response.body);
        return body
            .map((json) => Election.fromMap(json as Map<String, dynamic>))
            .toList();
      } else {
        print('❌ Error fetching elections: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ Exception fetching elections: $e');
      return [];
    }
  }
}
