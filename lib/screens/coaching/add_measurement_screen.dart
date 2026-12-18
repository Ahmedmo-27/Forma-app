import 'package:clock/clock.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/coaching_api.dart';
import '../../core/upload_limits.dart';
import '../../l10n/l10n.dart';
import '../../models/coaching.dart';
import '../../theme/app_tokens.dart';
import '../../theme/forma_roles.dart';
import '../../ui/ui.dart';
import '../../widgets/action_feedback.dart';

/// The member adds their weight and, optionally, the main InBody results. Their coach is told about it.
/// They can scan the printout (photo or PDF): the server reads it into the form, the member checks every number
/// against the printout (a tick is required) and only then saves. The printout is kept with the entry.
/// Pops `true` once saved.
class AddMeasurementScreen extends StatefulWidget {
  const AddMeasurementScreen({super.key, required this.api, this.pickPrintout});

  final CoachingApi api;

  /// Picks the printout for `camera`, `gallery` or `pdf`, or null if cancelled. Its size is checked before it is read.
  /// Tests pass a fake; the app uses the device pickers.
  final Future<XFile?> Function(String source)? pickPrintout;

  @override
  State<AddMeasurementScreen> createState() => _AddMeasurementScreenState();
}

/// One numeric field with the server's limits.
class _Field {
  _Field(this.key, this.label, this.min, this.max, {this.decimal = true});

  /// The API field name.
  final String key;
  final String Function(AppLocalizations l10n) label;
  final double min;
  final double max;
  final bool decimal;
  final controller = TextEditingController();

  double? get value => double.tryParse(controller.text.trim().replaceAll(',', '.'));
}

class _AddMeasurementScreenState extends State<AddMeasurementScreen> {
  final _form = GlobalKey<FormState>();
  final _weight = _Field('weightKg', (l) => l.coachingWeightKgLabel, 20, 400);
  final _fatPct = _Field('bodyFatPct', (l) => l.coachingBodyFatPctLabel, 0, 80);
  final _muscle = _Field('skeletalMuscleMassKg', (l) => l.coachingMuscleKgLabel, 0, 200);
  final _fatMass = _Field('bodyFatMassKg', (l) => l.coachingFatMassKgLabel, 0, 300);
  final _bmi = _Field('bmi', (l) => l.coachingBmiLabel, 5, 100);
  final _visceral = _Field('visceralFatLevel', (l) => l.coachingVisceralLabel, 0, 60);
  final _bmr = _Field('bmrKcal', (l) => l.coachingBmrLabel, 0, 6000, decimal: false);
  final _water = _Field('totalBodyWaterL', (l) => l.coachingWaterLabel, 0, 150);
  final _protein = _Field('proteinKg', (l) => l.coachingProteinLabel, 0, 100);
  final _mineral = _Field('mineralKg', (l) => l.coachingMineralLabel, 0, 50);
  final _score = _Field('inbodyScore', (l) => l.coachingInbodyScoreLabel, 0, 120, decimal: false);
  final _notes = TextEditingController();
  late DateTime _measuredAt = clock.now();
  bool _more = false;
  bool _saving = false;

  // The scanned printout: kept to attach after saving, and shown so the member can compare.
  List<int>? _fileBytes;
  String? _fileName;
  bool get _fileIsPdf => (_fileName ?? '').toLowerCase().endsWith('.pdf');
  bool _scanning = false;
  InbodyScan? _scan;
  bool _checked = false;

  List<_Field> get _all => [_weight, _fatPct, _muscle, _fatMass, _bmi, _visceral, _bmr, _water, _protein, _mineral, _score];

