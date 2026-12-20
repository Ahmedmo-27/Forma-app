import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../state/session_scope.dart';
import '../theme/app_tokens.dart';
import '../theme/forma_roles.dart';
import '../ui/ui.dart';
import 'tour_catalog.dart';
import 'tour_controller.dart';

/// Searchable list of the tours this gym's app has. [only] narrows it to the
/// tours of one screen (the `?` button with more than one tour).
class HelpPage extends StatefulWidget {
  const HelpPage({super.key, this.only});
  final List<String>? only;

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  String _query = '';
  Set<String> _done = const {};

  @override
  void initState() {
    super.initState();
    TourController.instance.completed().then((d) {
      if (mounted) setState(() => _done = d);
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final l10n = context.l10n;
    final r = FormaRoles.of(context);
    final q = _query.trim().toLowerCase();
    final list = availableScenarios(session.appConfig, session.profile).where((s) {
      if (widget.only != null && !widget.only!.contains(s.id)) return false;
      if (q.isEmpty) return true;
      return '${s.title(l10n)} ${s.subtitle(l10n)} ${sectionLabel(l10n, s.section)}'.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.helpTitle)),
      body: PageWidth(child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.gutter, AppSpace.s8, AppSpace.gutter, AppSpace.s32),
        children: [
          if (widget.only == null)
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l10n.helpSearch),
            ),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpace.s32),
              child: Text(
                l10n.helpNoResults,
                textAlign: TextAlign.center,
                style: TextStyle(color: r.muted),
              ),
            ),
          for (final section in TourSection.values)
            if (list.any((s) => s.section == section))
              ListGroup(
                header: sectionLabel(l10n, section),
                children: [
                  for (final s in list.where((s) => s.section == section))
                    ListRow(
                      icon: _done.contains(s.id) ? Icons.check_circle_outline : Icons.play_circle_outline,
                      iconColor: _done.contains(s.id) ? r.success : r.primaryInk,
                      title: s.title(l10n),
                      subtitle: s.subtitle(l10n),
                      onTap: () => TourController.instance.start(s.id),
                    ),
                ],
              ),
        ],
      )),
    );
  }
}

/// App bar `?`: the first tab (Home, or Welcome for guests) opens every tour.
/// Elsewhere one tour starts at once, several open a short list.
/// Give it a key only at a call site that is mounted once (see TourKeys).
class HelpButton extends StatelessWidget {
  const HelpButton({super.key, required this.tab});

  /// Shell tab id whose tours to offer.
  final String tab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return IconButton(
      tooltip: l10n.helpTitle,
      icon: const Icon(Icons.help_outline),
      onPressed: () {
        final session = SessionScope.read(context);
        final showAll = tab == resolveTab(session.appConfig, 'home')!.$1;
        final ids = [
          for (final s in availableScenarios(session.appConfig, session.profile))
            if (!showAll && s.tabsFor(session.appConfig, session.profile).contains(tab)) s.id,
        ];
        if (ids.length == 1) {
          TourController.instance.start(ids.single);
          return;
        }
        // Home, or no tour for this screen yet: show everything.
        Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => HelpPage(only: ids.isEmpty ? null : ['app-overview', ...ids])));
      },
    );
  }
}
