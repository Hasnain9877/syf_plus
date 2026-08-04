import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../utils/adhelper.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

import 'video_challenge_service.dart';

bool _flag(dynamic value) => value == true || value == 1 || value == '1';
int _int(dynamic value, [int fallback = 0]) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? fallback;
double _double(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
String _text(dynamic value) => value?.toString() ?? '';

String _nomineeAvatar(Map<String, dynamic> nominee) {
  for (final key in <String>[
    'avatar',
    'profile_image',
    'user_image',
    'image_url',
    'image',
    'profile_img',
  ]) {
    final value = _text(nominee[key]).trim();
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
  }
  return '';
}

String _challengeBanner(Map<String, dynamic> challenge) {
  for (final key in <String>['banner_url', 'banner', 'image_url', 'image', 'cover']) {
    final value = _text(challenge[key]).trim();
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
  }
  return '';
}

class VideoChallengeHomePage extends StatefulWidget {
  const VideoChallengeHomePage({super.key});

  @override
  State<VideoChallengeHomePage> createState() => _VideoChallengeHomePageState();
}

class _VideoChallengeHomePageState extends State<VideoChallengeHomePage> {
  final VideoChallengeService _service = VideoChallengeService();
  final TextEditingController _search = TextEditingController();
  List<Map<String, dynamic>> _challenges = <Map<String, dynamic>>[];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await _service.list(search: _search.text);
      final page = response['data'];
      final rows = page is Map ? page['data'] : null;
      _challenges = (rows is List ? rows : const <dynamic>[])
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (error) {
      _error = VideoChallengeService.errorMessage(error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Video Challenges')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: <Widget>[
            const _PageIntro(title: 'Active Challenges', subtitle: 'Join and show your talent'),
            const SizedBox(height: 14),
            TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _load(),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search challenges',
                suffixIcon: IconButton(
                  onPressed: _load,
                  icon: const Icon(Icons.search),
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
              ),
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 80),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              _ErrorCard(message: _error!, onRetry: _load)
            else if (_challenges.isEmpty)
              const _EmptyCard(
                icon: Icons.emoji_events_outlined,
                text: 'No video challenges are available.',
              )
            else
              ..._challenges.map(
                (challenge) => _ChallengeListCard(
                  challenge: challenge,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => VideoChallengeDetailPage(
                        challengeId: _int(challenge['id']),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class VideoChallengeDetailPage extends StatefulWidget {
  const VideoChallengeDetailPage({
    super.key,
    required this.challengeId,
  });

  final int challengeId;

  @override
  State<VideoChallengeDetailPage> createState() =>
      _VideoChallengeDetailPageState();
}

class _VideoChallengeDetailPageState extends State<VideoChallengeDetailPage> {
  final VideoChallengeService _service = VideoChallengeService();
  final TextEditingController _search = TextEditingController();
  Map<String, dynamic>? _challenge;
  List<Map<String, dynamic>> _nominees = <Map<String, dynamic>>[];
  bool _loading = true;
  String? _error;
  String _phase = 'voting';
  bool _applicationSubmitted = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait<Map<String, dynamic>>(<Future<Map<String, dynamic>>>[
        _service.detail(widget.challengeId, search: _search.text),
        _service.applicationStatus(widget.challengeId),
      ]);
      final response = results[0];
      final statusResponse = results[1];
      final data = response['data'];
      final status = statusResponse['data'];
      if (data is Map) {
        final challenge = data['challenge'];
        if (challenge is Map) {
          _challenge = Map<String, dynamic>.from(challenge);
        }
        final rows = data['nominees'];
        _nominees = (rows is List ? rows : const <dynamic>[])
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
      if (status is Map) {
        final registrationState = Map<String, dynamic>.from(status);
        _challenge = <String, dynamic>{
          ...?_challenge,
          ...registrationState,
        };
        _phase = _text(registrationState['phase']).isEmpty
            ? 'voting'
            : _text(registrationState['phase']);
        _applicationSubmitted =
            _flag(registrationState['application_submitted']);
      }
    } catch (error) {
      _error = VideoChallengeService.errorMessage(error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openApplication() async {
    final challenge = _challenge;
    if (challenge == null) return;
    final submitted = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => VideoChallengeApplicationPage(challenge: challenge),
      ),
    );
    if (submitted == true && mounted) await _load();
  }

  Future<void> _startVote(Map<String, dynamic> nominee) async {
    if (_flag(nominee['has_voted'])) {
      _snack('You have already voted in this challenge.');
      return;
    }

    if (_flag(_challenge?['require_ad'])) {
      final continueToAd = await _showAdCountdown();
      if (!continueToAd || !mounted) return;
      await _showRequiredRewardedAdThenOpen(nominee);
      return;
    }
    await _openVote(nominee);
  }

  Future<bool> _showAdCountdown() async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => const _AdCountdownDialog(),
        ) ??
        false;
  }

  Future<void> _showRequiredRewardedAdThenOpen(
    Map<String, dynamic> nominee,
  ) async {
    final adUnitId = AdHelper.rewardedAdUnitId.trim();
    if (adUnitId.isEmpty || adUnitId == 'null') {
      _snack('The voting advertisement is not available. Please try again.');
      return;
    }

    bool rewardEarned = false;
    final completer = Completer<void>();
    RewardedAd.load(
      adUnitId: adUnitId,
      request: AdHelper.request,
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (_) {
              ad.dispose();
              if (!completer.isCompleted) completer.complete();
            },
            onAdFailedToShowFullScreenContent: (_, __) {
              ad.dispose();
              if (!completer.isCompleted) completer.complete();
            },
          );
          ad.setImmersiveMode(true);
          ad.show(
            onUserEarnedReward: (_, __) {
              rewardEarned = true;
            },
          );
        },
        onAdFailedToLoad: (_) {
          if (!completer.isCompleted) completer.complete();
        },
      ),
    );

    await completer.future;
    if (!mounted) return;
    if (!rewardEarned) {
      _snack('Watch the full advertisement to continue to voting.');
      return;
    }
    await _openVote(nominee);
  }

  Future<void> _openVote(Map<String, dynamic> nominee) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => VideoChallengeVotePage(nominee: nominee),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _share(Map<String, dynamic> nominee) async {
    unawaited(_service.trackShare(_int(nominee['id']), 'system'));
    await SharePlus.instance.share(
      ShareParams(
        text:
            'Vote for ${_text(nominee['name'])} on SYF Plus: ${_text(nominee['share_url'])}',
      ),
    );
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = _text(_challenge?['title']).isEmpty
        ? 'Video Challenge'
        : _text(_challenge?['title']);
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: <Widget>[
          if (_phase != 'registration' && _phase != 'registration_upcoming')
            IconButton(
              tooltip: 'Leaderboard / Results',
              icon: const Icon(Icons.leaderboard_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => VideoChallengeLeaderboardPage(
                    challengeId: widget.challengeId,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
          children: <Widget>[
            if (_challenge != null) _ChallengeHero(challenge: _challenge!, phase: _phase),
            const SizedBox(height: 12),
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 70),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              _ErrorCard(message: _error!, onRetry: _load)
            else if ((_phase == 'registration' ||
                    _phase == 'registration_upcoming') &&
                _challenge != null) ...<Widget>[
              _RegistrationInformationCard(challenge: _challenge!),
              const SizedBox(height: 14),
              if (_applicationSubmitted)
                const _StatusCard(
                  icon: Icons.check_circle_outline,
                  title: 'Application Submitted',
                  message:
                      'The SYF Plus team will contact you only if you are nominated.',
                )
              else if (_phase == 'registration_upcoming')
                const _StatusCard(
                  icon: Icons.schedule_outlined,
                  title: 'Registration Opens Soon',
                  message: 'Please return when nominee registration opens.',
                )
              else if (!_flag(_challenge?['applications_open']))
                const _StatusCard(
                  icon: Icons.lock_clock_outlined,
                  title: 'Registration Closed',
                  message: 'Nominee applications are no longer being accepted.',
                )
              else
                SizedBox(
                  height: 56,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    onPressed: _openApplication,
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('Apply as Nominee', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 12),
                const _InspireStrip(),
            ] else ...<Widget>[
              TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _load(),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Search nominees',
                  suffixIcon: IconButton(onPressed: _load, icon: const Icon(Icons.search)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 12),
              if (_nominees.isEmpty)
                const _EmptyCard(
                  icon: Icons.person_search_outlined,
                  text: 'No matching nominees found.',
                )
              else
                ..._nominees.asMap().entries.map(
                      (entry) => _NomineeCard(
                        rank: entry.key + 1,
                        nominee: entry.value,
                        onVote: () => _startVote(entry.value),
                        onShare: () => _share(entry.value),
                      ),
                    ),
            ],
          ],
        ),
      ),
    );
  }
}

class VideoChallengeApplicationPage extends StatefulWidget {
  const VideoChallengeApplicationPage({super.key, required this.challenge});
  final Map<String, dynamic> challenge;

  @override
  State<VideoChallengeApplicationPage> createState() =>
      _VideoChallengeApplicationPageState();
}

class _VideoChallengeApplicationPageState
    extends State<VideoChallengeApplicationPage> {
  final VideoChallengeService _service = VideoChallengeService();
  final TextEditingController _introduction = TextEditingController();
  final TextEditingController _message = TextEditingController();
  List<Map<String, dynamic>> _videos = <Map<String, dynamic>>[];
  int? _feedId;
  bool _loading = true;
  bool _submitting = false;
  bool _acceptedRules = false;
  bool _ownsVideo = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadVideos();
  }

  @override
  void dispose() {
    _introduction.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _loadVideos() async {
    try {
      _videos = await _service.applicationVideos(_int(widget.challenge['id']));
    } catch (error) {
      _error = VideoChallengeService.errorMessage(error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submit() async {
    if (_feedId == null ||
        _introduction.text.trim().length < 20 ||
        !_acceptedRules ||
        !_ownsVideo) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Select a video, write at least 20 characters, and accept both confirmations.',
          ),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final response = await _service.applyAsNominee(
        challengeId: _int(widget.challenge['id']),
        feedId: _feedId!,
        introduction: _introduction.text.trim(),
        message: _message.text.trim(),
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Application Submitted'),
          content: Text(
            _text(response['message']).isEmpty
                ? 'Your application was submitted successfully. The SYF Plus team will contact you if you are nominated.'
                : _text(response['message']),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(VideoChallengeService.errorMessage(error))),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Apply as Nominee')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          _ChallengeHero(challenge: widget.challenge, phase: 'registration'),
          const SizedBox(height: 12),
          _RegistrationInformationCard(challenge: widget.challenge),
          const SizedBox(height: 16),
          const _ApplicationSteps(),
          const SizedBox(height: 16),
          Text('Your Application', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_error != null)
            _ErrorCard(message: _error!, onRetry: _loadVideos)
          else if (_videos.isEmpty)
            const _EmptyApplicationVideosCard()
          else ...<Widget>[
            DropdownButtonFormField<int>(
              value: _feedId,
              decoration: const InputDecoration(
                labelText: 'Select one of your reels/shorts',
                border: OutlineInputBorder(),
              ),
              items: _videos.map((video) => DropdownMenuItem<int>(
                value: _int(video['id']),
                child: Text(
                  _text(video['description']).isEmpty
                      ? 'Video #${_int(video['id'])}'
                      : _text(video['description']),
                  overflow: TextOverflow.ellipsis,
                ),
              )).toList(),
              onChanged: (value) => setState(() => _feedId = value),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _introduction,
              minLines: 4,
              maxLines: 7,
              decoration: const InputDecoration(
                labelText: 'Tell us about yourself and why you want to compete',
                hintText: 'Minimum 20 characters',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _message,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Additional message (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            CheckboxListTile(
              value: _acceptedRules,
              onChanged: (value) => setState(() => _acceptedRules = value ?? false),
              title: const Text('I agree to the competition rules'),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            CheckboxListTile(
              value: _ownsVideo,
              onChanged: (value) => setState(() => _ownsVideo = value ?? false),
              title: const Text('I confirm that the selected video belongs to me'),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            FilledButton.icon(
              onPressed: _submitting ? null : _submit,
              icon: _submitting
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send),
              label: const Text('Apply as Nominee'),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyApplicationVideosCard extends StatelessWidget {
  const _EmptyApplicationVideosCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: const <Widget>[
            Icon(Icons.video_library_outlined, size: 42),
            SizedBox(height: 10),
            Text('No available reels/shorts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            SizedBox(height: 6),
            Text('Post a reel/short first. Deleted, unavailable, normal feed, and long-form videos cannot be selected.', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _RegistrationInformationCard extends StatelessWidget {
  const _RegistrationInformationCard({required this.challenge});
  final Map<String, dynamic> challenge;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Color(0x10000000), blurRadius: 18, offset: Offset(0, 7)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Nominee Registration', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            _RegistrationSection(title: 'About this competition', text: _text(challenge['description'])),
            _RegistrationSection(title: 'Prizes', text: _text(challenge['prizes'])),
            _RegistrationSection(title: 'Eligibility', text: _text(challenge['eligibility'])),
            _RegistrationSection(title: 'Rules', text: _text(challenge['rules'])),
            _RegistrationSection(
              title: 'Application instructions',
              text: _text(challenge['application_instructions']),
            ),
            _RegistrationDateRow(
              title: 'Registration dates',
              start: _text(challenge['applications_open_at']),
              end: _text(challenge['applications_close_at']),
            ),
            _RegistrationDateRow(
              title: 'Competition dates',
              start: _text(challenge['competition_starts_at']).isEmpty
                  ? _text(challenge['starts_at'])
                  : _text(challenge['competition_starts_at']),
              end: _text(challenge['competition_ends_at']).isEmpty
                  ? _text(challenge['ends_at'])
                  : _text(challenge['competition_ends_at']),
            ),
          ],
        ),
      ),
    );
  }
}

class _RegistrationSection extends StatelessWidget {
  const _RegistrationSection({required this.title, required this.text});
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    if (text.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(text),
        ],
      ),
    );
  }
}

class _RegistrationDateRow extends StatelessWidget {
  const _RegistrationDateRow({
    required this.title,
    required this.start,
    required this.end,
  });

  final String title;
  final String start;
  final String end;

  @override
  Widget build(BuildContext context) {
    if (start.trim().isEmpty && end.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text('${start.isEmpty ? 'Not specified' : start} — ${end.isEmpty ? 'Not specified' : end}'),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.icon, required this.title, required this.message});
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 38),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(message),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class VideoChallengeVotePage extends StatefulWidget {
  const VideoChallengeVotePage({
    super.key,
    required this.nominee,
  });

  final Map<String, dynamic> nominee;

  @override
  State<VideoChallengeVotePage> createState() =>
      _VideoChallengeVotePageState();
}

class _VideoChallengeVotePageState extends State<VideoChallengeVotePage> {
  final VideoChallengeService _service = VideoChallengeService();
  VideoPlayerController? _video;
  bool _loading = true;
  bool _submitting = false;
  bool _nomineeFollowed = false;
  bool _officialFollowed = false;
  int _requiredWatchPercent = 80;
  int _watchedSeconds = 0;
  int _watchedPercent = 0;
  int? _nomineeUserId;
  int? _officialUserId;
  String? _error;
  String? _videoError;
  String _videoUrl = '';

  bool get _followComplete => _nomineeFollowed && _officialFollowed;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    setState(() {
      _loading = true;
      _error = null;
      _videoError = null;
    });

    try {
      final response = await _service.requirements(_int(widget.nominee['id']));
      final data = response['data'];
      if (data is Map) {
        _nomineeFollowed = _flag(data['nominee_followed']);
        _officialFollowed = _flag(data['official_followed']);
        _requiredWatchPercent = _int(data['required_watch_percent'], 80);
        _nomineeUserId = _int(data['nominee_user_id']);
        final official = data['official_user_id'];
        _officialUserId = official == null ? null : _int(official);
        _videoUrl = _text(data['video_url']).trim();
      }
      if (_videoUrl.isEmpty) {
        _videoUrl = _text(widget.nominee['video_url']).trim();
      }
    } catch (error) {
      _error = VideoChallengeService.errorMessage(error);
    }

    if (_videoUrl.isNotEmpty) {
      await _initializeVideo(_videoUrl);
    } else {
      _videoError = 'The assigned video is unavailable.';
    }

    if (mounted) setState(() => _loading = false);
  }

  Future<void> _initializeVideo(String rawUrl) async {
    await _video?.dispose();
    _video = null;
    _videoError = null;
    _watchedSeconds = 0;
    _watchedPercent = 0;

    try {
      final uri = Uri.parse(rawUrl).replace(
        pathSegments: Uri.parse(rawUrl).pathSegments,
      );
      final controller = VideoPlayerController.networkUrl(
        uri,
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
      );
      await controller.initialize();
      controller.addListener(_trackWatch);
      _video = controller;
    } catch (_) {
      _videoError = 'Video could not load. Tap Retry to try again.';
    }
  }

  Future<void> _retryVideo() async {
    if (_videoUrl.isEmpty) {
      await _initialize();
      return;
    }
    setState(() {
      _submitting = true;
      _videoError = null;
    });
    await _initializeVideo(_videoUrl);
    if (mounted) setState(() => _submitting = false);
  }

  void _trackWatch() {
    final video = _video;
    if (video == null || !video.value.isInitialized) return;
    final durationMs = video.value.duration.inMilliseconds;
    _watchedSeconds = video.value.position.inSeconds;
    _watchedPercent = durationMs <= 0
        ? 0
        : ((video.value.position.inMilliseconds / durationMs) * 100)
            .round()
            .clamp(0, 100);
    if (mounted) setState(() {});
  }

  Future<void> _followNominee() async {
    if (_nomineeUserId == null || _nomineeFollowed) return;
    await _follow(_nomineeUserId!);
  }

  Future<void> _followOfficial() async {
    if (_officialUserId == null || _officialFollowed) return;
    if (_officialUserId == _nomineeUserId && _nomineeFollowed) {
      await _initialize();
      return;
    }
    await _follow(_officialUserId!);
  }

  Future<void> _follow(int userId) async {
    setState(() => _submitting = true);
    try {
      await _service.follow(userId);
      await _initialize();
    } catch (error) {
      _snack(VideoChallengeService.errorMessage(error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _castVote() async {
    if (!_followComplete) {
      _snack('Follow the nominee and official SYF Plus account first.');
      return;
    }
    if (_watchedPercent < _requiredWatchPercent) {
      _snack('Watch at least $_requiredWatchPercent% of the assigned video.');
      return;
    }

    setState(() => _submitting = true);
    try {
      await _service.recordWatch(
        nomineeId: _int(widget.nominee['id']),
        watchedSeconds: _watchedSeconds,
        watchedPercent: _watchedPercent,
        sessionKey: DateTime.now().microsecondsSinceEpoch.toString(),
      );
      final response = await _service.vote(_int(widget.nominee['id']));
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Vote recorded'),
          content: Text(
            _text(response['message']).isEmpty
                ? 'Your vote has been recorded successfully.'
                : _text(response['message']),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      _snack(VideoChallengeService.errorMessage(error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _video?.removeListener(_trackWatch);
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Video Challenge Vote')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Vote for ${_text(widget.nominee['name'])}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          _ProfileHeader(nominee: widget.nominee),
          const SizedBox(height: 12),
          if (_error != null) _ErrorCard(message: _error!, onRetry: _initialize),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Step 1: Follow required accounts',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  _RequirementRow(
                    label: 'Follow nominee',
                    complete: _nomineeFollowed,
                    busy: _submitting,
                    onPressed: _followNominee,
                  ),
                  const Divider(),
                  _RequirementRow(
                    label: 'Follow official SYF Plus account',
                    complete: _officialFollowed,
                    busy: _submitting,
                    onPressed: _followOfficial,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Step 2: Watch assigned video',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  if (_video != null && _video!.value.isInitialized) ...<Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: AspectRatio(
                        aspectRatio: _video!.value.aspectRatio,
                        child: VideoPlayer(_video!),
                      ),
                    ),
                    VideoProgressIndicator(
                      _video!,
                      allowScrubbing: true,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    Center(
                      child: IconButton.filledTonal(
                        iconSize: 40,
                        onPressed: () {
                          setState(() {
                            _video!.value.isPlaying
                                ? _video!.pause()
                                : _video!.play();
                          });
                        },
                        icon: Icon(
                          _video!.value.isPlaying
                              ? Icons.pause
                              : Icons.play_arrow,
                        ),
                      ),
                    ),
                  ] else
                    _VideoLoadErrorCard(
                      message: _videoError ?? 'The assigned video is unavailable.',
                      busy: _submitting,
                      onRetry: _retryVideo,
                    ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: (_watchedPercent / 100).clamp(0, 1).toDouble(),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Watched $_watchedPercent% • Required $_requiredWatchPercent%',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _submitting ||
                    !_followComplete ||
                    _watchedPercent < _requiredWatchPercent
                ? null
                : _castVote,
            icon: _submitting
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.how_to_vote_outlined),
            label: const Text('Vote once'),
          ),
          const SizedBox(height: 8),
          const Text(
            'Each account can vote only once in this challenge.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _VideoLoadErrorCard extends StatelessWidget {
  const _VideoLoadErrorCard({
    required this.message,
    required this.busy,
    required this.onRetry,
  });

  final String message;
  final bool busy;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: <Widget>[
          const Icon(Icons.video_library_outlined, size: 40),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: busy ? null : onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class VideoChallengeLeaderboardPage extends StatefulWidget {
  const VideoChallengeLeaderboardPage({
    super.key,
    required this.challengeId,
  });

  final int challengeId;

  @override
  State<VideoChallengeLeaderboardPage> createState() =>
      _VideoChallengeLeaderboardPageState();
}

class _VideoChallengeLeaderboardPageState
    extends State<VideoChallengeLeaderboardPage> {
  final VideoChallengeService _service = VideoChallengeService();
  List<Map<String, dynamic>> _rows = <Map<String, dynamic>>[];
  Map<String, dynamic>? _challenge;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await _service.leaderboard(widget.challengeId);
      final data = response['data'];
      if (data is Map) {
        final challenge = data['challenge'];
        if (challenge is Map) {
          _challenge = Map<String, dynamic>.from(challenge);
        }
        final rows = data['results'];
        _rows = (rows is List ? rows : const <dynamic>[])
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
    } catch (error) {
      _error = VideoChallengeService.errorMessage(error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard / Open Results')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
          children: <Widget>[
            if (_challenge != null) _ChallengeHero(challenge: _challenge!, phase: 'voting'),
            const SizedBox(height: 12),
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 80),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              _ErrorCard(message: _error!, onRetry: _load)
            else if (_rows.isEmpty)
              const _EmptyCard(
                icon: Icons.leaderboard_outlined,
                text: 'No results are available yet.',
              )
            else ...<Widget>[
              _LeaderboardStats(rows: _rows, challenge: _challenge),
              const SizedBox(height: 18),
              _TopThree(rows: _rows.take(3).toList()),
              const SizedBox(height: 12),
              ..._rows.skip(3).map((row) => _ResultTile(row: row)),
              const SizedBox(height: 8),
              const _LeaderboardShareStrip(),
            ],
          ],
        ),
      ),
    );
  }
}


class _AdCountdownDialog extends StatefulWidget {
  const _AdCountdownDialog();

  @override
  State<_AdCountdownDialog> createState() => _AdCountdownDialogState();
}

class _AdCountdownDialogState extends State<_AdCountdownDialog> {
  int _seconds = 3;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_seconds <= 1) {
        timer.cancel();
        Navigator.pop(context, true);
        return;
      }
      setState(() => _seconds--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Advertisement'),
      content: Text(
        'Your ad will open in $_seconds second${_seconds == 1 ? '' : 's'}.',
      ),
    );
  }
}

class _ChallengeHeader extends StatelessWidget {
  const _ChallengeHeader({required this.challenge});

  final Map<String, dynamic> challenge;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (_challengeBanner(challenge).isNotEmpty) ...<Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.network(
                    _challengeBanner(challenge),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      alignment: Alignment.center,
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.emoji_events_outlined, size: 54),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Text(
              _text(challenge['title']),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (_text(challenge['description']).isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text(_text(challenge['description'])),
            ],
            if (_text(challenge['rules']).isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text('Challenge rules'),
                children: <Widget>[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(_text(challenge['rules'])),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NomineeCard extends StatelessWidget {
  const _NomineeCard({required this.rank, required this.nominee, required this.onVote, required this.onShare});
  final int rank;
  final Map<String, dynamic> nominee;
  final VoidCallback onVote;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final voted = _flag(nominee['has_voted']);
    final purple = const Color(0xFF6C2BD9);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEADFFF)),
        boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 18, offset: Offset(0, 7))],
      ),
      child: Column(children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Stack(clipBehavior: Clip.none, children: <Widget>[
            _Avatar(url: _nomineeAvatar(nominee), radius: 38),
            Positioned(right: -4, bottom: -4, child: CircleAvatar(radius: 14, backgroundColor: purple, child: Text('$rank', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)))),
          ]),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text(_text(nominee['name']), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(_username(nominee['username']), style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 14),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: <Widget>[
              _MiniStat(icon: Icons.visibility_outlined, value: '${_int(nominee['verified_views'])}', label: 'Views'),
              _MiniStat(icon: Icons.group_outlined, value: '${_int(nominee['followers_gained'])}', label: 'Followers'),
              _MiniStat(icon: Icons.favorite_border, value: '${_int(nominee['votes'])}', label: 'Votes'),
              _MiniStat(icon: Icons.star_border, value: _double(nominee['score']).toStringAsFixed(2), label: 'Score'),
            ]),
          ])),
        ]),
        const SizedBox(height: 16),
        Row(children: <Widget>[
          Expanded(child: OutlinedButton.icon(style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), onPressed: onShare, icon: const Icon(Icons.share_outlined), label: const Text('Share'))),
          const SizedBox(width: 12),
          Expanded(child: FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: purple, minimumSize: const Size.fromHeight(48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), onPressed: voted ? null : onVote, icon: Icon(voted ? Icons.check : Icons.how_to_vote_outlined), label: Text(voted ? 'Voted' : 'Vote'))),
        ]),
      ]),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.nominee});

  final Map<String, dynamic> nominee;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            _Avatar(url: _nomineeAvatar(nominee), radius: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    _text(nominee['name']),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(_username(nominee['username'])),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequirementRow extends StatelessWidget {
  const _RequirementRow({
    required this.label,
    required this.complete,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final bool complete;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(
          complete ? Icons.check_circle : Icons.radio_button_unchecked,
          color: complete ? Colors.green : null,
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(label)),
        if (!complete)
          FilledButton.tonal(
            onPressed: busy ? null : onPressed,
            child: const Text('Follow'),
          ),
      ],
    );
  }
}

class _TopThree extends StatelessWidget {
  const _TopThree({required this.rows});
  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    final ordered = <Map<String, dynamic>>[];
    if (rows.length > 1) ordered.add(rows[1]);
    ordered.add(rows[0]);
    if (rows.length > 2) ordered.add(rows[2]);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      const Text('Top 3 Leaders', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      const SizedBox(height: 14),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: ordered.map((row) {
        final rank = _int(row['rank']);
        return Expanded(child: _PodiumCard(row: row, rank: rank, elevated: rank == 1));
      }).toList()),
    ]);
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.row});
  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 14, offset: Offset(0, 5))]),
      child: Row(children: <Widget>[
        SizedBox(width: 30, child: Text('${_int(row['rank'])}', style: const TextStyle(color: Color(0xFF6C2BD9), fontWeight: FontWeight.w900, fontSize: 17))),
        _Avatar(url: _nomineeAvatar(row), radius: 24),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(_text(row['name']), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          Text(_username(row['username']), style: TextStyle(color: Colors.grey.shade600)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
          const Text('Votes', style: TextStyle(fontSize: 12, color: Colors.grey)),
          Text('${_int(row['votes'])}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF6C2BD9), fontSize: 18)),
        ]),
      ]),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, required this.radius});

  final String url;
  final double radius;

  @override
  Widget build(BuildContext context) {
    if (url.trim().isEmpty) {
      return CircleAvatar(
        radius: radius,
        child: const Icon(Icons.person_outline),
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: ClipOval(
        child: CachedNetworkImage(
          imageUrl: url,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          fadeInDuration: const Duration(milliseconds: 180),
          placeholder: (_, __) => SizedBox.square(
            dimension: radius * 2,
            child: const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
          errorWidget: (_, __, ___) => SizedBox.square(
            dimension: radius * 2,
            child: const Icon(Icons.person_outline),
          ),
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: <Widget>[
            const Icon(Icons.error_outline, size: 38),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 10),
            OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: <Widget>[
            Icon(icon, size: 42),
            const SizedBox(height: 8),
            Text(text, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}


class _PageIntro extends StatelessWidget {
  const _PageIntro({required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
    Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
    const SizedBox(height: 4),
    Text(subtitle, style: TextStyle(color: Colors.grey.shade600)),
    const SizedBox(height: 8),
    Container(width: 32, height: 3, decoration: BoxDecoration(color: const Color(0xFFFFB400), borderRadius: BorderRadius.circular(4))),
  ]);
}

class _ChallengeListCard extends StatelessWidget {
  const _ChallengeListCard({required this.challenge, required this.onTap});
  final Map<String, dynamic> challenge;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 20, offset: Offset(0, 8))]),
    clipBehavior: Clip.antiAlias,
    child: InkWell(onTap: onTap, child: Column(children: <Widget>[
      _PurpleHeroContent(challenge: challenge, compact: true),
      Padding(padding: const EdgeInsets.all(16), child: Column(children: <Widget>[
        Row(children: <Widget>[
          const Icon(Icons.people_alt_outlined, color: Color(0xFF6C2BD9)), const SizedBox(width: 6), Text('${_int(challenge['nominees_count'])} Nominees'),
          const Spacer(), const Icon(Icons.calendar_month_outlined, color: Color(0xFF6C2BD9)), const SizedBox(width: 6), Expanded(child: Text(_dateRange(challenge), textAlign: TextAlign.end, overflow: TextOverflow.ellipsis)),
        ]),
        const SizedBox(height: 12),
        Row(children: <Widget>[Expanded(child: Text(_text(challenge['description']).isEmpty ? 'Show your creativity and stand a chance to win amazing prizes!' : _text(challenge['description']), maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey.shade700))), const SizedBox(width: 10), const CircleAvatar(backgroundColor: Color(0xFF6C2BD9), child: Icon(Icons.chevron_right, color: Colors.white))]),
      ])),
    ])),
  );
}

class _ChallengeHero extends StatelessWidget {
  const _ChallengeHero({required this.challenge, required this.phase});
  final Map<String, dynamic> challenge;
  final String phase;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 20, offset: Offset(0, 8))]),
    clipBehavior: Clip.antiAlias,
    child: Column(children: <Widget>[
      _PurpleHeroContent(challenge: challenge, compact: false, phase: phase),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), child: Row(children: <Widget>[
        Expanded(child: _DateCell(label: 'Start Date', value: _prettyDate(_text(challenge['starts_at'])))),
        Container(width: 1, height: 42, color: Colors.grey.shade200),
        Expanded(child: _DateCell(label: 'End Date', value: _prettyDate(_text(challenge['ends_at'])))),
      ])),
      if (_text(challenge['rules']).isNotEmpty) ExpansionTile(tilePadding: const EdgeInsets.symmetric(horizontal: 16), title: const Text('Challenge rules', style: TextStyle(fontWeight: FontWeight.w700)), childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: <Widget>[Align(alignment: Alignment.centerLeft, child: Text(_text(challenge['rules'])))]),
    ]),
  );
}

