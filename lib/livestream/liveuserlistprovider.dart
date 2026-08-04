import 'dart:async';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import '/livestream/liveuserlistmodel.dart' as liveuser;
import '/model/profilemodel.dart';
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';

class LiveUserListProvider extends ChangeNotifier {
  ProfileModel profileModel = ProfileModel();
  List<liveuser.Result> liveUserList = [];
  bool loading = false;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  /// Start real‑time listener (used in LiveUserList screen)
  void startListening() {
    _subscription?.cancel();
    loading = true;
    notifyListeners();
    _subscription = FirebaseFirestore.instance
        .collection('live_rooms')
        .where('status', isEqualTo: 'live')
        .snapshots()
        .listen((snapshot) {
          try {
            final List<liveuser.Result> fetched = [];

            for (var doc in snapshot.docs) {
              final data = doc.data();

              // FirebaseFirestore.instance
              //     .collection('live_rooms')
              //     .doc(doc.id)
              //     .delete();

              fetched.add(
                liveuser.Result(
                  id: int.tryParse(doc.id) ?? 0,
                  roomId: data['roomId'] ?? '',
                  userId: int.tryParse(data['hostId'] ?? '0') ?? 0,
                  totalView: data['viewerCount'] ?? 0,
                  status: 1,
                  createdAt: null,
                  updatedAt: null,
                  userName: data['hostName'] ?? '',
                  fullName: data['hostName'] ?? '',
                  email: '',
                  countryCode: '',
                  mobileNumber: '',
                  countryName: '',
                  image: data['hostImage'] ?? '',
                  isFake: 0,
                  isBuy: 0,
                ),
              );
            }
            liveUserList = fetched;
            loading = false;
            notifyListeners();
          } catch (e) {
            log("Error: $e");
          }
        });
  }

  /// One‑time fetch (used for manual refresh after leaving a live stream)
  // Future<void> getLiveUserList() async {
  //   loading = true;
  //   notifyListeners();
  //   try {
  //     final snapshot = await FirebaseFirestore.instance
  //         .collection('live_rooms')
  //         .where('status', isEqualTo: 'live')
  //         .get();
  //     final List<liveuser.Result> fetched = [];
  //     for (var doc in snapshot.docs) {
  //       final data = doc.data();
  //       fetched.add(
  //         liveuser.Result(
  //           id: int.tryParse(doc.id) ?? 0,
  //           roomId: data['roomId'] ?? '',
  //           userId: int.tryParse(data['hostId'] ?? '0') ?? 0,
  //           totalView: data['viewerCount'] ?? 0,
  //           status: 1,
  //           createdAt: null,
  //           updatedAt: null,
  //           userName: data['hostName'] ?? '',
  //           fullName: data['hostName'] ?? '',
  //           email: '',
  //           countryCode: '',
  //           mobileNumber: '',
  //           countryName: '',
  //           image: data['hostImage'] ?? '',
  //           isFake: 0,
  //           isBuy: 0,
  //         ),
  //       );
  //     }
  //     liveUserList = fetched;
  //   } catch (e) {
  //     debugPrint('Error fetching live rooms: $e');
  //   }
  //   loading = false;
  //   notifyListeners();
  // }

  /// Stop the real‑time listener
  void stopListening() {
    _subscription?.cancel();
  }

  Future<void> getprofile(dynamic toUserId) async {
    profileModel = await ApiService().profile(toUserId);
    notifyListeners();
  }

  void clearProvider() {
    liveUserList = [];
    stopListening();
  }
}
