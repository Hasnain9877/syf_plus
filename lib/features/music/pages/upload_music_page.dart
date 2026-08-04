import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/music_api_service.dart';

class UploadMusicPage extends StatefulWidget {
  const UploadMusicPage({super.key});
  @override
  State<UploadMusicPage> createState() => _UploadMusicPageState();
}

class _UploadMusicPageState extends State<UploadMusicPage> {
  final _formKey = GlobalKey<FormState>();
  final title = TextEditingController();
  final genre = TextEditingController();
  final featuredArtist = TextEditingController();
  final producer = TextEditingController();
  final lyrics = TextEditingController();
  final unlockPrice = TextEditingController();
  File? audio;
  File? artwork;
  bool uploading = false;
  bool isPremium = false;
  bool explicit = false;
  int _step = 0;

  Future<void> pickAudio() async {
    final result = await FilePicker.pickFiles(
      type: FileType.audio,
      allowMultiple: false,
    );

    final path = result?.files.single.path;

    if (path != null && mounted) {
      setState(() {
        audio = File(path);
      });
    }
  }
  Future<void> pickArtwork() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 88);
    if (file != null) setState(() => artwork = File(file.path));
  }

  Future<void> submit() async {
    if (!_formKey.currentState!.validate() || audio == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add the song details and choose an audio file.')));
      return;
    }
    setState(() => uploading = true);
    try {
      await MusicApiService().uploadTrack(
        title: title.text.trim(), audio: audio!, artwork: artwork, genre: genre.text.trim(),
        isPremium: isPremium, unlockPrice: double.tryParse(unlockPrice.text.trim()) ?? 0,
      );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Music uploaded successfully.')));
    } on DioException catch (error) {
      if (!mounted) return;
      final status = error.response?.statusCode;
      final message = status == 403
          ? 'Your artist account must be approved before uploading music.'
          : status == 404 || status == 405
              ? 'Music upload is not enabled on the server yet.'
              : 'Music upload failed. Please try again later.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Music upload failed. Please try again later.')));
    } finally {
      if (mounted) setState(() => uploading = false);
    }
  }

  @override
  void dispose() {
    title.dispose(); genre.dispose(); featuredArtist.dispose(); producer.dispose(); lyrics.dispose(); unlockPrice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF09090D),
    appBar: AppBar(
      backgroundColor: const Color(0xFF09090D), foregroundColor: Colors.white, surfaceTintColor: Colors.transparent,
      title: const Text('Upload music', style: TextStyle(fontWeight: FontWeight.w800)),
    ),
    body: Form(
      key: _formKey,
      child: Column(children: [
        _StepHeader(step: _step),
        Expanded(child: AnimatedSwitcher(duration: const Duration(milliseconds: 220), child: _step == 0 ? _FilesStep(key: const ValueKey(0), audio: audio, artwork: artwork, pickAudio: pickAudio, pickArtwork: pickArtwork) : _step == 1 ? _DetailsStep(key: const ValueKey(1), title: title, genre: genre, featuredArtist: featuredArtist, producer: producer, lyrics: lyrics, explicit: explicit, onExplicit: (v) => setState(() => explicit = v)) : _ReviewStep(key: const ValueKey(2), title: title.text, genre: genre.text, audio: audio, artwork: artwork, isPremium: isPremium, priceController: unlockPrice, onPremium: (v) => setState(() => isPremium = v)))),
        Container(
          padding: EdgeInsets.fromLTRB(18, 12, 18, 12 + MediaQuery.of(context).padding.bottom),
          decoration: const BoxDecoration(color: Color(0xFF111117), border: Border(top: BorderSide(color: Colors.white10))),
          child: Row(children: [
            if (_step > 0) Expanded(child: OutlinedButton(onPressed: uploading ? null : () => setState(() => _step--), style: OutlinedButton.styleFrom(foregroundColor: Colors.white, minimumSize: const Size.fromHeight(54), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17))), child: const Text('Back'))),
            if (_step > 0) const SizedBox(width: 12),
            Expanded(flex: 2, child: FilledButton.icon(
              onPressed: uploading ? null : () {
                if (_step == 0 && audio == null) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choose an audio file to continue.'))); return; }
                if (_step == 1 && !_formKey.currentState!.validate()) return;
                if (_step < 2) setState(() => _step++); else submit();
              },
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF7C4DFF), minimumSize: const Size.fromHeight(54), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17))),
              icon: uploading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Icon(_step == 2 ? Icons.cloud_upload_rounded : Icons.arrow_forward_rounded),
              label: Text(uploading ? 'Uploading…' : _step == 2 ? 'Publish song' : 'Continue', style: const TextStyle(fontWeight: FontWeight.w800)),
            )),
          ]),
        ),
      ]),
    ),
  );
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.step}); final int step;
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.fromLTRB(20,8,20,16),child:Column(children:[Row(children:List.generate(3,(i)=>Expanded(child:Container(height:5,margin:EdgeInsets.only(right:i==2?0:7),decoration:BoxDecoration(color:i<=step?const Color(0xFF7C4DFF):Colors.white12,borderRadius:BorderRadius.circular(20)))))),const SizedBox(height:12),Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text(['Files','Details','Review'][step],style:const TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w900)),Text('Step ${step+1} of 3',style:const TextStyle(color:Colors.white54,fontSize:12))]) ]));
}