class _PurpleHeroContent extends StatelessWidget {
  const _PurpleHeroContent({required this.challenge, required this.compact, this.phase = 'voting'});
  final Map<String, dynamic> challenge;
  final bool compact;
  final String phase;
  @override
  Widget build(BuildContext context) => Container(
    height: compact ? 190 : 235,
    padding: const EdgeInsets.all(22),
    decoration: const BoxDecoration(gradient: LinearGradient(colors: <Color>[Color(0xFF16084B), Color(0xFF3D167D), Color(0xFF17084A)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
    child: Stack(children: <Widget>[
      Positioned(right: -8, bottom: compact ? -12 : 0, child: Icon(Icons.emoji_events, size: compact ? 130 : 155, color: const Color(0xFFFFB400))),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6), decoration: BoxDecoration(color: phase == 'registration' ? const Color(0xFF7B2CF5) : const Color(0xFFFFB400), borderRadius: BorderRadius.circular(9)), child: Text(phase == 'registration' ? 'REGISTRATION OPEN' : 'VOTING LIVE', style: TextStyle(color: phase == 'registration' ? Colors.white : Colors.black, fontWeight: FontWeight.w900, fontSize: 12))),
        const Spacer(),
        SizedBox(width: 230, child: Text(_text(challenge['title']).toUpperCase(), style: TextStyle(color: Colors.white, fontSize: compact ? 22 : 25, fontWeight: FontWeight.w900))),
        const SizedBox(height: 7),
        SizedBox(width: 230, child: Text(_text(challenge['description']).toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600))),
      ]),
    ]),
  );
}

