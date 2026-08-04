import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../utils/constant.dart';
import '../../../core/network/api_client.dart';

class ArtistApplicationPage extends StatefulWidget {
  const ArtistApplicationPage({super.key});

  @override
  State<ArtistApplicationPage> createState() => _ArtistApplicationPageState();
}

class _ArtistApplicationPageState extends State<ArtistApplicationPage> {
  final _formKey = GlobalKey<FormState>();
  final _stageName = TextEditingController();
  final _bio = TextEditingController();
  final _website = TextEditingController();
  final _instagram = TextEditingController();
  final _youtube = TextEditingController();
  final _tiktok = TextEditingController();
  final _note = TextEditingController();
  final Dio _dio = ApiClient.instance.dio;

  List<Map<String, dynamic>> _genres = [];
  int? _genreId;
  bool _terms = false;
  bool _loading = true;
  bool _saving = false;
  Map<String, dynamic>? _status;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String get _base => Constant.baseurl;

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final userId = Constant.userID;
      if (userId == null || userId.toString().isEmpty) {
        throw Exception('Please sign in before applying.');
      }
      final responses = await Future.wait([
        _dio.get('${_base}music/artist/genres'),
        _dio.post(
          '${_base}music/artist/status',
          data: FormData.fromMap({'user_id': userId}),
        ),
      ]);
      final genreData = responses[0].data['data'];
      final statusData = responses[1].data['data'];
      setState(() {
        _genres = (genreData is List)
            ? genreData.map((e) => Map<String, dynamic>.from(e)).toList()
            : [];
        _status = statusData is Map
            ? Map<String, dynamic>.from(statusData)
            : null;
        if (_status?['has_applied'] == true) {
          _stageName.text = (_status?['stage_name'] ?? '').toString();
          _bio.text = (_status?['bio'] ?? '').toString();
          final genre = _status?['genre'];
          if (genre is Map) _genreId = int.tryParse('${genre['id']}');
          _website.text = (_status?['website_url'] ?? '').toString();
          _instagram.text = (_status?['instagram_url'] ?? '').toString();
          _youtube.text = (_status?['youtube_url'] ?? '').toString();
          _tiktok.text = (_status?['tiktok_url'] ?? '').toString();
          _note.text = (_status?['application_note'] ?? '').toString();
        }
      });
    } on DioException catch (e) {
      setState(
        () => _error =
            (e.response?.data is Map ? e.response?.data['message'] : null)
                ?.toString() ??
            e.message,
      );
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_terms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Accept the artist terms to continue.')),
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final response = await _dio.post(
        '${_base}music/artist/apply',
        data: FormData.fromMap({
          'user_id': Constant.userID,
          'stage_name': _stageName.text.trim(),
          'bio': _bio.text.trim(),
          'genre_id': _genreId,
          'website_url': _website.text.trim().isEmpty
              ? null
              : _website.text.trim(),
          'instagram_url': _instagram.text.trim().isEmpty
              ? null
              : _instagram.text.trim(),
          'youtube_url': _youtube.text.trim().isEmpty
              ? null
              : _youtube.text.trim(),
          'tiktok_url': _tiktok.text.trim().isEmpty
              ? null
              : _tiktok.text.trim(),
          'application_note': _note.text.trim().isEmpty
              ? null
              : _note.text.trim(),
          'accept_terms': 1,
        }),
      );
      setState(
        () => _status = Map<String, dynamic>.from(response.data['data']),
      );
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.data['message']?.toString() ?? 'Application submitted.',
            ),
          ),
        );
    } on DioException catch (e) {
      final data = e.response?.data;
      setState(
        () => _error = data is Map
            ? (data['message'] ?? data['errors']?.toString()).toString()
            : (e.message ?? 'Submission failed'),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'suspended':
        return Colors.deepOrange;
      default:
        return Colors.amber.shade800;
    }
  }

  bool get _hasApplied => _status?['has_applied'] == true;
  bool get _canEdit {
    final status = (_status?['application_status'] ?? '').toString().toLowerCase();
    return !_hasApplied || status == 'rejected' || status == 'changes_required';
  }

  String _statusMessage(String status) {
    switch (status) {
      case 'approved': return 'Your artist profile is approved. You can now open Artist Studio and publish music.';
      case 'rejected': return 'The review team needs you to update your application before it can be approved.';
      case 'changes_required': return 'Changes were requested. Update the application and submit it again.';
      case 'suspended': return 'Your artist access is currently suspended. Please contact support.';
      default: return 'Your application has been received and is waiting for the review team.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = (_status?['application_status'] ?? 'not_applied').toString().toLowerCase();
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F6FC),
        surfaceTintColor: Colors.transparent,
        title: Text(_hasApplied && !_canEdit ? 'Application progress' : 'Become an artist', style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF7448D8)))
          : RefreshIndicator(
              color: const Color(0xFF7448D8),
              onRefresh: _load,
              child: _hasApplied && !_canEdit
                  ? _StatusOnlyView(status: status, data: _status ?? const {}, message: _statusMessage(status), color: _statusColor(status), onRefresh: _load)
                  : ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 34),
                      children: [
                        const _ApplicationHero(),
                        const SizedBox(height: 20),
                        if (_error != null) _ErrorBanner(message: _error!),
                        if (_hasApplied) ...[
                          _ChangesBanner(status: status, message: _statusMessage(status), note: (_status?['rejection_reason'] ?? '').toString(), color: _statusColor(status)),
                          const SizedBox(height: 16),
                        ],
                        Form(
                          key: _formKey,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const _FormSectionTitle(icon: Icons.person_rounded, title: 'Artist identity', subtitle: 'Tell listeners how you should appear on SYF Plus.'),
                            const SizedBox(height: 12),
                            _field(controller: _stageName, label: 'Stage name', icon: Icons.badge_outlined, validator: (v) => (v == null || v.trim().isEmpty) ? 'Stage name is required' : null),
                            const SizedBox(height: 12),
                            _field(controller: _bio, label: 'Artist biography', icon: Icons.edit_note_rounded, minLines: 4, maxLines: 7, validator: (v) => (v == null || v.trim().length < 20) ? 'Write at least 20 characters' : null),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<int>(
                              value: _genreId,
                              decoration: _decoration('Primary genre', Icons.graphic_eq_rounded),
                              items: _genres.map((g) => DropdownMenuItem<int>(value: int.tryParse('${g['id']}'), child: Text('${g['name']}'))).toList(),
                              onChanged: (v) => setState(() => _genreId = v),
                              validator: (v) => v == null ? 'Select a genre' : null,
                            ),
                            const SizedBox(height: 22),
                            const _FormSectionTitle(icon: Icons.public_rounded, title: 'Online presence', subtitle: 'Optional links help the review team confirm your artist identity.'),
                            const SizedBox(height: 12),
                            _field(controller: _website, label: 'Website (optional)', icon: Icons.language_rounded, keyboardType: TextInputType.url),
                            const SizedBox(height: 12),
                            _field(controller: _instagram, label: 'Instagram URL (optional)', icon: Icons.camera_alt_outlined, keyboardType: TextInputType.url),
                            const SizedBox(height: 12),
                            _field(controller: _youtube, label: 'YouTube URL (optional)', icon: Icons.smart_display_outlined, keyboardType: TextInputType.url),
                            const SizedBox(height: 12),
                            _field(controller: _tiktok, label: 'TikTok URL (optional)', icon: Icons.music_note_rounded, keyboardType: TextInputType.url),
                            const SizedBox(height: 22),
                            const _FormSectionTitle(icon: Icons.fact_check_outlined, title: 'Final review', subtitle: 'Add any information that may help us review your application.'),
                            const SizedBox(height: 12),
                            _field(controller: _note, label: 'Note to the review team (optional)', icon: Icons.chat_bubble_outline_rounded, minLines: 3, maxLines: 5),
                            const SizedBox(height: 12),
                            Container(
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE6E0EF))),
                              child: CheckboxListTile(
                                value: _terms,
                                activeColor: const Color(0xFF7448D8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                onChanged: (v) => setState(() => _terms = v ?? false),
                                title: const Text('I own or have permission to publish my music.', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                subtitle: const Text('You are responsible for all music and artwork submitted to SYF Plus.', style: TextStyle(fontSize: 12)),
                              ),
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(backgroundColor: const Color(0xFF7448D8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                                onPressed: _saving ? null : _submit,
                                icon: _saving ? const SizedBox(width: 19, height: 19, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.send_rounded),
                                label: Text(_hasApplied ? 'Resubmit application' : 'Submit application', style: const TextStyle(fontWeight: FontWeight.w800)),
                              ),
                            ),
                          ]),
                        ),
                      ],
                    ),
            ),
    );
  }

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: const Color(0xFF7448D8)),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: Color(0xFFE6E0EF))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: Color(0xFFE6E0EF))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: Color(0xFF7448D8), width: 1.5)),
  );

  Widget _field({required TextEditingController controller, required String label, required IconData icon, TextInputType? keyboardType, int minLines = 1, int maxLines = 1, String? Function(String?)? validator}) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    minLines: minLines,
    maxLines: maxLines,
    validator: validator,
    decoration: _decoration(label, icon),
  );

  @override
  void dispose() {
    _stageName.dispose(); _bio.dispose(); _website.dispose(); _instagram.dispose(); _youtube.dispose(); _tiktok.dispose(); _note.dispose();
    super.dispose();
  }
}

