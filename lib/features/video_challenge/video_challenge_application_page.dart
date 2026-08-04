import 'package:flutter/material.dart';

import 'video_challenge_service.dart';

class VideoChallengeApplicationPage extends StatefulWidget {
  const VideoChallengeApplicationPage({
    super.key,
    required this.challengeId,
    required this.challenge,
  });

  final int challengeId;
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
  int? _selectedFeedId;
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
      _videos = await _service.applicationVideos(widget.challengeId);
    } catch (error) {
      _error = VideoChallengeService.errorMessage(error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submit() async {
    if (_selectedFeedId == null ||
        _introduction.text.trim().length < 20 ||
        !_acceptedRules ||
        !_ownsVideo) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complete all required fields and agreements.'),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final response = await _service.applyAsNominee(
        challengeId: widget.challengeId,
        feedId: _selectedFeedId!,
        introduction: _introduction.text.trim(),
        message: _message.text.trim(),
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Application Submitted'),
          content: Text(
            (response['message'] ??
                    'Your application was submitted successfully.')
                .toString(),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context),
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
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Text(
                  widget.challenge['title']?.toString() ?? '',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(widget.challenge['description']?.toString() ?? ''),
                const SizedBox(height: 16),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                if (_videos.isEmpty)
                  const _EmptyApplicationVideosCard()
                else
                  DropdownButtonFormField<int>(
                  value: _selectedFeedId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Select your reel/short',
                    border: OutlineInputBorder(),
                  ),
                  items: _videos.map((video) {
                    final id = int.tryParse('${video['id']}');
                    final description = video['description']?.toString().trim();
                    return DropdownMenuItem<int>(
                      value: id,
                      child: Text(
                        description != null && description.isNotEmpty
                            ? description
                            : 'Video #${video['id']}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (value) =>
                      setState(() => _selectedFeedId = value),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _introduction,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText:
                        'Tell us about yourself and why you want to participate',
                    helperText: 'Minimum 20 characters',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _message,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Additional message (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _acceptedRules,
                  onChanged: (value) =>
                      setState(() => _acceptedRules = value ?? false),
                  title: const Text('I agree to the competition rules'),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _ownsVideo,
                  onChanged: (value) =>
                      setState(() => _ownsVideo = value ?? false),
                  title: const Text(
                    'I confirm the selected video belongs to me',
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _submitting ? null : _submit,
                  icon: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  label: const Text('Submit Application'),
                ),
              ],
            ),
    );
  }
}


class _EmptyApplicationVideosCard extends StatelessWidget {
  const _EmptyApplicationVideosCard();
  @override
  Widget build(BuildContext context) => const Card(
    child: Padding(
      padding: EdgeInsets.all(18),
      child: Column(children: <Widget>[
        Icon(Icons.video_library_outlined, size: 42),
        SizedBox(height: 10),
        Text('No available reels/shorts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        SizedBox(height: 6),
        Text('Post a reel/short first. Deleted, unavailable, normal feed, and long-form videos cannot be selected.', textAlign: TextAlign.center),
      ]),
    ),
  );
}
