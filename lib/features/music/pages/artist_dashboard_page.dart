import 'package:flutter/material.dart';

import '../services/music_api_service.dart';
import 'create_album_page.dart';
import 'my_songs_page.dart';
import 'upload_music_page.dart';

class ArtistDashboardPage extends StatefulWidget {
  const ArtistDashboardPage({super.key});
  @override
  State<ArtistDashboardPage> createState() => _ArtistDashboardPageState();
}

class _ArtistDashboardPageState extends State<ArtistDashboardPage> {
  static const _purple = Color(0xFF7C4DFF);
  late Future<Map<String, dynamic>> _future;
  @override
  void initState() { super.initState(); _reload(); }
  void _reload() => _future = MusicApiService().artistDashboard();

  String _number(dynamic value) {
    final n = num.tryParse('$value') ?? 0;
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toStringAsFixed(n % 1 == 0 ? 0 : 1);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF08080B),
    body: SafeArea(
      child: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _purple));
          }
          if (snapshot.hasError) {
            return _ErrorState(onRetry: () => setState(_reload));
          }
          final data = snapshot.data ?? const <String, dynamic>{};
          final artist = data['artist'] is Map ? Map<String, dynamic>.from(data['artist']) : const <String, dynamic>{};
          final recent = data['recent_tracks'] is List ? data['recent_tracks'] as List : const [];
          return RefreshIndicator(
            color: _purple,
            onRefresh: () async { setState(_reload); await _future; },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  pinned: true,
                  backgroundColor: const Color(0xFF08080B),
                  foregroundColor: Colors.white,
                  title: const Text('Artist Studio', style: TextStyle(fontWeight: FontWeight.w800)),
                  actions: [IconButton(onPressed: () => setState(_reload), icon: const Icon(Icons.refresh_rounded))],
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
                  sliver: SliverList(delegate: SliverChildListDelegate([
                    _ArtistHero(name: '${artist['stage_name'] ?? 'Your music'}', artist: artist),
                    const SizedBox(height: 22),
                    const _SectionTitle(title: 'Performance', subtitle: 'Your music at a glance'),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.55,
                      children: [
                        _MetricCard(label: 'Total streams', value: _number(data['streams']), icon: Icons.play_circle_fill_rounded),
                        _MetricCard(label: 'Monthly streams', value: _number(data['monthly_streams']), icon: Icons.calendar_month_rounded),
                        _MetricCard(label: 'Listeners', value: _number(data['monthly_listeners']), icon: Icons.headphones_rounded),
                        _MetricCard(label: 'Followers', value: _number(data['followers']), icon: Icons.people_alt_rounded),
                        _MetricCard(label: 'Songs', value: _number(data['songs']), icon: Icons.library_music_rounded),
                        _MetricCard(label: 'Albums', value: _number(data['albums']), icon: Icons.album_rounded),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _EarningsCard(value: data['earnings'] ?? 0),
                    const SizedBox(height: 22),
                    const _SectionTitle(title: 'Create & manage', subtitle: 'Release and organize your catalogue'),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: _ActionButton(icon: Icons.cloud_upload_rounded, label: 'Upload music', filled: true, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadMusicPage())))),
                      const SizedBox(width: 12),
                      Expanded(child: _ActionButton(icon: Icons.queue_music_rounded, label: 'My songs', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MySongsPage())))),
                    ]),
                    const SizedBox(height: 12),
                    _ActionButton(icon: Icons.album_outlined, label: 'Create album, EP or single', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateAlbumPage()))),
                    const SizedBox(height: 26),
                    const _SectionTitle(title: 'Recent uploads', subtitle: 'Latest additions to your catalogue'),
                    const SizedBox(height: 12),
                    if (recent.isEmpty) const _EmptyUploads() else ...recent.whereType<Map>().map((item) => _RecentTrack(item: Map<String, dynamic>.from(item))),
                  ])),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

class _ArtistHero extends StatelessWidget {
  const _ArtistHero({required this.name, required this.artist});
  final String name; final Map<String, dynamic> artist;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF6D3BFF), Color(0xFFB14DFF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(28),
      boxShadow: const [BoxShadow(color: Color(0x557C4DFF), blurRadius: 24, offset: Offset(0, 12))],
    ),
    child: Row(children: [
      CircleAvatar(radius: 34, backgroundColor: Colors.white24, child: Text(name.isEmpty ? 'A' : name[0].toUpperCase(), style: const TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.w900))),
      const SizedBox(width: 15),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('WELCOME BACK', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
        const SizedBox(height: 5),
        Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 7),
        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.white.withOpacity(.16), borderRadius: BorderRadius.circular(20)), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.verified_rounded, size: 15, color: Colors.white), SizedBox(width: 5), Text('Approved artist', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700))])),
      ])),
      const Icon(Icons.insights_rounded, color: Colors.white, size: 32),
    ]),
  );
}

