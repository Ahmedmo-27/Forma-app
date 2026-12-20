import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/coaching_api.dart';
import '../../l10n/l10n.dart';
import '../../models/training.dart';
import '../../theme/app_tokens.dart';
import '../../ui/ui.dart';
import '../../widgets/action_feedback.dart';
import '../coaching/workout_card.dart';

/// Search the exercise library and pop with the one picked. The member's own recent exercises come first, so they can
/// log without a signal.
class ExercisePickerScreen extends StatefulWidget {
  const ExercisePickerScreen({super.key, required this.api, this.recent = const []});

  final CoachingApi api;
  final List<LibraryExercise> recent;

  @override
  State<ExercisePickerScreen> createState() => _ExercisePickerScreenState();
}

class _ExercisePickerScreenState extends State<ExercisePickerScreen> {
  String _query = '';
  Timer? _typing;
  List<LibraryExercise> _found = const [];
  int _page = 1;
  bool _more = false;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _search();
  }

  @override
  void dispose() {
    _typing?.cancel();
    super.dispose();
  }

  void _onTyped(String value) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 350), () {
      _query = value.trim();
      _search();
    });
  }

  Future<void> _search({int page = 1}) async {
    final query = _query;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await widget.api.searchExercises(query, page: page);
      // They typed on while this was loading.
      if (!mounted || query != _query) return;
      setState(() {
        _found = page == 1 ? res.exercises : [..._found, ...res.exercises];
        _page = page;
        _more = res.hasMore;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || query != _query) return;
      setState(() {
        if (page == 1) _found = const [];
        _error = e;
        _loading = false;
      });
    }
  }

  Widget _row(LibraryExercise e) {
    final l10n = context.l10n;
    return ListRow(
      title: e.name.of(l10n.localeName),
      subtitle: e.primaryMuscle == null ? null : l10n.coachingMuscleName(e.primaryMuscle!),
      trailing: ExerciseThumb(url: e.thumbnailUrl, size: AppSpace.s48),
      onTap: () => Navigator.of(context).pop(e),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final recent = _query.isEmpty ? widget.recent.take(8).toList() : const <LibraryExercise>[];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.trainingAddExercise)),
      body: PageWidth(child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s12, AppSpace.gutter, AppSpace.s32),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          TextField(
            decoration: InputDecoration(labelText: l10n.trainingSearchExercise, prefixIcon: const Icon(Icons.search)),
            textInputAction: TextInputAction.search,
            onChanged: _onTyped,
          ),
          if (recent.isNotEmpty) ListGroup(header: l10n.trainingRecentExercises, children: recent.map(_row).toList()),
          if (_found.isNotEmpty) ListGroup(header: l10n.trainingAllExercises, children: _found.map(_row).toList()),
          const SizedBox(height: AppSpace.s12),
          if (_loading)
            const Center(
              child: Padding(padding: EdgeInsetsDirectional.all(AppSpace.s16), child: CircularProgressIndicator()),
            )
          else if (_error != null)
            EmptyState(
              icon: Icons.cloud_off_outlined,
              message: actionErrorText(context, _error!),
              actionLabel: l10n.tryAgain,
              onAction: () => _search(page: _found.isEmpty ? 1 : _page + 1),
            )
          else if (_found.isEmpty)
            EmptyState(icon: Icons.search_off, message: l10n.trainingNoExercises)
          else if (_more)
            OutlinedButton(onPressed: () => _search(page: _page + 1), child: Text(l10n.trainingShowMore)),
        ],
      )),
    );
  }
}
