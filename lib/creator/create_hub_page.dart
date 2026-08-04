import 'package:flutter/material.dart';

import '../events/pages/organizer_studio_page.dart';
import '../features/creator_studio/pages/creator_studio_home_page.dart';
import '../features/music/pages/create_album_page.dart';
import '../features/music/pages/upload_music_page.dart';
import '../pages/gallery_image_video.dart';

class CreateHubPage extends StatelessWidget {
  const CreateHubPage({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final actions = <_CreateAction>[
      _CreateAction(
        title: 'Upload music',
        subtitle: 'Release a song with artwork and genre',
        icon: Icons.library_music_rounded,
        color: const Color(0xFFEC4899),
        onTap: () => _open(context, const UploadMusicPage()),
      ),
      _CreateAction(
        title: 'Upload video',
        subtitle: 'Publish a video directly to Videos',
        icon: Icons.video_call_rounded,
        color: const Color(0xFFEF4444),
        onTap: () => _open(context, const GalleryImageVideo(uploadType: 'video')),
      ),
      _CreateAction(
        title: 'Create album or EP',
        subtitle: 'Group tracks into a professional release',
        icon: Icons.album_rounded,
        color: const Color(0xFF8B5CF6),
        onTap: () => _open(context, const CreateAlbumPage()),
      ),
      _CreateAction(
        title: 'Create event',
        subtitle: 'Sell tickets and manage attendees',
        icon: Icons.event_available_rounded,
        color: const Color(0xFFF97316),
        onTap: () => _open(context, const OrganizerStudioPage()),
      ),
      _CreateAction(
        title: 'Create post',
        subtitle: 'Share photos or videos with followers',
        icon: Icons.add_photo_alternate_rounded,
        color: const Color(0xFF10B981),
        onTap: () =>
            _open(context, const GalleryImageVideo(uploadType: 'feed')),
      ),
      _CreateAction(
        title: 'Create reel',
        subtitle: 'Upload a short vertical video',
        icon: Icons.movie_creation_rounded,
        color: const Color(0xFF6366F1),
        onTap: () =>
            _open(context, const GalleryImageVideo(uploadType: 'reel')),
      ),
      _CreateAction(
        title: 'Add story',
        subtitle: 'Share a photo, video, or text story',
        icon: Icons.auto_stories_rounded,
        color: const Color(0xFFD946EF),
        onTap: () =>
            _open(context, const GalleryImageVideo(uploadType: 'story')),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(
        title: const Text(
          'Create on SYF Plus',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            tooltip: 'Creator Studio',
            onPressed: () => _open(context, const CreatorStudioHomePage()),
            icon: const Icon(Icons.dashboard_customize_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF0B87), Color(0xFF7C3AED)],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Publish. Create. Grow.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'One creator hub for publishing, monetization, music, video, events, posts, reels, and stories.',
                  style: TextStyle(color: Colors.white70, height: 1.35),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: actions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.08,
            ),
            itemBuilder: (_, index) => _CreateCard(action: actions[index]),
          ),
        ],
      ),
    );
  }
}

class _CreateAction {
  const _CreateAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}

class _CreateCard extends StatelessWidget {
  const _CreateCard({required this.action});

  final _CreateAction action;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: action.onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFEAE8EE)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: action.color.withAlpha(31),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(action.icon, color: action.color, size: 27),
              ),
              const Spacer(),
              Text(
                action.title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                action.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 11.5,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
