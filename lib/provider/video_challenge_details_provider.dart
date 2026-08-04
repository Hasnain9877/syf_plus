import 'package:flutter/material.dart';

import '../model/challenge_participants_model.dart' as user;
import '../webservice/apiservice.dart';

class VideoChallengeDetailsProvider extends ChangeNotifier {
  user.ChallengeParticipantsModel challengeParticipantsModel =
      user.ChallengeParticipantsModel();
  List<user.Participant>? userList = [];

  bool loading = false;
  /* Post Pagination */
  bool loadMore = false;
  int? totalRows, totalPage, currentPage;
  bool? isMorePage;
  Future<void> getFollow(dynamic challengeId, pageNo) async {
    loading = true;
    challengeParticipantsModel = await ApiService().participateChallengeList(
      challengeId,
      pageNo,
    );
    if (challengeParticipantsModel.status == 200) {
      setPagination(
        challengeParticipantsModel.totalRows,
        challengeParticipantsModel.totalPage,
        challengeParticipantsModel.currentPage,
        challengeParticipantsModel.morePage,
      );
      if (challengeParticipantsModel.result?[0].participants != null &&
          (challengeParticipantsModel.result?[0].participants?.length ?? 0) >
              0) {
        for (
          var i = 0;
          i < (challengeParticipantsModel.result?[0].participants?.length ?? 0);
          i++
        ) {
          userList?.add(
            challengeParticipantsModel.result?[0].participants?[i] ??
                user.Participant(),
          );
        }
        final Map<int, user.Participant> postMap = {};
        userList?.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        userList = postMap.values.toList();
        setLoadMore(false);
      }
    }
    loading = false;
    notifyListeners();
  }

  void setLoadMore(bool loadMore) {
    this.loadMore = loadMore;
    notifyListeners();
  }

  void setPagination(
    int? totalRows,
    int? totalPage,
    int? currentPage,
    bool? morePage,
  ) {
    this.currentPage = currentPage;
    this.totalRows = totalRows;
    this.totalPage = totalPage;
    isMorePage = morePage;
    notifyListeners();
  }

  void providerNoti() {
    notifyListeners();
  }

  void clearProvider() {
    challengeParticipantsModel = user.ChallengeParticipantsModel();
    userList = [];
    userList?.clear();
    loading = false;
    loadMore = false;
    totalRows;
    totalPage;
    currentPage;
    isMorePage;
  }

  /* ========================= Audio Palyer Ended ======================= */
}