class _FilesStep extends StatelessWidget {
  const _FilesStep({super.key,required this.audio,required this.artwork,required this.pickAudio,required this.pickArtwork});
  final File? audio,artwork; final VoidCallback pickAudio,pickArtwork;
  String _name(File? f)=>f==null?'':f!.path.split(Platform.pathSeparator).last;
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.fromLTRB(20,0,20,24),children:[
    const Text('Prepare your release',style:TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w900)),const SizedBox(height:7),const Text('Upload a high-quality audio file and square cover artwork.',style:TextStyle(color:Colors.white54,height:1.45)),const SizedBox(height:22),
    GestureDetector(onTap:pickArtwork,child:Container(height:220,decoration:BoxDecoration(color:const Color(0xFF16161D),borderRadius:BorderRadius.circular(26),border:Border.all(color:artwork!=null?const Color(0xFF7C4DFF):Colors.white12)),clipBehavior:Clip.antiAlias,child:artwork!=null?Stack(fit:StackFit.expand,children:[Image.file(artwork!,fit:BoxFit.cover),Container(color:Colors.black26),const Center(child:Icon(Icons.edit_rounded,color:Colors.white,size:34))]):const Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.add_photo_alternate_outlined,color:Color(0xFFA989FF),size:48),SizedBox(height:12),Text('Add cover artwork',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w800,fontSize:17)),SizedBox(height:5),Text('Recommended: 3000 × 3000 JPG or PNG',style:TextStyle(color:Colors.white38,fontSize:12))]))),
    const SizedBox(height:14),
    _UploadTile(icon:Icons.audio_file_rounded,title:audio==null?'Choose audio file':_name(audio),subtitle:audio==null?'MP3, WAV, AAC or M4A':'Audio selected and ready',selected:audio!=null,onTap:pickAudio),
  ]);
}
class _UploadTile extends StatelessWidget { const _UploadTile({required this.icon,required this.title,required this.subtitle,required this.selected,required this.onTap}); final IconData icon; final String title,subtitle; final bool selected; final VoidCallback onTap; @override Widget build(BuildContext context)=>Material(color:const Color(0xFF16161D),borderRadius:BorderRadius.circular(20),child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(20),child:Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(borderRadius:BorderRadius.circular(20),border:Border.all(color:selected?const Color(0xFF7C4DFF):Colors.white12)),child:Row(children:[Container(width:48,height:48,decoration:BoxDecoration(color:const Color(0xFF7C4DFF).withOpacity(.16),borderRadius:BorderRadius.circular(15)),child:Icon(selected?Icons.check_rounded:icon,color:const Color(0xFFA989FF))),const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800)),const SizedBox(height:4),Text(subtitle,style:const TextStyle(color:Colors.white54,fontSize:12))])),const Icon(Icons.chevron_right_rounded,color:Colors.white38)])))); }

