import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_compress/video_compress.dart';

import '../../core/api_client.dart';
import '../../core/coaching_api.dart';
import '../../l10n/l10n.dart';
import '../../models/training.dart';
import '../../theme/app_tokens.dart';
import '../../theme/forma_roles.dart';
import '../../ui/ui.dart';
import '../../widgets/action_feedback.dart';
import '../../widgets/coach_note_card.dart';

/// Picks a video from the camera or the gallery; tests swap it out.
typedef VideoPicker = Future<XFile?> Function(ImageSource source, Duration maxDuration);

Future<XFile?> _deviceVideo(ImageSource source, Duration maxDuration) =>
    ImagePicker().pickVideo(source: source, maxDuration: maxDuration);

/// The server refuses bigger uploads (services/coaching/formClips MAX_BYTES).
const _maxMb = 100;
const _maxBytes = _maxMb * 1024 * 1024;

/// Measures and shrinks a picked video before it is sent; tests swap it out (no native code there).
class ClipShrinker {
  const ClipShrinker();

  /// Length in seconds, or null when the phone can't read it (then the server's size cap is the only limit).
  Future<double?> seconds(String path) async {
    try {
      final ms = (await VideoCompress.getMediaInfo(path)).duration;
      return ms == null ? null : ms / 1000;
    } catch (_) {
      return null;
    }
  }

  /// Path of a 720p / 30 fps copy, or null when the phone couldn't make one (then the original is sent).
  Future<String?> shrink(String path, void Function(double percent) onProgress) async {
    final sub = VideoCompress.compressProgress$.subscribe(onProgress);
    try {
      return (await VideoCompress.compressVideo(path, quality: VideoQuality.Res1280x720Quality, frameRate: 30))?.path;
    } catch (_) {
      return null;
    } finally {
      sub.unsubscribe();
    }
  }

  Future<void> cancel() => VideoCompress.cancelCompression();

  /// Deletes the shrunk copies.
  Future<void> cleanup() async {
    await VideoCompress.deleteAllCache();
  }
}

/// My coach → Form clips: send a short video of a lift, see the coach's note on it, delete it. PT members only.
class FormClipsSection extends StatefulWidget {
  const FormClipsSection({super.key, this.headerKey, required this.api, required this.data, required this.onChanged, this.pickVideo, this.shrinker = const ClipShrinker()});

  /// On the section title, for tours.
  final Key? headerKey;

  final CoachingApi api;
  final FormClipList data;
  final Future<void> Function() onChanged;
  final VideoPicker? pickVideo;
  final ClipShrinker shrinker;

  @override
  State<FormClipsSection> createState() => _FormClipsSectionState();
}

enum _Phase { idle, preparing, sending }

class _FormClipsSectionState extends State<FormClipsSection> {
  _Phase _phase = _Phase.idle;
  double _progress = 0; // 0..1 of the current phase
  ClipCancel? _cancel;

  void _setPhase(_Phase phase, [double progress = 0]) {
    if (!mounted) return;
    setState(() {
      _phase = phase;
      _progress = progress;
    });
  }