  @override
  void dispose() {
    for (final f in _all) {
      f.controller.dispose();
    }
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = clock.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _measuredAt,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now,
    );
    if (picked != null) setState(() => _measuredAt = DateTime(picked.year, picked.month, picked.day, now.hour, now.minute));
  }

  static Future<XFile?> _devicePick(String source) async {
    if (source == 'pdf') {
      final files = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: const ['pdf']);
      return files.isEmpty ? null : files.first.xFile;
    }
    return ImagePicker().pickImage(
      source: source == 'camera' ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 2400,
      maxHeight: 3200,
      imageQuality: 90,
    );
  }

  Future<void> _pick(String source) async {
    final file = await (widget.pickPrintout ?? _devicePick)(source);
    if (file == null || !mounted) return;
    // Checked before reading: nothing is sent when it is too big.
    if (overUploadLimit(await file.length())) {
      if (mounted) showActionSnack(context, context.l10n.uploadTooBig(uploadMaxMb), error: true);
      return;
    }
    final bytes = await file.readAsBytes();
    final name = file.name;
    if (!mounted) return;
    setState(() {
      _fileBytes = bytes;
      _fileName = name;
      _scanning = true;
    });
    try {
      final scan = await widget.api.scanMeasurement(bytes, name);
      if (!mounted) return;
      setState(() {
        for (final f in _all) {
          final v = scan.values[f.key];
          if (v != null) f.controller.text = f.decimal ? '$v' : '${v.round()}';
        }
        final date = scan.measuredOn;
        if (date != null) {
          final now = clock.now();
          _measuredAt = DateTime(date.year, date.month, date.day, now.hour, now.minute);
        }
        _scan = scan;
        _checked = false;
        _more = true;
        _scanning = false;
      });
    } catch (e) {
      // The file is still kept with the entry; the member types the numbers instead.
      if (!mounted) return;
      setState(() => _scanning = false);
      showActionSnack(context, actionErrorText(context, e), error: true);
    }
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final l10n = context.l10n;
    if (_scan != null && !_checked) {
      showActionSnack(context, l10n.coachingScanConfirmRequired, error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      final saved = await widget.api.addMeasurement(
        NewMeasurement(
          weightKg: _weight.value!,
          measuredAt: _measuredAt,
          bodyFatPct: _fatPct.value,
          skeletalMuscleMassKg: _muscle.value,
          bodyFatMassKg: _fatMass.value,
          bmi: _bmi.value,
          visceralFatLevel: _visceral.value,
          bmrKcal: _bmr.value,
          totalBodyWaterL: _water.value,
          proteinKg: _protein.value,
          mineralKg: _mineral.value,
          inbodyScore: _score.value,
          notes: _notes.text,
        ),
      );
      var attached = true;
      final bytes = _fileBytes;
      if (bytes != null) {
        try {
          await widget.api.attachMeasurementScan(saved.id, bytes, _fileName ?? 'printout.jpg');
        } catch (_) {
          attached = false; // the numbers are saved; the printout is a nice-to-have
        }
      }
      if (!mounted) return;
      showActionSnack(context, attached ? (widget.api.trainingOn ? l10n.trainingSaved : l10n.coachingMeasurementSaved) : l10n.coachingScanAttachFailed, error: !attached);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showActionSnack(context, actionErrorText(context, e), error: true);
    }
  }

  String? _validate(AppLocalizations l10n, _Field f, String? raw, {bool required = false}) {
    final text = (raw ?? '').trim();
    if (text.isEmpty) return required ? l10n.coachingWeightRequired : null;
    final v = f.value;
    String n(double x) => x == x.roundToDouble() ? x.toInt().toString() : '$x';
    if (v == null || v < f.min || v > f.max) return l10n.coachingNumberRange(n(f.min), n(f.max));
    return null;
  }

  Widget _input(AppLocalizations l10n, _Field f, {bool required = false}) {
    final scan = _scan;
    final helper = scan == null
        ? null
        : scan.dropped.contains(f.key)
        ? l10n.coachingScanDroppedField
        : scan.unsure.contains(f.key)
        ? l10n.coachingScanUnsureField
        : scan.found.contains(f.key)
        ? l10n.coachingScanReadField
        : null;
    final careful = scan != null && (scan.dropped.contains(f.key) || scan.unsure.contains(f.key));
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s12),
      child: TextFormField(
        controller: f.controller,
        keyboardType: TextInputType.numberWithOptions(decimal: f.decimal),
        inputFormatters: [
          FilteringTextInputFormatter.allow(f.decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]')),
          LengthLimitingTextInputFormatter(7),
        ],
        decoration: InputDecoration(
          labelText: f.label(l10n),
          helperText: helper,
          helperStyle: careful ? TextStyle(color: Theme.of(context).colorScheme.error) : null,
          prefixIcon: helper == null
              ? null
              : Icon(careful ? Icons.warning_amber_rounded : Icons.document_scanner_outlined, size: AppSpace.s20),
        ),
        validator: (v) => _validate(l10n, f, v, required: required),
      ),
    );
  }

  Widget _scanCard(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final bytes = _fileBytes;
    return Card(
      margin: const EdgeInsetsDirectional.only(bottom: AppSpace.s16),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpace.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(bytes == null ? l10n.coachingScanTitle : l10n.coachingScanPrintout, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpace.s4),
            if (bytes == null)
              Text(l10n.coachingScanBody, style: theme.textTheme.bodyMedium)
            else if (_fileIsPdf)
              ListTile(
                contentPadding: EdgeInsetsDirectional.zero,
                leading: const Icon(Icons.picture_as_pdf_outlined),
                title: Text(_fileName ?? ''),
              )
            else
              GestureDetector(
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => Dialog(child: InteractiveViewer(maxScale: 6, child: Image.memory(Uint8List.fromList(bytes)))),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpace.s8),
                  child: Image.memory(Uint8List.fromList(bytes), height: 220, fit: BoxFit.contain),
                ),
              ),
            const SizedBox(height: AppSpace.s12),
            if (_scanning)
              Row(
                children: [
                  const SizedBox.square(dimension: AppSpace.s20, child: CircularProgressIndicator(strokeWidth: 2)),
                  const SizedBox(width: AppSpace.s12),
                  Expanded(child: Text(l10n.coachingScanning)),
                ],
              )
            else
              Wrap(
                spacing: AppSpace.s8,
                runSpacing: AppSpace.s8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _pick('camera'),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(bytes == null ? l10n.coachingScanCamera : l10n.coachingScanAgain),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _pick('gallery'),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(l10n.coachingScanGallery),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _pick('pdf'),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: Text(l10n.coachingScanPdf),
                  ),
                ],
              ),
            if (!_scanning) ...[
              const SizedBox(height: AppSpace.s8),
              Text(l10n.uploadHintDocument, style: theme.textTheme.bodySmall?.copyWith(color: FormaRoles.of(context).muted)),
            ],
            if (_scan != null) ...[
              const SizedBox(height: AppSpace.s12),
              Text(l10n.coachingScanReview, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error)),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.coachingAddMeasurement)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpace.gutter),
          children: [
            if (widget.api.trainingOn) ...[
              AppAlert(tone: Tone.neutral, icon: Icons.lock_outline, message: l10n.trainingMeasurementPrivacy),
              const SizedBox(height: AppSpace.s12),
            ],
            _scanCard(l10n),
            ListTile(
              contentPadding: EdgeInsetsDirectional.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(l10n.coachingMeasuredOn),
              subtitle: Text(AppDates.date(context, _measuredAt)),
              onTap: _pickDate,
            ),
            const SizedBox(height: AppSpace.s8),
            _input(l10n, _weight, required: true),
            _input(l10n, _fatPct),
            _input(l10n, _muscle),
            if (!_more)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => setState(() => _more = true),
                  icon: const Icon(Icons.expand_more),
                  label: Text(l10n.coachingMoreFields),
                ),
              )
            else ...[
              _input(l10n, _fatMass),
              _input(l10n, _bmi),
              _input(l10n, _visceral),
              _input(l10n, _bmr),
              _input(l10n, _water),
              _input(l10n, _protein),
              _input(l10n, _mineral),
              _input(l10n, _score),
            ],
            TextFormField(
              controller: _notes,
              maxLength: 1000,
              minLines: 1,
              maxLines: 4,
              decoration: InputDecoration(labelText: l10n.coachingNotesLabel),
            ),
            if (_scan != null)
              CheckboxListTile(
                contentPadding: EdgeInsetsDirectional.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _checked,
                onChanged: (v) => setState(() => _checked = v ?? false),
                title: Text(l10n.coachingScanConfirm),
              ),
            const SizedBox(height: AppSpace.s16),
            FilledButton(
              onPressed: _saving || _scanning ? null : _save,
              child: _saving
                  ? const SizedBox.square(dimension: AppSpace.s20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(l10n.coachingSave),
            ),
          ],
        ),
      ),
    );
  }
}