class _DetailsStep extends StatelessWidget {
  const _DetailsStep({super.key,required this.title,required this.genre,required this.featuredArtist,required this.producer,required this.lyrics,required this.explicit,required this.onExplicit});
  final TextEditingController title,genre,featuredArtist,producer,lyrics; final bool explicit; final ValueChanged<bool> onExplicit;
  InputDecoration d(String label,IconData icon)=>InputDecoration(labelText:label,labelStyle:const TextStyle(color:Colors.white54),prefixIcon:Icon(icon,color:const Color(0xFFA989FF)),filled:true,fillColor:const Color(0xFF16161D),border:OutlineInputBorder(borderRadius:BorderRadius.circular(18),borderSide:const BorderSide(color:Colors.white12)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(18),borderSide:const BorderSide(color:Colors.white12)),focusedBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(18),borderSide:const BorderSide(color:Color(0xFF7C4DFF))));
  Widget f(TextEditingController c,String label,IconData icon,{int lines=1,String? Function(String?)? validator})=>TextFormField(controller:c,minLines:lines,maxLines:lines==1?1:8,validator:validator,style:const TextStyle(color:Colors.white),decoration:d(label,icon));
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.fromLTRB(20,0,20,24),children:[const Text('Song information',style:TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w900)),const SizedBox(height:7),const Text('Add accurate metadata so listeners can discover your release.',style:TextStyle(color:Colors.white54,height:1.45)),const SizedBox(height:22),f(title,'Song title',Icons.music_note_rounded,validator:(v)=>v==null||v.trim().isEmpty?'Song title is required':null),const SizedBox(height:12),f(genre,'Genre',Icons.graphic_eq_rounded,validator:(v)=>v==null||v.trim().isEmpty?'Genre is required':null),const SizedBox(height:12),f(featuredArtist,'Featured artist (optional)',Icons.group_add_outlined),const SizedBox(height:12),f(producer,'Producer (optional)',Icons.tune_rounded),const SizedBox(height:12),f(lyrics,'Lyrics (optional)',Icons.lyrics_outlined,lines:5),const SizedBox(height:12),Container(decoration:BoxDecoration(color:const Color(0xFF16161D),borderRadius:BorderRadius.circular(18),border:Border.all(color:Colors.white12)),child:SwitchListTile(value:explicit,onChanged:onExplicit,activeColor:const Color(0xFF7C4DFF),title:const Text('Explicit content',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w800)),subtitle:const Text('Turn this on if the song contains explicit language.',style:TextStyle(color:Colors.white54,fontSize:12))))]);
}

class _ReviewStep extends StatelessWidget {
  const _ReviewStep({super.key,required this.title,required this.genre,required this.audio,required this.artwork,required this.isPremium,required this.priceController,required this.onPremium});
  final String title,genre; final File? audio,artwork; final bool isPremium; final TextEditingController priceController; final ValueChanged<bool> onPremium;
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.fromLTRB(20,0,20,24),children:[const Text('Review your release',style:TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w900)),const SizedBox(height:7),const Text('Confirm everything looks right before publishing.',style:TextStyle(color:Colors.white54)),const SizedBox(height:22),Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF16161D),borderRadius:BorderRadius.circular(24)),child:Row(children:[Container(width:92,height:92,clipBehavior:Clip.antiAlias,decoration:BoxDecoration(color:Colors.white10,borderRadius:BorderRadius.circular(18)),child:artwork==null?const Icon(Icons.album_rounded,color:Colors.white30,size:42):Image.file(artwork!,fit:BoxFit.cover)),const SizedBox(width:15),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title.isEmpty?'Untitled release':title,style:const TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w900)),const SizedBox(height:6),Text(genre.isEmpty?'No genre':genre,style:const TextStyle(color:Colors.white54)),const SizedBox(height:10),const Row(children:[Icon(Icons.check_circle,color:Color(0xFF7C4DFF),size:17),SizedBox(width:5),Text('Audio ready',style:TextStyle(color:Colors.white70,fontSize:12))])]))])),const SizedBox(height:14),Container(decoration:BoxDecoration(color:const Color(0xFF16161D),borderRadius:BorderRadius.circular(20),border:Border.all(color:Colors.white12)),child:Column(children:[SwitchListTile(value:isPremium,onChanged:onPremium,activeColor:const Color(0xFF7C4DFF),title:const Text('Premium content',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w800)),subtitle:const Text('Require a one-time payment to unlock this song.',style:TextStyle(color:Colors.white54,fontSize:12))),if(isPremium)Padding(padding:const EdgeInsets.fromLTRB(16,0,16,16),child:TextField(controller:priceController,keyboardType:const TextInputType.numberWithOptions(decimal:true),style:const TextStyle(color:Colors.white),decoration:InputDecoration(labelText:'Unlock price',prefixText:'\$ ',labelStyle:const TextStyle(color:Colors.white54),filled:true,fillColor:Colors.black12,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide.none))))])),const SizedBox(height:14),Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF171329),borderRadius:BorderRadius.circular(18)),child:const Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.info_outline_rounded,color:Color(0xFFA989FF)),SizedBox(width:10),Expanded(child:Text('By publishing, you confirm that you own or are authorized to distribute this audio and artwork.',style:TextStyle(color:Colors.white70,height:1.4,fontSize:12))) ]))]);
}
