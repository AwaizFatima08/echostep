import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/content.dart';
import '../../core/lessons.dart';
import '../../core/theme.dart';
import '../../models/child.dart';
import '../../services/services.dart';
import '../../widgets/characters.dart';
import '../../widgets/effects.dart';
import '../../widgets/kid_widgets.dart';
import '../../widgets/parent_gate.dart';
import '../animals/animal_friends_view.dart';
import '../pitch/pitch_slide_view.dart';
import '../turns/echo_turns_view.dart';
import '../cards/card_wall_view.dart';
import '../parent/parent_zone_view.dart';
import '../safari/safari_map_view.dart';
import '../steps/path_view.dart';
import '../spark/sound_spark_view.dart';

/// Main hub (PDD Screen 2): three big cards and the grown-ups' lock.
class HubView extends StatefulWidget {
  const HubView({super.key});

  @override
  State<HubView> createState() => _HubViewState();
}

class _HubViewState extends State<HubView> {
  bool _greeted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _greet());
  }

  void _greet() {
    if (!mounted || _greeted) return;
    _greeted = true;
    final s = Services.of(context);
    s.sound.music(true);
    final c = s.store.active;
    if (c != null) s.speech.prompt('Hi ${c.displayName}! Let\'s play!');
  }

  Future<void> _open(Widget page) async {
    final s = Services.of(context);
    await s.speech.hush();
    if (!mounted) return;
    await Navigator.of(context).push(fadeRoute(page));
    if (!mounted) return;
    s.sound.music(true);
    setState(() {});
  }

  Future<void> _parentZone() async {
    final s = Services.of(context);
    unawaited(s.speech.hush());
    if (!await showParentGate(context) || !mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ParentZoneView()));
    if (!mounted) return;
    s.applySettings();
    // The grown-up may have removed every child or signed out.
    if (!s.store.isSetUp) return;
    setState(() {});
  }

  Future<void> _pickChild() async {
    final s = Services.of(context);
    if (s.store.children.length < 2) return;
    final picked = await showModalBottomSheet<ChildProfile>(
      context: context,
      backgroundColor: ES.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(ES.radius))),
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: [
              for (final ch in s.store.children)
                BouncyButton(
                  label: ch.displayName,
                  onTap: () => Navigator.pop(c, ch),
                  child: SizedBox(
                    width: 120,
                    child: Column(
                      children: [
                        BuddyFace(pip: ch.buddy == Buddy.pip, size: 90),
                        Text(
                          ch.displayName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    s.store.active = picked;
    s.applySettings();
    setState(() {});
    s.speech.prompt('Hi ${picked.displayName}!');
  }

  @override
  Widget build(BuildContext context) {
    final s = Services.of(context);
    final c = s.store.active;
    if (c == null) {
      // Every child was removed from the Parent Zone: back to setup.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
      });
      return const Scaffold();
    }
    final next = c.suggestedTarget;
    return Scaffold(
      body: Backdrop(
        calm: c.settings.calmMode,
        scene: Scenes.hub,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: BouncyButton(
                        label: 'Hi ${c.displayName}',
                        sound: false,
                        onTap: s.store.children.length > 1 ? _pickChild : null,
                        child: Row(
                          children: [
                            BuddyFace(pip: c.buddy == Buddy.pip, size: 64),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Hi, ${c.displayName}!',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                              ),
                            ),
                            if (s.store.children.length > 1)
                              const Icon(Icons.swap_horiz_rounded, color: ES.muted, size: 28),
                          ],
                        ),
                      ),
                    ),
                    RoundButton(
                      key: const ValueKey('parent-lock'),
                      icon: Icons.lock_rounded,
                      label: 'Parent Zone (for grown-ups)',
                      size: 60,
                      color: ES.lilac,
                      onTap: _parentZone,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _StepsBanner(child: c, onTap: () => _open(const PathView())),
                const SizedBox(height: 12),
                // Six activities in two columns; the grid scrolls on short phones.
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final cardH = ((box.maxHeight - 14) / 2).clamp(150.0, 210.0);
                      return GridView.count(
                        key: const ValueKey('hub-grid'),
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: ((box.maxWidth - 14) / 2) / cardH,
                        padding: const EdgeInsets.only(bottom: 8),
                        children: [
                          _HubCard(
                            key: const ValueKey('hub-spark'),
                            color: ES.coral,
                            title: 'Sound Spark',
                            subtitle: 'Make sound, see magic!',
                            art: const Milo(size: 110, awake: 0, glow: 0.25),
                            onTap: () => _open(const SoundSparkView()),
                          ),
                          _HubCard(
                            key: const ValueKey('hub-safari'),
                            color: ES.turquoise,
                            title: 'Echo Safari',
                            subtitle: 'Help Pip say "${next.label}"!',
                            art: Pip(size: 100, shape: next.releaseMouth ?? next.mouth),
                            onTap: () => _open(const SafariMapView()),
                          ),
                          _HubCard(
                            key: const ValueKey('hub-cards'),
                            color: ES.sunshine,
                            title: 'My Cards',
                            subtitle: 'Tap a picture to talk',
                            art: const _CardFan(),
                            onTap: () => _open(const CardWallView()),
                          ),
                          _HubCard(
                            key: const ValueKey('hub-animals'),
                            color: ES.mint,
                            title: 'Animal Friends',
                            subtitle: 'Moo, baa, meow!',
                            art: Image.asset(animals.first.asset, width: 100, height: 100),
                            onTap: () => _open(const AnimalFriendsView()),
                          ),
                          _HubCard(
                            key: const ValueKey('hub-turns'),
                            color: ES.lilac,
                            title: 'Echo Turns',
                            subtitle: 'Pip, then you!',
                            art: const Milo(size: 100, awake: 1, glow: 0.2),
                            onTap: () => _open(const EchoTurnsView()),
                          ),
                          _HubCard(
                            key: const ValueKey('hub-pitch'),
                            color: ES.peach,
                            title: 'Pitch Slide',
                            subtitle: 'Sing high, sing low',
                            art: const Pip(size: 100, shape: MouthShape.ah, glow: 0.4),
                            onTap: () => _open(const PitchSlideView()),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HubCard extends StatelessWidget {
  const _HubCard({
    super.key,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.art,
    required this.onTap,
  });
  final Color color;
  final String title, subtitle;
  final Widget art;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BouncyButton(
      label: title,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: ES.card,
          borderRadius: BorderRadius.circular(ES.radius + 4),
          border: Border.all(color: color, width: 4),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.25), blurRadius: 18)],
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [color.withValues(alpha: 0.22), ES.card],
          ),
        ),
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        child: Column(
          children: [
            Expanded(
              flex: 5,
              child: FittedBox(fit: BoxFit.scaleDown, child: art),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: color),
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, height: 1.2),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three AAC cards fanned out, for the hub.
class _CardFan extends StatelessWidget {
  const _CardFan();

  @override
  Widget build(BuildContext context) {
    final pics = [cardById('ball')!, cardById('more')!, cardById('milk')!];
    return SizedBox(
      width: 170,
      height: 130,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (var i = 0; i < 3; i++)
            Transform.translate(
              offset: Offset((i - 1) * 42.0, (i - 1).abs() * 8.0),
              child: Transform.rotate(
                angle: (i - 1) * 0.22,
                child: Container(
                  width: 78,
                  height: 96,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: ES.cream,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 3))],
                  ),
                  child: Image.asset(pics[i].asset),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// My Steps (v1.2): the guided path, above the free-play grid. Shows the
/// next lesson so the routine is one tap away.
class _StepsBanner extends StatelessWidget {
  const _StepsBanner({required this.child, required this.onTap});
  final ChildProfile child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final next = nextLesson(child.lessonsDone);
    final ch = chapterOf(next);
    final finished = lessonsFinished(child.lessonsDone);
    return BouncyButton(
      label: 'My Steps: ${next.title}',
      onTap: onTap,
      child: Container(
        key: const ValueKey('hub-steps'),
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(ES.radius + 4),
          border: Border.all(color: ES.sunshine, width: 4),
          boxShadow: [BoxShadow(color: ES.sunshine.withValues(alpha: 0.25), blurRadius: 18)],
          gradient: LinearGradient(colors: [ch.color.withValues(alpha: 0.35), ES.card]),
        ),
        child: Row(
          children: [
            // Three stepping stones: how far through the path.
            for (var i = 0; i < 3; i++)
              Container(
                width: 22,
                height: 22,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: finished * 3 > i * allLessons.length ? ES.sunshine : ES.canvasDeep,
                  border: Border.all(color: ES.sunshine, width: 2),
                ),
              ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'My Steps',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: ES.sunshine),
                  ),
                  Text(
                    'Next: ${next.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 17),
                  ),
                ],
              ),
            ),
            const Icon(Icons.play_circle_fill_rounded, size: 48, color: ES.sunshine),
          ],
        ),
      ),
    );
  }
}
