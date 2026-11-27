import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import '../models/club.dart';
import 'package:flutter/material.dart';

Future<Club?> showClubFormDialog(
  BuildContext context, {
  Club? club,
}) {
  return showDialog<Club>(
    context: context,
    builder: (_) => _ClubFormDialog(club: club),
  );
}

class _ClubFormDialog extends StatefulWidget {
  final Club? club;
  const _ClubFormDialog({required this.club});

  @override
  State<_ClubFormDialog> createState() => _ClubFormDialogState();
}

class _ClubFormDialogState extends State<_ClubFormDialog> {
  late final TextEditingController _controller;
  Uint8List? badge;
  bool submitted = false;
  bool picking = false;

  Future<void> chooseBadge() async {
    setState(() => picking = true);
    try {
      final image = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          maxWidth: 320,
          maxHeight: 320,
          imageQuality: 80);
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (bytes.length > 512 * 1024) throw const FormatException();
      if (mounted) setState(() => badge = bytes);
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Choose a smaller image or try another photo.')));
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    badge = widget.club?.badge;
    _controller = TextEditingController(text: widget.club?.libelle);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.club != null;
    return AlertDialog(
      title: Text(editing ? 'Edit club' : 'Add club'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (badge != null)
            CircleAvatar(radius: 32, backgroundImage: MemoryImage(badge!)),
          TextButton(
              onPressed: picking ? null : chooseBadge,
              child:
                  Text(badge == null ? 'Choose club badge' : 'Change badge')),
          if (submitted && badge == null)
            Text('Choose a club badge.',
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          TextFormField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Club name'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter a club name.'
                : null,
          ),
        ])),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        FilledButton(
          onPressed: picking
              ? null
              : () {
                  setState(() => submitted = true);
                  if (!_formKey.currentState!.validate() || badge == null)
                    return;
                  Navigator.pop(
                      context,
                      Club(
                          id: widget.club?.id,
                          libelle: _controller.text.trim(),
                          badge: badge));
                },
          child: Text(editing ? 'Save changes' : 'Add club'),
        ),
      ],
    );
  }
}
