import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/claim.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Add a new claim
  Future<bool> addClaim(Claim claim) async {
    try {
      await _db.collection('claims').add(claim.toMap());

      // Update RA taDAUsed
      if (claim.claimType == 'RA_TADA') {
        await _db.collection('ras').doc(claim.raId).update({
          'taDAUsed': FieldValue.increment(claim.amount),
        });
      }

      // Update MP taDAUsed or heUsed
      if (claim.claimType == 'MP_TADA') {
        await _db.collection('members').doc(claim.mpId).update({
          'taDAUsed': FieldValue.increment(claim.amount),
        });
      } else if (claim.claimType == 'MP_HE') {
        await _db.collection('members').doc(claim.mpId).update({
          'heUsed': FieldValue.increment(claim.amount),
        });
      }

      return true;
    } catch (e) {
      debugPrint('addClaim error: $e');
      return false;
    }
  }

  // Delete a claim and reverse the budget
  Future<bool> deleteClaim(Claim claim) async {
    try {
      await _db.collection('claims').doc(claim.claimId).delete();

      // Reverse RA budget
      if (claim.claimType == 'RA_TADA') {
        await _db.collection('ras').doc(claim.raId).update({
          'taDAUsed': FieldValue.increment(-claim.amount),
        });
      }

      // Reverse MP budget
      if (claim.claimType == 'MP_TADA') {
        await _db.collection('members').doc(claim.mpId).update({
          'taDAUsed': FieldValue.increment(-claim.amount),
        });
      } else if (claim.claimType == 'MP_HE') {
        await _db.collection('members').doc(claim.mpId).update({
          'heUsed': FieldValue.increment(-claim.amount),
        });
      }

      return true;
    } catch (e) {
      debugPrint('deleteClaim error: $e');
      return false;
    }
  }

  // Update a claim
  Future<bool> updateClaim(String claimId, Map<String, dynamic> data) async {
    try {
      await _db.collection('claims').doc(claimId).update(data);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Get claims stream for a specific RA — NO orderBy to avoid index requirement
  Stream<QuerySnapshot> getClaimsStream(String raId) {
    return _db.collection('claims').where('raId', isEqualTo: raId).snapshots();
  }

  // Get all claims stream (Admin)
  Stream<QuerySnapshot> getAllClaimsStream() {
    return _db.collection('claims').snapshots();
  }

  // Get all members stream
  Stream<QuerySnapshot> getMembersStream() {
    return _db.collection('members').orderBy('name').snapshots();
  }

  // Get all RAs stream
  Stream<QuerySnapshot> getRAsStream() {
    return _db.collection('ras').orderBy('name').snapshots();
  }

  // Get user data
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      return doc.data();
    } catch (e) {
      return null;
    }
  }
}