  Future<void> _send() async {
    final l10n = context.l10n;
    final d = widget.data;
    final choice = await showModalBottomSheet<_ClipChoice>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _SendClipSheet(maxSeconds: d.maxSeconds),
    );
    if (choice == null || !mounted) return;
    final picked = await (widget.pickVideo ?? _deviceVideo)(choice.source, Duration(seconds: d.maxSeconds));
    if (picked == null || !mounted) return;
    final shrinker = widget.shrinker;
    final cancel = _cancel = ClipCancel();
    try {
      // Gallery videos can be any length; the camera stops at maxSeconds.
      final seconds = await shrinker.seconds(picked.path);
      if (!mounted) return;
      if (seconds != null && seconds > d.maxSeconds + 1) {
        showActionSnack(context, l10n.formClipsTooLong(d.maxSeconds), error: true);
        return;
      }
      _setPhase(_Phase.preparing);
      final shrunk = await shrinker.shrink(picked.path, (percent) => _setPhase(_Phase.preparing, percent / 100));
      if (cancel.isCancelled || !mounted) throw const ClipCancelled();
      var file = picked;
      var size = await picked.length();
      if (shrunk != null) {
        final small = XFile(shrunk);
        final smallSize = await small.length();
        if (smallSize > 0 && smallSize < size) (file, size) = (small, smallSize);
      }
      if (!mounted) return;
      if (size > _maxBytes) {
        showActionSnack(context, l10n.formClipsTooBig(_maxMb), error: true);
        return;
      }
      _setPhase(_Phase.sending);
      await widget.api.sendFormClip(
        read: file.openRead,
        sizeBytes: size,
        durationSeconds: seconds?.ceil(),
        exercise: choice.exercise,
        note: choice.note,
        cancel: cancel,
        onProgress: (sent, total) => _setPhase(_Phase.sending, sent / total),
      );
      if (!mounted) return;
      showActionSnack(context, l10n.formClipsSent);
      await widget.onChanged();
    } on ClipCancelled {
      if (mounted) showActionSnack(context, l10n.formClipsCancelled);
    } catch (e) {
      if (!mounted) return;
      final dropped = e is ApiException && e.statusCode == 0;
      showActionSnack(context, dropped ? l10n.formClipsUploadFailed : actionErrorText(context, e), error: true);
    } finally {
      _cancel = null;
      _setPhase(_Phase.idle);
      unawaited(shrinker.cleanup().catchError((_) {}));
    }
  }

  void _stop() {
    _cancel?.cancel();
    if (_phase == _Phase.preparing) unawaited(widget.shrinker.cancel().catchError((_) {}));
  }

  Future<void> _delete(FormClip clip) async {
    final l10n = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l10n.formClipsDeleteConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.formClipsDelete)),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    try {
      await widget.api.deleteFormClip(clip.id);
      await widget.onChanged();
    } catch (e) {
      if (mounted) showActionSnack(context, actionErrorText(context, e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final text = Theme.of(context).textTheme;
    final d = widget.data;
    final days = d.retentionDays;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.formClipsTitle, key: widget.headerKey),
        if (d.activePt) ...[
          Text(days == null ? l10n.formClipsHintKept : l10n.formClipsHint(days), style: text.bodyMedium?.copyWith(color: r.muted)),
          const SizedBox(height: AppSpace.s12),
          if (_phase == _Phase.idle)
            FilledButton.icon(onPressed: _send, icon: const Icon(Icons.videocam_outlined), label: Text(l10n.formClipsSend))
          else ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    _phase == _Phase.preparing
                        ? l10n.formClipsPreparing((_progress * 100).round())
                        : l10n.formClipsSendingPercent((_progress * 100).round()),
                    style: text.bodyMedium,
                  ),
                ),
                TextButton(onPressed: _stop, child: Text(l10n.formClipsCancel)),
              ],
            ),
            LinearProgressIndicator(value: _progress),
          ],
          const SizedBox(height: AppSpace.s12),
        ],
        for (final clip in d.clips)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: AppSpace.s8),
            child: SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.movie_outlined, color: r.primaryInk),
                      const SizedBox(width: AppSpace.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(clip.exercise.isEmpty ? l10n.formClipsUntitled : clip.exercise, style: text.titleSmall),
                            Text(
                              [
                                if (clip.createdAt != null) AppDates.date(context, clip.createdAt!),
                                if (clip.deletesOn != null) l10n.formClipsDeletesOn(AppDates.date(context, clip.deletesOn!)),
                              ].join(' · '),
                              style: text.bodySmall?.copyWith(color: r.muted),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.formClipsDelete,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(clip),
                      ),
                    ],
                  ),
                  if (clip.videoRemoved) ...[
                    const SizedBox(height: AppSpace.s8),
                    Text(l10n.formClipsVideoRemoved, style: text.bodySmall?.copyWith(color: r.muted)),
                  ],
                  if (clip.note.isNotEmpty) ...[const SizedBox(height: AppSpace.s8), Text(clip.note, style: text.bodyMedium)],
                  const SizedBox(height: AppSpace.s8),
                  if (clip.feedback != null)
                    CoachNoteCard(note: clip.feedback!)
                  else
                    Text(l10n.formClipsWaiting, style: text.labelMedium?.copyWith(color: r.muted)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ClipChoice {
  const _ClipChoice(this.source, this.exercise, this.note);

  final ImageSource source;
  final String exercise;
  final String note;
}

class _SendClipSheet extends StatefulWidget {
  const _SendClipSheet({required this.maxSeconds});

  final int maxSeconds;

  @override
  State<_SendClipSheet> createState() => _SendClipSheetState();
}

class _SendClipSheetState extends State<_SendClipSheet> {
  final _exercise = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _exercise.dispose();
    _note.dispose();
    super.dispose();
  }

  void _pick(ImageSource source) => Navigator.pop(context, _ClipChoice(source, _exercise.text.trim(), _note.text.trim()));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpace.gutter,
        0,
        AppSpace.gutter,
        AppSpace.s24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.formClipsSend, style: text.titleMedium),
          const SizedBox(height: AppSpace.s4),
          Text(l10n.formClipsSheetHint, style: text.bodySmall),
          const SizedBox(height: AppSpace.s8),
          const _CameraTips(),
          const SizedBox(height: AppSpace.s8),
          TextField(controller: _exercise, maxLength: 80, decoration: InputDecoration(labelText: l10n.formClipsExercise)),
          TextField(controller: _note, maxLength: 300, maxLines: 2, decoration: InputDecoration(labelText: l10n.formClipsNote)),
          const SizedBox(height: AppSpace.s8),
          FilledButton.icon(
            onPressed: () => _pick(ImageSource.camera),
            icon: const Icon(Icons.videocam_outlined),
            label: Text(l10n.formClipsRecord(widget.maxSeconds)),
          ),
          const SizedBox(height: AppSpace.s8),
          OutlinedButton.icon(
            onPressed: () => _pick(ImageSource.gallery),
            icon: const Icon(Icons.video_library_outlined),
            label: Text(l10n.formClipsChoose),
          ),
          const SizedBox(height: AppSpace.s8),
          Text(l10n.formClipsLimits(widget.maxSeconds, _maxMb), style: text.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// Which camera setting keeps a clip small (an iPhone minute at 1080p is ~85 MB raw), and how to film it.
class _CameraTips extends StatelessWidget {
  const _CameraTips();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    return Card(
      margin: EdgeInsets.zero,
      child: ExpansionTile(
        leading: const Icon(Icons.tips_and_updates_outlined),
        title: Text(l10n.formClipsTipsTitle, style: text.titleSmall),
        childrenPadding: const EdgeInsetsDirectional.fromSTEB(AppSpace.s16, 0, AppSpace.s16, AppSpace.s12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(ios ? l10n.formClipsTipsIos : l10n.formClipsTipsAndroid, style: text.bodySmall),
          const SizedBox(height: AppSpace.s8),
          Text(l10n.formClipsTipsFraming, style: text.bodySmall),
        ],
      ),
    );
  }
}