class _SectionTitle extends StatelessWidget { const _SectionTitle({required this.title, required this.subtitle}); final String title, subtitle; @override Widget build(BuildContext context)=>Column(crossAxisAlignment: CrossAxisAlignment.start, children:[Text(title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 13))]); }
class _MetricCard extends StatelessWidget { const _MetricCard({required this.label, required this.value, required this.icon}); final String label,value; final IconData icon; @override Widget build(BuildContext context)=>Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: const Color(0xFF15151B), borderRadius: BorderRadius.circular(21), border: Border.all(color: Colors.white.withOpacity(.06))), child: Row(children:[Container(width:42,height:42,decoration:BoxDecoration(color:const Color(0xFF7C4DFF).withOpacity(.18),borderRadius:BorderRadius.circular(14)),child:Icon(icon,color:const Color(0xFFA986FF))),const SizedBox(width:11),Expanded(child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value,style:const TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.w900)),Text(label,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white54,fontSize:11))]))])); }
class _EarningsCard extends StatelessWidget { const _EarningsCard({required this.value}); final dynamic value; @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:const Color(0xFF15151B),borderRadius:BorderRadius.circular(24),border:Border.all(color:const Color(0xFF7C4DFF).withOpacity(.35))),child:Row(children:[Container(width:54,height:54,decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF7C4DFF),Color(0xFFB14DFF)]),borderRadius:BorderRadius.circular(18)),child:const Icon(Icons.account_balance_wallet_rounded,color:Colors.white,size:28)),const SizedBox(width:15),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Estimated earnings',style:TextStyle(color:Colors.white54,fontWeight:FontWeight.w600)),const SizedBox(height:3),Text('\$$value',style:const TextStyle(color:Colors.white,fontSize:28,fontWeight:FontWeight.w900)),const Text('Updated from your streaming activity',style:TextStyle(color:Colors.white38,fontSize:11))])),const Icon(Icons.chevron_right_rounded,color:Colors.white38)])); }
class _ActionButton extends StatelessWidget { const _ActionButton({required this.icon,required this.label,required this.onTap,this.filled=false}); final IconData icon; final String label; final VoidCallback onTap; final bool filled; @override Widget build(BuildContext context)=>Material(color:filled?const Color(0xFF7C4DFF):const Color(0xFF15151B),borderRadius:BorderRadius.circular(18),child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(18),child:Container(padding:const EdgeInsets.symmetric(horizontal:16,vertical:16),decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),border:filled?null:Border.all(color:Colors.white12)),child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,color:Colors.white,size:20),const SizedBox(width:9),Flexible(child:Text(label,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800))) ])))); }
class _RecentTrack extends StatelessWidget { const _RecentTrack({required this.item}); final Map<String,dynamic> item; @override Widget build(BuildContext context)=>Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:const Color(0xFF15151B),borderRadius:BorderRadius.circular(18)),child:Row(children:[Container(width:52,height:52,decoration:BoxDecoration(color:Colors.white10,borderRadius:BorderRadius.circular(14)),child:const Icon(Icons.music_note_rounded,color:Color(0xFFA986FF))),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${item['title']??'Untitled'}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800)),const SizedBox(height:5),Text('${item['streams']??0} streams  •  ${item['status']??'Processing'}',style:const TextStyle(color:Colors.white54,fontSize:12))])),const Icon(Icons.more_vert_rounded,color:Colors.white38)])); }
class _EmptyUploads extends StatelessWidget { const _EmptyUploads(); @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(color:const Color(0xFF15151B),borderRadius:BorderRadius.circular(22),border:Border.all(color:Colors.white10)),child:const Column(children:[Icon(Icons.library_music_outlined,color:Colors.white38,size:40),SizedBox(height:10),Text('No music uploaded yet',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w800)),SizedBox(height:5),Text('Your latest releases will appear here.',style:TextStyle(color:Colors.white54))])); }
class _ErrorState extends StatelessWidget { const _ErrorState({required this.onRetry}); final VoidCallback onRetry; @override Widget build(BuildContext context)=>Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.lock_person_outlined,color:Colors.white38,size:54),const SizedBox(height:14),const Text('Artist Studio unavailable',style:TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w900)),const SizedBox(height:8),const Text('Artist dashboard becomes available after admin approval.',textAlign:TextAlign.center,style:TextStyle(color:Colors.white54)),const SizedBox(height:18),FilledButton.icon(onPressed:onRetry,icon:const Icon(Icons.refresh),label:const Text('Try again'))]))); }
