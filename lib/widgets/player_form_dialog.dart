import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../models/club.dart';
import '../models/joueur.dart';

Future<Joueur?> showPlayerFormDialog(
  BuildContext context, {
  required List<Club> clubs,
  required int? initialClubId,
  Joueur? joueur,
}) {
  return showDialog<Joueur>(
    context: context,
    builder: (_) => _PlayerFormDialog(
      clubs: clubs,
      initialClubId: initialClubId,
      joueur: joueur,
    ),
  );
}

class _PlayerFormDialog extends StatefulWidget {
  final List<Club> clubs;
  final int? initialClubId;
  final Joueur? joueur;

  const _PlayerFormDialog({
    required this.clubs,
    required this.initialClubId,
    required this.joueur,
  });

  @override
  State<_PlayerFormDialog> createState() => _PlayerFormDialogState();
}

class _PlayerFormDialogState extends State<_PlayerFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  late final TextEditingController _lastName;
  late final TextEditingController _firstName;
  late final TextEditingController _phone;
  late final TextEditingController _code;
  bool submitted = false;
  late final TextEditingController _birthDate;
  int? _clubId;
  String? _photoPath;
  bool _choosingPhoto = false;

  @override
  void initState() {
    super.initState();
    final player = widget.joueur;
    _lastName = TextEditingController(text: player?.nom ?? '');
    _firstName = TextEditingController(text: player?.prenom ?? '');
    final saved = (player?.telephone ?? '')
        .replaceAll(RegExp(r'[\s().-]'), '')
        .replaceFirst(RegExp(r'^00'), '+');
    final prefix = RegExp(
            r'^\+(1|7|2[07]|3[0-469]|4[013-9]|5[1-8]|6[0-6]|8[1246]|9[0-58]|[1-9]\d{2})')
        .firstMatch(saved);
    _code = TextEditingController(text: prefix?.group(0) ?? '+216');
    _phone = TextEditingController(text: saved.substring(prefix?.end ?? 0));
    _birthDate = TextEditingController(text: player?.dateNaiss ?? '');
    _clubId = widget.initialClubId ?? widget.clubs.first.id;
    _photoPath = player?.photo;
  }

  @override
  void dispose() {
    _lastName.dispose();
    _firstName.dispose();
    _code.dispose();
    _phone.dispose();
    _birthDate.dispose();
    super.dispose();
  }

  Future<void> _chooseBirthDate() async {
    final now = DateTime.now();
    final initial =
        DateTime.tryParse(_birthDate.text) ?? DateTime(now.year - 18);
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (date == null) return;
    setState(() {
      _birthDate.text = '${date.year.toString().padLeft(4, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';
    });
  }

  Future<void> _choosePhoto() async {
    setState(() => _choosingPhoto = true);
    try {
      final selected = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1000,
      );
      if (selected == null) return;
      final appFolder = await getApplicationDocumentsDirectory();
      final photosFolder = Directory('${appFolder.path}/player_photos');
      await photosFolder.create(recursive: true);
      final saved = await File(selected.path).copy(
        '${photosFolder.path}/${DateTime.now().microsecondsSinceEpoch}.jpg',
      );
      if (mounted) setState(() => _photoPath = saved.path);
    } finally {
      if (mounted) setState(() => _choosingPhoto = false);
    }
  }

  String? _requiredText(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;

  void _save() {
    setState(() => submitted = true);
    if (!_formKey.currentState!.validate() ||
        _photoPath == null ||
        _clubId == null) return;
    final old = widget.joueur;
    Navigator.pop(
      context,
      Joueur(
        id: old?.id,
        nom: _lastName.text.trim(),
        prenom: _firstName.text.trim(),
        dateNaiss: _birthDate.text.trim(),
        telephone:
            '+${_code.text.trim().replaceFirst('+', '')}${_phone.text.trim()}',
        photo: _photoPath,
        clubId: _clubId!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.joueur != null;
    return AlertDialog(
      title: Text(editing ? 'Edit player' : 'Add player'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: _choosingPhoto ? null : _choosePhoto,
                  child: CircleAvatar(
                    radius: 38,
                    backgroundImage: _photoPath == null
                        ? null
                        : FileImage(File(_photoPath!)),
                    child: _photoPath == null
                        ? (_choosingPhoto
                            ? const CircularProgressIndicator()
                            : const Icon(Icons.add_a_photo_outlined))
                        : null,
                  ),
                ),
                TextButton.icon(
                  onPressed: _choosingPhoto ? null : _choosePhoto,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Choose photo *'),
                ),
                if (submitted && _photoPath == null)
                  Text('Choose a player photo.',
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error)),
                TextFormField(
                  controller: _lastName,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Last name'),
                  validator: _requiredText,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _firstName,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'First name'),
                  validator: _requiredText,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _birthDate,
                  readOnly: true,
                  onTap: _chooseBirthDate,
                  decoration: const InputDecoration(
                    labelText: 'Date of birth',
                    hintText: 'YYYY-MM-DD',
                    suffixIcon: Icon(Icons.calendar_month),
                  ),
                  validator: _requiredText,
                ),
                const SizedBox(height: 12),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                      width: 90,
                      child: TextFormField(
                        controller: _code,
                        keyboardType: TextInputType.phone,
                        decoration:
                            const InputDecoration(labelText: 'Indicatif'),
                        validator: (v) => RegExp(r'^\+?[1-9]\d{0,2}$')
                                .hasMatch(v?.trim() ?? '')
                            ? null
                            : 'Invalide',
                      )),
                  const SizedBox(width: 8),
                  Expanded(
                      child: TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Numéro'),
                    validator: (v) {
                      final local = v?.trim() ?? '';
                      final code = _code.text.trim().replaceFirst('+', '');
                      final length = code.length + local.length;
                      if (!RegExp(r'^\d+$').hasMatch(local) ||
                          length < 7 ||
                          length > 15 ||
                          (code == '216' && local.length != 8))
                        return 'Numéro invalide';
                      return null;
                    },
                  )),
                ]),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: _clubId,
                  decoration: const InputDecoration(labelText: 'Club'),
                  items: widget.clubs
                      .where((club) => club.id != null)
                      .map((club) => DropdownMenuItem<int>(
                            value: club.id,
                            child: Text(club.libelle),
                          ))
                      .toList(),
                  onChanged: (value) => setState(() => _clubId = value),
                  validator: (value) => value == null ? 'Choose a club.' : null,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: _choosingPhoto ? null : _save,
            child: Text(editing ? 'Save changes' : 'Add player')),
      ],
    );
  }
}