class _ApplicationHero extends StatelessWidget {
  const _ApplicationHero();
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF6D3BFF), Color(0xFFA951E7)]), borderRadius: BorderRadius.circular(28), boxShadow: const [BoxShadow(color: Color(0x337448D8), blurRadius: 22, offset: Offset(0, 10))]),
    child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.mic_external_on_rounded, color: Colors.white, size: 38), SizedBox(height: 18),
      Text('Build your artist career on SYF Plus', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, height: 1.15)), SizedBox(height: 8),
      Text('Publish music, grow your audience, track streams and unlock creator tools after approval.', style: TextStyle(color: Colors.white70, height: 1.45)), SizedBox(height: 16),
      Row(children: [Expanded(child: _HeroBenefit(icon: Icons.cloud_upload_outlined, text: 'Release music')), SizedBox(width: 8), Expanded(child: _HeroBenefit(icon: Icons.insights_outlined, text: 'View analytics'))]),
    ]),
  );
}
class _HeroBenefit extends StatelessWidget { const _HeroBenefit({required this.icon, required this.text}); final IconData icon; final String text; @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:10),decoration:BoxDecoration(color:Colors.white.withOpacity(.14),borderRadius:BorderRadius.circular(14)),child:Row(children:[Icon(icon,color:Colors.white,size:17),const SizedBox(width:7),Expanded(child:Text(text,style:const TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w700))) ])); }
class _FormSectionTitle extends StatelessWidget { const _FormSectionTitle({required this.icon, required this.title, required this.subtitle}); final IconData icon; final String title,subtitle; @override Widget build(BuildContext context)=>Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Container(width:40,height:40,decoration:BoxDecoration(color:const Color(0xFFEDE5FF),borderRadius:BorderRadius.circular(13)),child:Icon(icon,color:const Color(0xFF7448D8),size:21)),const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w900)),const SizedBox(height:2),Text(subtitle,style:const TextStyle(color:Colors.black54,fontSize:12,height:1.35))]))]); }
class _ErrorBanner extends StatelessWidget { const _ErrorBanner({required this.message}); final String message; @override Widget build(BuildContext context)=>Container(margin:const EdgeInsets.only(bottom:16),padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:const Color(0xFFFFECEC),borderRadius:BorderRadius.circular(16)),child:Row(children:[const Icon(Icons.error_outline,color:Colors.red),const SizedBox(width:10),Expanded(child:Text(message,style:const TextStyle(color:Colors.red,fontWeight:FontWeight.w600))) ])); }
class _ChangesBanner extends StatelessWidget { const _ChangesBanner({required this.status,required this.message,required this.note,required this.color}); final String status,message,note; final Color color; @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:color.withOpacity(.09),borderRadius:BorderRadius.circular(18),border:Border.all(color:color.withOpacity(.35))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(status.replaceAll('_',' ').toUpperCase(),style:TextStyle(color:color,fontWeight:FontWeight.w900)),const SizedBox(height:5),Text(message),if(note.isNotEmpty)...[const SizedBox(height:8),Text('Admin note: $note',style:const TextStyle(fontWeight:FontWeight.w800))]])); }
class _StatusOnlyView extends StatelessWidget {
  const _StatusOnlyView({required this.status,required this.data,required this.message,required this.color,required this.onRefresh});
  final String status,message; final Map<String,dynamic> data; final Color color; final Future<void> Function() onRefresh;
  @override Widget build(BuildContext context){
    final approved=status=='approved'; final suspended=status=='suspended';
    return ListView(physics:const AlwaysScrollableScrollPhysics(),padding:const EdgeInsets.fromLTRB(22,28,22,34),children:[
      Center(child:Container(width:94,height:94,decoration:BoxDecoration(color:color.withOpacity(.12),shape:BoxShape.circle),child:Icon(approved?Icons.verified_rounded:suspended?Icons.pause_circle_filled_rounded:Icons.hourglass_top_rounded,color:color,size:50))),
      const SizedBox(height:22),
      Text(approved?'You are approved':suspended?'Artist access suspended':'Application submitted',textAlign:TextAlign.center,style:const TextStyle(fontSize:27,fontWeight:FontWeight.w900)),
      const SizedBox(height:9),Text(message,textAlign:TextAlign.center,style:const TextStyle(color:Colors.black54,height:1.5,fontSize:15)),
      const SizedBox(height:28),
      Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(24),border:Border.all(color:const Color(0xFFE9E3F0))),child:Column(children:[
        _ProgressRow(icon:Icons.check_circle_rounded,title:'Application submitted',subtitle:'Your information was received.',done:true,color:color),
        const _ProgressLine(),
        _ProgressRow(icon:Icons.manage_search_rounded,title:'Admin review',subtitle:approved?'Review completed.':'The team is checking your profile.',done:approved,color:color,active:!approved&&!suspended),
        const _ProgressLine(),
        _ProgressRow(icon:Icons.workspace_premium_rounded,title:'Artist access',subtitle:approved?'Artist Studio is now available.':'Unlocked after approval.',done:approved,color:color),
      ])),
      if((data['rejection_reason']??'').toString().isNotEmpty)...[const SizedBox(height:16),Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:color.withOpacity(.08),borderRadius:BorderRadius.circular(18)),child:Text('Admin note: ${data['rejection_reason']}',style:const TextStyle(fontWeight:FontWeight.w700)))],
      const SizedBox(height:22),SizedBox(height:54,child:FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:const Color(0xFF7448D8),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(17))),onPressed:onRefresh,icon:const Icon(Icons.refresh_rounded),label:const Text('Refresh application status',style:TextStyle(fontWeight:FontWeight.w800)))),
      const SizedBox(height:10),const Text('Pull down anytime to check for an update.',textAlign:TextAlign.center,style:TextStyle(color:Colors.black45,fontSize:12)),
    ]);
  }
}
class _ProgressRow extends StatelessWidget { const _ProgressRow({required this.icon,required this.title,required this.subtitle,required this.done,required this.color,this.active=false}); final IconData icon; final String title,subtitle; final bool done,active; final Color color; @override Widget build(BuildContext context)=>Row(children:[Container(width:44,height:44,decoration:BoxDecoration(color:(done||active)?color.withOpacity(.13):Colors.black.withOpacity(.05),shape:BoxShape.circle),child:Icon(done?Icons.check_rounded:icon,color:(done||active)?color:Colors.black26,size:22)),const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:TextStyle(fontWeight:FontWeight.w800,color:(done||active)?Colors.black87:Colors.black38)),const SizedBox(height:3),Text(subtitle,style:TextStyle(fontSize:12,color:(done||active)?Colors.black54:Colors.black26))]))]); }
class _ProgressLine extends StatelessWidget { const _ProgressLine(); @override Widget build(BuildContext context)=>Container(margin:const EdgeInsets.only(left:21),height:24,width:2,color:const Color(0xFFE6E0ED)); }
