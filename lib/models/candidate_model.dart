import 'dart:convert';

class Candidate {
  final String id;
  final String name;
  final String party;
  final String photo;
  final String election; // ← now a String, not Election
  final int totalVotes;

  Candidate({
    required this.id,
    required this.name,
    required this.party,
    required this.photo,
    required this.election,
    required this.totalVotes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'party': party,
      'photo': photo,
      'election': election, // Only if not null
      'totalVotes': totalVotes,
    };
  }

  String toJson() => json.encode(toMap());

  factory Candidate.fromMap(Map<String, dynamic> map) {
    return Candidate(
      id: map['_id'] ?? '',
      name: map['name'] ?? '',
      party: map['party'] ?? '',
      photo: map['photo'] ?? '',
          election: map['election'] is String
        ? map['election']
        : map['election']?['_id'] ?? '', // Or keep it null if it's just an ID
      totalVotes: map['totalVotes'] ?? 0,
    );
  }

  factory Candidate.fromJson(String source) =>
      Candidate.fromMap(json.decode(source));
}