class _DateCell extends StatelessWidget {
  const _DateCell({required this.label, required this.value});
  final String label; final String value;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Row(children: <Widget>[const Icon(Icons.calendar_month_outlined, color: Color(0xFF6C2BD9)), const SizedBox(width: 8), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)), const SizedBox(height: 2), Text(value, style: const TextStyle(fontWeight: FontWeight.w700), maxLines: 2)]))]));
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.icon, required this.value, required this.label});
  final IconData icon; final String value; final String label;
  @override
  Widget build(BuildContext context) => Column(children: <Widget>[Row(children: <Widget>[Icon(icon, size: 18, color: const Color(0xFF5F5A70)), const SizedBox(width: 4), Text(value, style: const TextStyle(fontWeight: FontWeight.w700))]), const SizedBox(height: 2), Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey))]);
}

class _ApplicationSteps extends StatelessWidget {
  const _ApplicationSteps();
  @override
  Widget build(BuildContext context) {
    const labels = <String>['About', 'Requirements', 'Your Reels', 'Review', 'Submit'];
    const icons = <IconData>[Icons.info_outline, Icons.format_list_bulleted, Icons.video_library_outlined, Icons.description_outlined, Icons.check];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Color(0x0D000000), blurRadius: 15),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List<Widget>.generate(
          labels.length,
          (i) => Expanded(
            child: Column(
              children: <Widget>[
                CircleAvatar(
                  radius: 18,
                  backgroundColor: i == 0
                      ? const Color(0xFF6C2BD9)
                      : const Color(0xFFF2EDF8),
                  child: Icon(
                    icons[i],
                    size: 18,
                    color: i == 0 ? Colors.white : Colors.grey,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  labels[i],
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 10,
                    color: i == 0 ? const Color(0xFF6C2BD9) : Colors.grey,
                    fontWeight: i == 0 ? FontWeight.w700 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InspireStrip extends StatelessWidget {
  const _InspireStrip();
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), decoration: BoxDecoration(color: const Color(0xFFFFF7E6), borderRadius: BorderRadius.circular(14)), child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[Icon(Icons.emoji_events_outlined, color: Color(0xFFFFA800)), SizedBox(width: 8), Text('Prove your talent. Inspire the world.', style: TextStyle(fontWeight: FontWeight.w600))]));
}

class _LeaderboardStats extends StatelessWidget {
  const _LeaderboardStats({required this.rows, required this.challenge});
  final List<Map<String, dynamic>> rows; final Map<String, dynamic>? challenge;
  @override
  Widget build(BuildContext context) {
    final totalVotes = rows.fold<int>(0, (sum, row) => sum + _int(row['votes']));
    return Container(padding: const EdgeInsets.symmetric(vertical: 16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 14)]), child: Row(children: <Widget>[
      Expanded(child: _StatCell(icon: Icons.groups_outlined, label: 'Total Nominees', value: '${rows.length}')),
      Expanded(child: _StatCell(icon: Icons.favorite, label: 'Total Votes', value: _compactNumber(totalVotes))),
      Expanded(child: _StatCell(icon: Icons.schedule, label: 'Voting ends', value: _prettyDate(_text(challenge?['ends_at'])))),
    ]));
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.icon, required this.label, required this.value});
  final IconData icon; final String label; final String value;
  @override
  Widget build(BuildContext context) => Column(children: <Widget>[CircleAvatar(backgroundColor: const Color(0xFFF1E8FF), child: Icon(icon, color: const Color(0xFF6C2BD9))), const SizedBox(height: 7), Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)), const SizedBox(height: 3), Text(value, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF5D23C6), fontWeight: FontWeight.w900, fontSize: 15))]);
}

