import 'dart:convert';
import 'package:online_voting/models/candidate_model.dart';

class Election {
  final String id;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final List<Candidate> candidates;

  Election({
    required this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.candidates,
  });

  bool get isCurrentlyActive {
    return isActive && endDate.isAfter(DateTime.now());
  }

  factory Election.fromMap(Map<String, dynamic> map) {
    return Election(
      id: map['_id']?.toString() ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      startDate: DateTime.parse(map['startDate']),
      endDate: DateTime.parse(map['endDate']),
      isActive: map['isActive'] ?? false,
      candidates: _parseCandidates(map['candidates']),
    );
  }

  static List<Candidate> _parseCandidates(dynamic data) {
    if (data == null || data is! List) return [];

    try {
      return data.map<Candidate>((e) {
        if (e is Map<String, dynamic>) {
          return Candidate.fromMap(e);
        } else if (e is String) {
          return Candidate(
            id: e,
            name: '',
            party: '',
            photo: '',
            election: '', // ⬅️ Safe default for string candidate IDs
            totalVotes: 0,
          );
        } else {
          throw Exception('Invalid candidate format: $e');
        }
      }).toList();
    } catch (e) {
      print('❌ Error parsing candidates: $e');
      return [];
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'isActive': isActive,
      'candidates': candidates.map((e) => e.toMap()).toList(),
    };
  }

  factory Election.fromJson(String source) =>
      Election.fromMap(json.decode(source));

  String toJson() => json.encode(toMap());
}
