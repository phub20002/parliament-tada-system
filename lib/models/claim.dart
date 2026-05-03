import 'package:cloud_firestore/cloud_firestore.dart';

class Claim {
  final String claimId;
  final String raId;
  final String mpId;
  final String raName;
  final String mpName;
  final String claimType; // RA_TADA | MP_TADA | MP_HE
  final DateTime date;
  final double amount;
  final String destination;
  final String purpose;
  final bool mpAccompanied;
  final List<String> documentURLs;
  final double remainingSnapshot;
  final DateTime createdAt;

  Claim({
    required this.claimId,
    required this.raId,
    required this.mpId,
    required this.raName,
    required this.mpName,
    required this.claimType,
    required this.date,
    required this.amount,
    required this.destination,
    required this.purpose,
    required this.mpAccompanied,
    required this.documentURLs,
    required this.remainingSnapshot,
    required this.createdAt,
  });

  factory Claim.fromMap(Map<String, dynamic> map, String id) {
    return Claim(
      claimId: id,
      raId: map['raId'] ?? '',
      mpId: map['mpId'] ?? '',
      raName: map['raName'] ?? '',
      mpName: map['mpName'] ?? '',
      claimType: map['claimType'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      amount: (map['amount'] ?? 0).toDouble(),
      destination: map['destination'] ?? '',
      purpose: map['purpose'] ?? '',
      mpAccompanied: map['mpAccompanied'] ?? false,
      documentURLs: List<String>.from(map['documentURLs'] ?? []),
      remainingSnapshot: (map['remainingSnapshot'] ?? 0).toDouble(),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'raId': raId,
      'mpId': mpId,
      'raName': raName,
      'mpName': mpName,
      'claimType': claimType,
      'date': Timestamp.fromDate(date),
      'amount': amount,
      'destination': destination,
      'purpose': purpose,
      'mpAccompanied': mpAccompanied,
      'documentURLs': documentURLs,
      'remainingSnapshot': remainingSnapshot,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
