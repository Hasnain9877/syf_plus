import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/music_api_service.dart';

class CreateAlbumPage extends StatefulWidget {
  const CreateAlbumPage({super.key});
  @override
  State<CreateAlbumPage> createState() => _S();
}

class _S extends State<CreateAlbumPage> {
  final title = TextEditingController(), description = TextEditingController();
  String type = 'album';
  File? art;
  bool saving = false;
  Future<void> save() async {
    if (title.text.trim().isEmpty) return;
    setState(() => saving = true);
    try {
      await MusicApiService().createAlbum(
        title: title.text.trim(),
        type: type,
        description: description.text,
        artwork: art,
      );
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    backgroundColor: const Color(0xff090909),
    appBar: AppBar(
      title: const Text('Create release'),
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          controller: title,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(labelText: 'Release title'),
        ),
        DropdownButtonFormField(
          value: type,
          items: const [
            DropdownMenuItem(value: 'single', child: Text('Single')),
            DropdownMenuItem(value: 'ep', child: Text('EP')),
            DropdownMenuItem(value: 'album', child: Text('Album')),
          ],
          onChanged: (v) => setState(() => type = v!),
          decoration: const InputDecoration(labelText: 'Release type'),
        ),
        TextField(
          controller: description,
          style: const TextStyle(color: Colors.white),
          maxLines: 4,
          decoration: const InputDecoration(labelText: 'Description'),
        ),
        OutlinedButton.icon(
          onPressed: () async {
            final x = await ImagePicker().pickImage(
              source: ImageSource.gallery,
            );
            if (x != null) setState(() => art = File(x.path));
          },
          icon: const Icon(Icons.image),
          label: Text(art == null ? 'Choose artwork' : 'Artwork selected'),
        ),
        FilledButton(
          onPressed: saving ? null : save,
          child: Text(saving ? 'Saving…' : 'Create release'),
        ),
      ],
    ),
  );
}