class _PodiumCard extends StatelessWidget {
  const _PodiumCard({required this.row, required this.rank, required this.elevated});
  final Map<String, dynamic> row; final int rank; final bool elevated;
  @override
  Widget build(BuildContext context) {
    final medal = rank == 1 ? const Color(0xFFFFB400) : rank == 2 ? const Color(0xFFB9BDC7) : const Color(0xFFC98B62);
    return Padding(padding: EdgeInsets.only(top: elevated ? 0 : 34, left: 4, right: 4), child: Container(padding: const EdgeInsets.fromLTRB(8, 14, 8, 0), decoration: BoxDecoration(color: Colors.white, borderRadius: const BorderRadius.vertical(top: Radius.circular(20)), border: Border.all(color: medal.withOpacity(.55))), child: Column(children: <Widget>[
      CircleAvatar(radius: 16, backgroundColor: medal, child: Text('$rank', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
      const SizedBox(height: 7), _Avatar(url: _nomineeAvatar(row), radius: elevated ? 42 : 36), const SizedBox(height: 8),
      Text(_text(row['name']), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
      Text(_username(row['username']), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Colors.grey)), const SizedBox(height: 9),
      Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(color: const Color(0xFFF2EAFE), borderRadius: BorderRadius.circular(10)), child: Column(children: <Widget>[const Text('Votes', style: TextStyle(fontSize: 11)), Text(_compactNumber(_int(row['votes'])), style: const TextStyle(color: Color(0xFF4F179C), fontWeight: FontWeight.w900, fontSize: 19))])),
      const SizedBox(height: 10), Container(height: elevated ? 42 : 28, decoration: BoxDecoration(color: medal, borderRadius: const BorderRadius.vertical(top: Radius.circular(8))))
    ])));
  }
}

class _LeaderboardShareStrip extends StatelessWidget {
  const _LeaderboardShareStrip();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color: const Color(0xFFF2EAFE),
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Row(children: <Widget>[
      Icon(Icons.workspace_premium_outlined, color: Color(0xFF6C2BD9)),
      SizedBox(width: 10),
      Expanded(child: Text('Keep sharing and voting for your favorite nominee!', style: TextStyle(fontWeight: FontWeight.w600))),
      Icon(Icons.share_outlined, color: Color(0xFF6C2BD9)),
    ]),
  );
}

String _prettyDate(String raw) {
  final dt = DateTime.tryParse(raw)?.toLocal();
  if (dt == null) return raw.isEmpty ? 'Not specified' : raw;
  const months = <String>['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  final h = dt.hour == 0 ? 12 : dt.hour > 12 ? dt.hour - 12 : dt.hour;
  final m = dt.minute.toString().padLeft(2, '0');
  return '${months[dt.month - 1]} ${dt.day}, ${dt.year} $h:$m ${dt.hour >= 12 ? 'PM' : 'AM'}';
}
String _dateRange(Map<String, dynamic> c) => '${_prettyDate(_text(c['starts_at'])).split(' ').take(3).join(' ')} — ${_prettyDate(_text(c['ends_at'])).split(' ').take(3).join(' ')}';
String _compactNumber(int n) => n >= 1000000 ? '${(n / 1000000).toStringAsFixed(1)}M' : n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}K' : '$n';

String _username(dynamic value) {
  final text = _text(value).trim();
  if (text.isEmpty) return '';
  return text.startsWith('@') ? text : '@$text';
}
