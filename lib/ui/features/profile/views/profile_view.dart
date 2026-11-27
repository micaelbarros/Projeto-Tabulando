import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/achievement.dart';
import '../../../../domain/models/duck_customization.dart';
import '../../../../domain/models/student_progress.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/duck_mascot.dart';
import '../../../core/widgets/gamified_widgets.dart';
import '../../../core/widgets/tactile_button.dart';

enum _WardrobeCategory {
  hats('Chapéus', '🎩'),
  outfits('Roupas', '👕'),
  accessories('Acessórios', '🕶️'),
  backdrops('Aro/Cor', '🎨');

  const _WardrobeCategory(this.label, this.emoji);
  final String label;
  final String emoji;
}

/// Profile tab: live Duck wardrobe customizer (hats, outfits, glasses,
/// backdrop colors), student nickname, level/XP summary, and earned medals.
class ProfileView extends StatefulWidget {
  const ProfileView({
    super.key,
    required this.progressRepository,
  });

  final ProgressRepository progressRepository;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  _WardrobeCategory _category = _WardrobeCategory.hats;
  DuckMood _previewMood = DuckMood.happy;
  final Random _random = Random();

  Future<void> _editNameDialog(BuildContext context, String currentName) async {
    final TextEditingController controller =
        TextEditingController(text: currentName);
    final String? saved = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: TabulandoColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Nome do seu Patinho',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          content: TextField(
            controller: controller,
            maxLength: 20,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: 'Ex.: Lucas, Sofia, Quack...',
              filled: true,
              fillColor: TabulandoColors.canvas,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onSubmitted: (String value) =>
                Navigator.of(dialogContext).pop(value),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: TabulandoColors.meadowGreen,
              ),
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text),
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );
    controller.dispose();

    if (saved != null) {
      await widget.progressRepository.updateStudentName(saved);
    }
  }

  void _randomizeLook() {
    final DuckCustomization randomStyle = DuckCustomization(
      hat: DuckHat.values[_random.nextInt(DuckHat.values.length)],
      outfit: DuckOutfit.values[_random.nextInt(DuckOutfit.values.length)],
      accessory:
          DuckAccessory.values[_random.nextInt(DuckAccessory.values.length)],
      backdrop:
          DuckBackdrop.values[_random.nextInt(DuckBackdrop.values.length)],
    );
    widget.progressRepository.updateDuckStyle(randomStyle);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.progressRepository,
      builder: (BuildContext context, _) {
        final StudentProgress progress = widget.progressRepository.progress;
        final DuckCustomization style = progress.duckStyle;
        final int unlockedCount = progress.unlockedAchievementIds.length;

        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Expanded(
                        child: Text(
                          'Meu Perfil & Patinho',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: TabulandoColors.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TactileButton.secondary(
                        label: 'Sortear 🎲',
                        minHeight: 44,
                        onPressed: _randomizeLook,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Hero Wardrobe Stage + Student Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Color(style.backdrop.tintValue),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: Color(style.backdrop.colorValue)
                            .withValues(alpha: 0.65),
                        width: 2.5,
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Color(style.backdrop.colorValue)
                              .withValues(alpha: 0.35),
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints box) {
                        final bool wide = box.maxWidth >= 560;
                        final Widget previewStage = Column(
                          children: <Widget>[
                            DuckMascot(
                              mood: _previewMood,
                              size: 144,
                              customization: style,
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              alignment: WrapAlignment.center,
                              children: <Widget>[
                                _MoodPill(
                                  label: 'Feliz',
                                  selected: _previewMood == DuckMood.happy,
                                  onTap: () => setState(
                                    () => _previewMood = DuckMood.happy,
                                  ),
                                ),
                                _MoodPill(
                                  label: 'Vitória',
                                  selected:
                                      _previewMood == DuckMood.celebrating,
                                  onTap: () => setState(
                                    () => _previewMood = DuckMood.celebrating,
                                  ),
                                ),
                                _MoodPill(
                                  label: 'Pensando',
                                  selected: _previewMood == DuckMood.thinking,
                                  onTap: () => setState(
                                    () => _previewMood = DuckMood.thinking,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );

                        final Widget infoPanel = Column(
                          crossAxisAlignment: wide
                              ? CrossAxisAlignment.start
                              : CrossAxisAlignment.center,
                          children: <Widget>[
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Flexible(
                                  child: Text(
                                    progress.studentName,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                      color: TabulandoColors.ink,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_rounded,
                                    size: 20,
                                    color: TabulandoColors.skyBlueRim,
                                  ),
                                  tooltip: 'Editar nome',
                                  onPressed: () => _editNameDialog(
                                    context,
                                    progress.studentName,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: TabulandoColors.cardOutline,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                'Nível ${progress.level} • ${progress.rankTitle}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: TabulandoColors.tangerineRim,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            GlossyProgressBar(
                              value: progress.levelProgress,
                              height: 12,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${progress.totalXp} XP total • ${progress.xpIntoLevel}/250 XP para o próximo nível',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: TabulandoColors.mutedInk,
                                fontFeatures: TabulandoTheme.tabularFigures,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: wide
                                  ? WrapAlignment.start
                                  : WrapAlignment.center,
                              children: <Widget>[
                                StatChip(
                                  icon: Icons.star_rounded,
                                  label:
                                      '${progress.totalStars}/${progress.maxTableStars} estrelas',
                                  accentColor: TabulandoColors.duckYellowRim,
                                  backgroundColor: Colors.white,
                                  borderColor: const Color(0xFFFFE082),
                                ),
                                StatChip(
                                  icon: Icons.check_circle_rounded,
                                  label:
                                      '${progress.totalCorrectAnswers} acertos',
                                  accentColor: TabulandoColors.meadowGreen,
                                  backgroundColor: Colors.white,
                                  borderColor: const Color(0xFFB7F0A5),
                                ),
                              ],
                            ),
                          ],
                        );

                        if (wide) {
                          return Row(
                            children: <Widget>[
                              previewStage,
                              const SizedBox(width: 24),
                              Expanded(child: infoPanel),
                            ],
                          );
                        }
                        return Column(
                          children: <Widget>[
                            previewStage,
                            const SizedBox(height: 16),
                            infoPanel,
                          ],
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 22),
                  const Text(
                    'Guarda-Roupa do Patinho',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: TabulandoColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Escolha chapéus, roupas, óculos e cores — seu Patinho usa o visual em todo o app!',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: TabulandoColors.mutedInk,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Category selector pills
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _WardrobeCategory.values
                        .map((_WardrobeCategory cat) {
                      final bool selected = cat == _category;
                      return TactileSurface(
                        onTap: () => setState(() => _category = cat),
                        backgroundColor: selected
                            ? TabulandoColors.skyBlue
                            : TabulandoColors.surface,
                        borderColor: selected
                            ? TabulandoColors.skyBlueRim
                            : TabulandoColors.cardOutline,
                        rimColor: selected
                            ? TabulandoColors.skyBlueRim
                            : TabulandoColors.cardRim,
                        borderRadius: 16,
                        rimHeight: 3,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Text(
                          '${cat.emoji} ${cat.label}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: selected
                                ? Colors.white
                                : TabulandoColors.ink,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Category options grid
                  _buildWardrobeGrid(style),

                  const SizedBox(height: 26),
                  Text(
                    'Medalhas ($unlockedCount/${Achievement.catalog.length})',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: TabulandoColors.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: Achievement.catalog.length,
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 290,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 118,
                    ),
                    itemBuilder: (BuildContext context, int index) {
                      final Achievement badge = Achievement.catalog[index];
                      final bool unlocked =
                          progress.unlockedAchievementIds.contains(badge.id);
                      final Color accent = Color(badge.colorValue);

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: unlocked
                              ? TabulandoColors.surface
                              : TabulandoColors.canvas,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: unlocked
                                ? accent.withValues(alpha: 0.6)
                                : TabulandoColors.cardOutline,
                            width: 2,
                          ),
                          boxShadow: unlocked
                              ? <BoxShadow>[
                                  BoxShadow(
                                    color: accent.withValues(alpha: 0.35),
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : const <BoxShadow>[],
                        ),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 50,
                              height: 50,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: unlocked
                                    ? accent.withValues(alpha: 0.18)
                                    : TabulandoColors.cardOutline,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Opacity(
                                opacity: unlocked ? 1.0 : 0.4,
                                child: Text(
                                  badge.emoji,
                                  style: const TextStyle(fontSize: 24),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          badge.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w900,
                                            color: unlocked
                                                ? TabulandoColors.ink
                                                : TabulandoColors.mutedInk,
                                          ),
                                        ),
                                      ),
                                      if (unlocked)
                                        const Icon(
                                          Icons.check_circle_rounded,
                                          size: 18,
                                          color: TabulandoColors.meadowGreen,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    badge.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: TabulandoColors.mutedInk,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWardrobeGrid(DuckCustomization style) {
    final List<Widget> tiles = switch (_category) {
      _WardrobeCategory.hats => DuckHat.values.map((DuckHat hat) {
          return _WardrobeItemTile(
            key: ValueKey<String>('hat_${hat.name}'),
            emoji: hat.emoji,
            label: hat.label,
            selected: style.hat == hat,
            onTap: () => widget.progressRepository
                .updateDuckStyle(style.copyWith(hat: hat)),
          );
        }).toList(),
      _WardrobeCategory.outfits => DuckOutfit.values.map((DuckOutfit outfit) {
          return _WardrobeItemTile(
            key: ValueKey<String>('outfit_${outfit.name}'),
            emoji: outfit.emoji,
            label: outfit.label,
            selected: style.outfit == outfit,
            onTap: () => widget.progressRepository
                .updateDuckStyle(style.copyWith(outfit: outfit)),
          );
        }).toList(),
      _WardrobeCategory.accessories =>
        DuckAccessory.values.map((DuckAccessory acc) {
          return _WardrobeItemTile(
            key: ValueKey<String>('acc_${acc.name}'),
            emoji: acc.emoji,
            label: acc.label,
            selected: style.accessory == acc,
            onTap: () => widget.progressRepository
                .updateDuckStyle(style.copyWith(accessory: acc)),
          );
        }).toList(),
      _WardrobeCategory.backdrops =>
        DuckBackdrop.values.map((DuckBackdrop backdrop) {
          return _WardrobeItemTile(
            key: ValueKey<String>('backdrop_${backdrop.name}'),
            colorSwatch: Color(backdrop.colorValue),
            label: backdrop.label,
            selected: style.backdrop == backdrop,
            onTap: () => widget.progressRepository
                .updateDuckStyle(style.copyWith(backdrop: backdrop)),
          );
        }).toList(),
    };

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: MediaQuery.sizeOf(context).width >= 680 ? 3 : 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.05,
      children: tiles,
    );
  }
}

class _MoodPill extends StatelessWidget {
  const _MoodPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? TabulandoColors.ink : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? TabulandoColors.ink : TabulandoColors.cardOutline,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: selected ? Colors.white : TabulandoColors.ink,
          ),
        ),
      ),
    );
  }
}

class _WardrobeItemTile extends StatelessWidget {
  const _WardrobeItemTile({
    super.key,
    this.emoji,
    this.colorSwatch,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String? emoji;
  final Color? colorSwatch;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TactileSurface(
      onTap: onTap,
      backgroundColor:
          selected ? TabulandoColors.softMint : TabulandoColors.surface,
      borderColor:
          selected ? TabulandoColors.meadowGreen : TabulandoColors.cardOutline,
      rimColor:
          selected ? TabulandoColors.meadowGreenRim : TabulandoColors.cardRim,
      borderRadius: 18,
      rimHeight: 3,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: <Widget>[
          if (colorSwatch != null)
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: colorSwatch,
                shape: BoxShape.circle,
                border: Border.all(color: TabulandoColors.ink, width: 2),
              ),
            )
          else
            Text(emoji ?? '🦆', style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w900,
                color: selected
                    ? TabulandoColors.meadowGreenRim
                    : TabulandoColors.ink,
              ),
            ),
          ),
          if (selected)
            const Icon(
              Icons.check_circle_rounded,
              size: 20,
              color: TabulandoColors.meadowGreen,
            ),
        ],
      ),
    );
  }
}
