import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants/budget_ceilings.dart';

class BudgetProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  double _mpTADAUsed = 0;
  double _raTADAUsed = 0;
  double _mpHEUsed = 0;

  double get mpTADAUsed => _mpTADAUsed;
  double get raTADAUsed => _raTADAUsed;
  double get mpHEUsed => _mpHEUsed;

  double get mpTADARemaining => BudgetCeilings.mpTADA - _mpTADAUsed;
  double get raTADARemaining => BudgetCeilings.raTADA - _raTADAUsed;
  double get mpHERemaining => BudgetCeilings.mpHE - _mpHEUsed;

  double get mpTADAPercent =>
      (_mpTADAUsed / BudgetCeilings.mpTADA).clamp(0.0, 1.0);
  double get raTADAPercent =>
      (_raTADAUsed / BudgetCeilings.raTADA).clamp(0.0, 1.0);
  double get mpHEPercent => (_mpHEUsed / BudgetCeilings.mpHE).clamp(0.0, 1.0);

  void listenToRA(String raId, String mpId) {
    // Listen to RA TA/DA
    _db
        .collection('claims')
        .where('raId', isEqualTo: raId)
        .where('claimType', isEqualTo: 'RA_TADA')
        .snapshots()
        .listen((snapshot) {
          _raTADAUsed = snapshot.docs.fold(
            0,
            (accumulator, doc) => accumulator + (doc['amount'] ?? 0).toDouble(),
          );
          notifyListeners();
        });

    // Listen to MP TA/DA
    _db
        .collection('claims')
        .where('mpId', isEqualTo: mpId)
        .where('claimType', isEqualTo: 'MP_TADA')
        .snapshots()
        .listen((snapshot) {
          _mpTADAUsed = snapshot.docs.fold(
            0,
            (accumulator, doc) => accumulator + (doc['amount'] ?? 0).toDouble(),
          );
          notifyListeners();
        });

    // Listen to MP H&E
    _db
        .collection('claims')
        .where('mpId', isEqualTo: mpId)
        .where('claimType', isEqualTo: 'MP_HE')
        .snapshots()
        .listen((snapshot) {
          _mpHEUsed = snapshot.docs.fold(
            0,
            (accumulator, doc) => accumulator + (doc['amount'] ?? 0).toDouble(),
          );
          notifyListeners();
        });
  }

  void reset() {
    _mpTADAUsed = 0;
    _raTADAUsed = 0;
    _mpHEUsed = 0;
    notifyListeners();
  }
}
