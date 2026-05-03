import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants/budget_ceilings.dart';

class CalculationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── FIRESTORE BUDGET QUERIES ─────────────────────────────────
  Future<double> calculateRATADARemaining(String raId) async {
    final snapshot = await _db
        .collection('claims')
        .where('raId', isEqualTo: raId)
        .where('claimType', isEqualTo: 'RA_TADA')
        .get();
    double used = snapshot.docs.fold(
      0,
      (accumulator, doc) => accumulator + (doc['amount'] ?? 0).toDouble(),
    );
    return BudgetCeilings.raTADA - used;
  }

  Future<double> calculateMPTADARemaining(String mpId) async {
    final snapshot = await _db
        .collection('claims')
        .where('mpId', isEqualTo: mpId)
        .where('claimType', isEqualTo: 'MP_TADA')
        .get();
    double used = snapshot.docs.fold(
      0,
      (accumulator, doc) => accumulator + (doc['amount'] ?? 0).toDouble(),
    );
    return BudgetCeilings.mpTADA - used;
  }

  Future<double> calculateMPHERemaining(String mpId) async {
    final snapshot = await _db
        .collection('claims')
        .where('mpId', isEqualTo: mpId)
        .where('claimType', isEqualTo: 'MP_HE')
        .get();
    double used = snapshot.docs.fold(
      0,
      (accumulator, doc) => accumulator + (doc['amount'] ?? 0).toDouble(),
    );
    return BudgetCeilings.mpHE - used;
  }

  Future<double> calculateOverallMPTADA() async {
    final snapshot = await _db
        .collection('claims')
        .where('claimType', isEqualTo: 'MP_TADA')
        .get();
    double used = snapshot.docs.fold(
      0,
      (accumulator, doc) => accumulator + (doc['amount'] ?? 0).toDouble(),
    );
    return BudgetCeilings.totalMpTADA - used;
  }

  Future<double> calculateOverallRATADA() async {
    final snapshot = await _db
        .collection('claims')
        .where('claimType', isEqualTo: 'RA_TADA')
        .get();
    double used = snapshot.docs.fold(
      0,
      (accumulator, doc) => accumulator + (doc['amount'] ?? 0).toDouble(),
    );
    return BudgetCeilings.totalRaTADA - used;
  }

  Future<double> calculateOverallHE() async {
    final snapshot = await _db
        .collection('claims')
        .where('claimType', isEqualTo: 'MP_HE')
        .get();
    double used = snapshot.docs.fold(
      0,
      (accumulator, doc) => accumulator + (doc['amount'] ?? 0).toDouble(),
    );
    return BudgetCeilings.totalMpHE - used;
  }

  Future<bool> validateClaim({
    required String claimType,
    required double amount,
    required String raId,
    required String mpId,
  }) async {
    double remaining;
    if (claimType == 'RA_TADA') {
      remaining = await calculateRATADARemaining(raId);
    } else if (claimType == 'MP_TADA') {
      remaining = await calculateMPTADARemaining(mpId);
    } else {
      remaining = await calculateMPHERemaining(mpId);
    }
    return amount <= remaining;
  }
}
