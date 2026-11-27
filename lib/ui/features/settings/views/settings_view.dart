import 'package:flutter/material.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/sound_service.dart';
import '../../../../domain/models/app_settings.dart';
import '../../../../domain/models/quiz_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tactile_button.dart';

/// Settings tab: global audio toggle, default race speed, round length,
/// PC keyboard hints toggle, offline progress reset, and app info.
class SettingsView extends StatelessWidget {
  SettingsView({
    super.key,
    required this.progressRepository,
    SoundService? soundService,
  }) : _soundService = soundService ?? createDefaultSoundService();

  final ProgressRepository progressRepository;
  final SoundService _soundService;

  Future<void> _confirmReset(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: TabulandoColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Reiniciar progresso?',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          content: const Text(
            'Isso zera o XP, estrelas, medalhas e o visual do Patinho salvos neste aparelho (útil quando outro aluno for jogar).',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: TabulandoColors.coralRed,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Zerar tudo'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await progressRepository.resetProgress();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Progresso zerado! Pronto para começar de novo 🦆'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: progressRepository,
      builder: (BuildContext context, _) {
        final AppSettings settings = progressRepository.progress.settings;

        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                children: <Widget>[
                  const Text(
                    'Configurações',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: TabulandoColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ajuste os sons, o ritmo do Modo Corrida e as preferências deste aparelho.',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: TabulandoColors.mutedInk,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Audio & Controls Section
                  _SettingsSectionCard(
                    title: 'Som e Controles',
                    icon: Icons.volume_up_rounded,
                    iconColor: TabulandoColors.skyBlue,
                    child: Column(
                      children: <Widget>[
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: TabulandoColors.meadowGreen,
                          title: const Text(
                            'Efeitos sonoros',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: TabulandoColors.ink,
                            ),
                          ),
                          subtitle: const Text(
                            'Sons alegres ao acertar, combos e alerta suave ao errar',
                          ),
                          value: settings.soundEnabled,
                          onChanged: (bool value) async {
                            await progressRepository.updateSettings(
                              settings.copyWith(soundEnabled: value),
                            );
                            if (value) {
                              _soundService.playCorrect(combo: 2);
                            }
                          },
                        ),
                        const Divider(height: 16),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: TabulandoColors.meadowGreen,
                          title: const Text(
                            'Atalhos de teclado (1 a 4)',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: TabulandoColors.ink,
                            ),
                          ),
                          subtitle: const Text(
                            'Mostra os números 1–4 nos cartões do Modo Corrida (ótimo no PC)',
                          ),
                          value: settings.showKeyboardHints,
                          onChanged: (bool value) {
                            progressRepository.updateSettings(
                              settings.copyWith(showKeyboardHints: value),
                            );
                          },
                        ),
                        if (settings.soundEnabled) ...<Widget>[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TactileButton.sky(
                              label: 'Testar som 🎵',
                              minHeight: 44,
                              onPressed: () =>
                                  _soundService.playCorrect(combo: 3),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Race Mode Preferences Section
                  _SettingsSectionCard(
                    title: 'Padrão do Modo Corrida',
                    icon: Icons.bolt_rounded,
                    iconColor: TabulandoColors.tangerine,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Velocidade padrão do cronômetro',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: TabulandoColors.ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: QuizSpeed.values.map((QuizSpeed item) {
                            final bool active = item == settings.defaultSpeed;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: item == QuizSpeed.turbo ? 0 : 8,
                                ),
                                child: TactileSurface(
                                  onTap: () => progressRepository.updateSettings(
                                    settings.copyWith(defaultSpeed: item),
                                  ),
                                  backgroundColor: active
                                      ? TabulandoColors.softYellow
                                      : TabulandoColors.canvas,
                                  borderColor: active
                                      ? TabulandoColors.duckYellowRim
                                      : TabulandoColors.cardOutline,
                                  rimColor: active
                                      ? TabulandoColors.duckYellowRim
                                      : TabulandoColors.cardRim,
                                  borderRadius: 14,
                                  rimHeight: 3,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 6,
                                  ),
                                  child: Column(
                                    children: <Widget>[
                                      Text(
                                        item.label,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                          color: TabulandoColors.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.subtitle,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: TabulandoColors.mutedInk,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Quantidade de perguntas por corrida',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: TabulandoColors.ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children:
                              AppSettings.allowedRoundLengths.map((int count) {
                            final bool active =
                                count == settings.questionsPerRound;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: count == 15 ? 0 : 8,
                                ),
                                child: TactileSurface(
                                  key: ValueKey<String>('round_count_$count'),
                                  onTap: () => progressRepository.updateSettings(
                                    settings.copyWith(questionsPerRound: count),
                                  ),
                                  backgroundColor: active
                                      ? TabulandoColors.softMint
                                      : TabulandoColors.canvas,
                                  borderColor: active
                                      ? TabulandoColors.meadowGreen
                                      : TabulandoColors.cardOutline,
                                  rimColor: active
                                      ? TabulandoColors.meadowGreenRim
                                      : TabulandoColors.cardRim,
                                  borderRadius: 14,
                                  rimHeight: 3,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 8,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '$count contas',
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w900,
                                        color: active
                                            ? TabulandoColors.meadowGreenRim
                                            : TabulandoColors.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Offline Data & About Section
                  _SettingsSectionCard(
                    title: 'Dados do Aparelho & Sobre',
                    icon: Icons.info_outline_rounded,
                    iconColor: TabulandoColors.violet,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Tabulando v1.0 • Modo Offline',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                            color: TabulandoColors.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Seu progresso, medalhas e o visual do Patinho ficam salvos direto neste dispositivo sem precisar de login.',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: TabulandoColors.mutedInk,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TactileButton.secondary(
                          label: 'Reiniciar progresso local',
                          icon: Icons.refresh_rounded,
                          onPressed: () => _confirmReset(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SettingsSectionCard extends StatelessWidget {
  const _SettingsSectionCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: TabulandoColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: TabulandoColors.cardOutline, width: 2),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: TabulandoColors.cardRim,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, color: iconColor, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: TabulandoColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
