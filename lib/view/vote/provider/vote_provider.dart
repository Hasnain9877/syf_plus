import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syfplus/model/voting_host_model.dart';
import 'package:syfplus/model/context_model.dart';
import 'package:syfplus/core/network/api_client.dart';

import '../model/voting_category_model.dart';

class VoteProvider extends ChangeNotifier {
  // Social app API base URL
  static const String _baseUrl = 'https://sautiyafaraja.com/public/api';

  final Dio _dio = ApiClient.create(baseUrl: '$_baseUrl/').dio;

  List<dynamic> contests = [];
  List<dynamic> votingBanners = [];
  List<dynamic> hosts = [];
  List<dynamic> leaderboard = [];

  bool isLoadingContests = false;
  bool isLoadingHosts = false;
  bool isLoadingVote = false;
  bool isLoadingLeaderboard = false;

  String errorContests = '';
  String errorHosts = '';
  String errorLeaderboard = '';

  Map<String, dynamic>? selectedContest;

  // ── Token helper ──────────────────────────────────────────────
  Future<String> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    // Primary key — saved by Utils.saveUserCreds() after login
    final token = prefs.getString('devicetoken') ?? '';
    if (token.isNotEmpty) return token;
    // Fallback keys
    for (final key in ['author', 'token', 'device_token', 'usertoken']) {
      final t = prefs.getString(key) ?? '';
      if (t.isNotEmpty) return t;
    }
    return '';
  }

  // ── Formatters ────────────────────────────────────────────────

  /// Formats "1.00000000" → "1"
  String formatVotePrice(String? price) {
    if (price == null || price.isEmpty) return '0';
    try {
      final double val = double.parse(price);
      if (val == val.truncateToDouble()) {
        return val.truncate().toString();
      }
      String s = val.toStringAsFixed(8);
      s = s.replaceAll(RegExp(r'0+$'), '');
      s = s.replaceAll(RegExp(r'\.$'), '');
      return s;
    } catch (_) {
      return price;
    }
  }

  /// Formats ISO date → "May 22, 2026"
  String formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final DateTime dt = DateTime.parse(dateStr).toLocal();
      const List<String> months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return dateStr;
    }
  }

  /// Returns human-readable countdown: "30 days left" / "Ends today" / "Ended"
  String daysRemaining(String? endDateStr) {
    if (endDateStr == null || endDateStr.isEmpty) return '';
    try {
      final DateTime end = DateTime.parse(endDateStr).toLocal();
      final int days = end.difference(DateTime.now()).inDays;
      if (days < 0) return 'Ended';
      if (days == 0) return 'Ends today';
      return '$days days left';
    } catch (_) {
      return '';
    }
  }

  /// Sums vote_count across all hosts
  int getTotalVotes(List<dynamic> hostList) {
    return hostList.fold<int>(
      0,
      (sum, host) => sum + ((host['vote_count'] as num?)?.toInt() ?? 0),
    );
  }

  // ── API Methods ───────────────────────────────────────────────


  Future<void> fetchVotingBanners() async {
    try {
      final Response response = await _dio.get(
        '$_baseUrl/voting/banners',
        options: Options(headers: {'Accept': 'application/json'}),
      );
      final data = response.data;
      if (data is Map && data['success'] == true) {
        votingBanners = List<dynamic>.from(data['data'] ?? []);
        notifyListeners();
      }
    } catch (_) {
      // Banner failure must never block competition loading.
    }
  }

  /// GET /voting/contests — No auth required
  Future<void> fetchContests({String search = ''}) async {
    clearErrors();
    isLoadingContests = true;
    errorContests = '';
    notifyListeners();

    try {
      final Response response = await _dio.get(
        '$_baseUrl/voting/contests',
        queryParameters: search.trim().isEmpty ? null : {'search': search.trim()},
        options: Options(headers: {'Accept': 'application/json'}),
      );
      final data = response.data;
      if (data['success'] == true) {
        contests = List<dynamic>.from(data['data'] ?? []);
        errorContests = '';
      } else {
        errorContests =
            data['message']?.toString() ?? 'Failed to load competitions.';
      }
    } on DioException catch (e) {
      errorContests = _parseDioError(e, 'Failed to load competitions.');
    } catch (_) {
      errorContests = 'An unexpected error occurred.';
    } finally {
      isLoadingContests = false;
      notifyListeners();
    }
  }

  Future<(bool, String)> submitCompetition({
    required String title,
    required String description,
    required int votePrice,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final token = await _getToken();
      if (token.isEmpty) return (false, 'Please log in to submit a competition.');
      String fmt(DateTime d) => d.toIso8601String();
      final response = await _dio.post(
        '$_baseUrl/voting/contests/submit',
        data: FormData.fromMap({
          'title': title.trim(),
          'description': description.trim(),
          'vote_price': votePrice,
          'start_date': fmt(startDate),
          'end_date': fmt(endDate),
        }),
        options: Options(headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'}),
      );
      final data = response.data;
      return (data['success'] == true, data['message']?.toString() ?? 'Competition submitted.');
    } on DioException catch (e) {
      final body = e.response?.data;
      if (body is Map && body['message'] != null) return (false, body['message'].toString());
      return (false, _parseDioError(e, 'Unable to submit competition.'));
    } catch (_) { return (false, 'Unable to submit competition.'); }
  }

  /// GET /voting/hosts?contest_id=X[&category_id=Y] — No auth required
  Future<void> fetchHosts(int contestId, {int? categoryId}) async {
    isLoadingHosts = true;
    errorHosts = '';
    hosts = [];
    notifyListeners();

    try {
      final queryParams = <String, dynamic>{'contest_id': contestId};
      if (categoryId != null) queryParams['category_id'] = categoryId;

      final Response response = await _dio.get(
        '$_baseUrl/voting/hosts',
        queryParameters: queryParams,
        options: Options(headers: {'Accept': 'application/json'}),
      );
      final data = response.data;
      if (data['success'] == true) {
        final rawHosts = List<dynamic>.from(data['data'] ?? []);
        hosts = rawHosts.map((h) {
          final map = Map<String, dynamic>.from(h);
          map['image_url'] = map['image'] ?? map['image_url'];
          return map;
        }).toList();
        errorHosts = '';
      } else {
        errorHosts = data['message']?.toString() ?? 'Failed to load nominees.';
      }
    } on DioException catch (e) {
      errorHosts = _parseDioError(e, 'Failed to load nominees.');
    } catch (_) {
      errorHosts = 'An unexpected error occurred.';
    } finally {
      isLoadingHosts = false;
      notifyListeners();
    }
  }

  /// POST /voting/hosts/{hostId}/vote — Bearer token REQUIRED
  /// Returns (success, message)
  Future<(bool, String)> castVote({required int hostId, int? contestId}) async {
    isLoadingVote = true;
    notifyListeners();

    try {
      final String token = await _getToken();
      if (token.isEmpty) {
        return (false, 'Session expired. Please log in again.');
      }

      final Response response = await _dio.post(
        '$_baseUrl/voting/hosts/$hostId/vote',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      final data = response.data;
      final bool ok = data['success'] == true;
      if (ok) {
        final String msg =
            data['message']?.toString() ?? 'Vote cast successfully!';
        final coinsBalance = data['coins_balance'];

        // Locally update the host vote count and voted status to reflect in real-time
        final index = hosts.indexWhere(
          (h) => (h['id'] as num?)?.toInt() == hostId,
        );
        if (index != -1) {
          final updatedHost = Map<String, dynamic>.from(hosts[index]);
          final currentVoteCount =
              (updatedHost['vote_count'] as num?)?.toInt() ?? 0;
          final currentTotalVotes =
              (updatedHost['total_votes'] as num?)?.toInt() ?? 0;
          updatedHost['vote_count'] = currentVoteCount + 1;
          updatedHost['total_votes'] = currentTotalVotes + 1;
          updatedHost['has_voted'] = true;
          hosts[index] = updatedHost;
        }

        final String full = coinsBalance != null
            ? '$msg Coins balance: $coinsBalance'
            : msg;
        return (true, full);
      } else {
        final String msg =
            data['message']?.toString() ?? 'Vote failed. Please try again.';
        return (false, msg);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return (false, 'Session expired. Please log in again.');
      }
      if (e.response?.statusCode == 422) {
        final body = e.response?.data;
        if (body != null && body is Map) {
          final msg = body['message'];
          if (msg != null) return (false, msg.toString());
        }
        return (false, 'Validation error. Please try again.');
      }
      final body = e.response?.data;
      if (body != null && body is Map) {
        final msg = body['message'];
        if (msg != null) return (false, msg.toString());
      }
      return (false, _parseDioError(e, 'Vote failed. Please try again.'));
    } catch (_) {
      return (false, 'An unexpected error occurred.');
    } finally {
      isLoadingVote = false;
      notifyListeners();
    }
  }

  /// Shares a nominee internally with all followers of the signed-in user.
  Future<(bool, String)> shareNomineeToFollowers(int hostId) async {
    try {
      final token = await _getToken();
      if (token.isEmpty) return (false, 'Please log in to share with followers.');
      final response = await _dio.post(
        '$_baseUrl/voting/hosts/$hostId/share-followers',
        options: Options(headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        }),
      );
      final data = response.data;
      return (
        data['success'] == true,
        data['message']?.toString() ?? 'Unable to share nominee.',
      );
    } on DioException catch (e) {
      final body = e.response?.data;
      if (body is Map && body['message'] != null) {
        return (false, body['message'].toString());
      }
      return (false, _parseDioError(e, 'Unable to share nominee.'));
    } catch (_) {
      return (false, 'Unable to share nominee.');
    }
  }

  /// GET /voting/hosts?contest_id=X sorted by vote count — No auth required
  Future<void> fetchLeaderboard(int contestId) async {
    isLoadingLeaderboard = true;
    errorLeaderboard = '';
    leaderboard = [];
    notifyListeners();

    try {
      final Response response = await _dio.get(
        '$_baseUrl/voting/hosts',
        queryParameters: {'contest_id': contestId},
        options: Options(headers: {'Accept': 'application/json'}),
      );
      final data = response.data;
      if (data['success'] == true) {
        final rawHosts = List<dynamic>.from(data['data'] ?? []);
        // Normalize fields for the leaderboard screen:
        // - total_votes from vote_count / total_votes
        // - image_url from image / image_url
        final List<Map<String, dynamic>> normalized = rawHosts.map((h) {
          final map = Map<String, dynamic>.from(h);
          final votes =
              ((map['vote_count'] ?? map['total_votes']) as num?)?.toInt() ?? 0;
          map['total_votes'] = votes;
          map['vote_count'] = votes;
          map['image_url'] = map['image'] ?? map['image_url'];
          return map;
        }).toList();

        // Sort descending by total_votes
        normalized.sort(
          (a, b) =>
              (b['total_votes'] as int).compareTo(a['total_votes'] as int),
        );

        leaderboard = normalized;
        errorLeaderboard = '';
      } else {
        errorLeaderboard =
            data['message']?.toString() ?? 'Failed to load leaderboard.';
      }
    } on DioException catch (e) {
      errorLeaderboard = _parseDioError(e, 'Failed to load leaderboard.');
    } catch (_) {
      errorLeaderboard = 'An unexpected error occurred.';
    } finally {
      isLoadingLeaderboard = false;
      notifyListeners();
    }
  }

  // ── Internal helpers ──────────────────────────────────────────

  String _parseDioError(DioException e, String fallback) {
    if (kDebugMode) {
      debugPrint('VoteProvider DioError: ${e.type} — ${e.message}');
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Connection timed out. Check your internet.';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'No internet connection.';
    }
    return fallback;
  }

  void clearErrors() {
    errorContests = '';
    errorHosts = '';
    errorLeaderboard = '';
    notifyListeners();
  }

  // ── Compatibility wrappers ────────────────────────────────────

  List<ContestModel> get contestsModels => contests
      .map((item) => ContestModel.fromJson(Map<String, dynamic>.from(item)))
      .toList();

  List<VotingHostModel> get hostsModels => hosts
      .map((item) => VotingHostModel.fromJson(Map<String, dynamic>.from(item)))
      .toList();

  bool get isVoting => isLoadingVote;

  String? get error => errorContests.isNotEmpty
      ? errorContests
      : (errorHosts.isNotEmpty ? errorHosts : null);

  Future<void> fetchContestHosts(int contestId) => fetchHosts(contestId);

  List<VotingCategoryModel> categories = [];
  bool categoriesLoading = true;
  String categoriesError = '';

  void resetCategories() {
    categories = [];
    categoriesLoading = true;
    categoriesError = '';
    notifyListeners();
  }

  Future<void> fetchCategories(int contestId) async {
    categoriesLoading = true;
    categoriesError = '';
    notifyListeners();
    try {
      final token = await _getToken();
      final Response response = await _dio.get(
        '$_baseUrl/voting/categories',
        queryParameters: {'contest_id': contestId},
        options: Options(
          headers: {
            'Accept': 'application/json',
            if (token.isNotEmpty) 'Authorization': 'Bearer $token',
          },
        ),
      );
      final data = response.data;
      if (data['success'] == true) {
        categories = (data['data'] as List)
            .map(
              (e) => VotingCategoryModel.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList();
      } else {
        categoriesError =
            data['message']?.toString() ?? 'Failed to load categories.';
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('fetchCategories error: $e');
      }
      categoriesError = 'Failed to load categories.';
    } finally {
      categoriesLoading = false;
      notifyListeners();
    }
  }

  void updateHostVoteCount(int hostId, int voteCount) {
    final index = hosts.indexWhere((h) => (h['id'] as num?)?.toInt() == hostId);
    if (index != -1) {
      final updatedHost = Map<String, dynamic>.from(hosts[index]);
      updatedHost['vote_count'] = voteCount;
      hosts[index] = updatedHost;
      notifyListeners();
    }
  }
}
