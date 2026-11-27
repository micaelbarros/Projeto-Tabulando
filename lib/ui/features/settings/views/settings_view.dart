import 'package:flutter/material.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/sound_service.dart';
import '../../../../domain/models/app_settings.dart';
import '../../../../domain/models/quiz_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tactile_button.dart';

/// Settings tab: Dark Mode selector, Accessibility controls (text size, high
/// contrast, reduced motion, calm no-timer mode), audio, race defaults, and reset.
class SettingsView extends StatelessWidget {
  SettingsView({
    super.key,
    required this.progressRepository,
    SoundService? soundService,
  }) : _soundService = soundService ?? createDefaultSoundService();

  final ProgressRepository progressRepository;
  final SoundService _soundService;

  Future<void> _confirmReset(BuildContext context) async {
    final TabulandoPalette pal = TabulandoPalette.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: pal.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: pal.cardOutline, width: pal.borderWidth),
          ),
          title: Text(
            'Reiniciar progresso?',
            style: TextStyle(fontWeight: FontWeight.w900, color: pal.ink),
          ),
          content: Text(
            'Isso zera o XP, estrelas, medalhas e o visual do Patinho salvos neste aparelho (útil quando outro aluno for jogar).',
            style: TextStyle(color: pal.mutedInk),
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
    final TabulandoPalette pal = TabulandoPalette.of(context);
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
                  Text(
                    'Configurações',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: pal.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Personalize o tema escuro, acessibilidade, sons e ritmo do Modo Corrida.',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: pal.mutedInk,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Theme / Dark Mode Section
                  _SettingsSectionCard(
                    title: 'Aparência (Modo Escuro)',
                    icon: Icons.dark_mode_rounded,
                    iconColor: TabulandoColors.violet,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Escolha como o Tabulando aparece na tela',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: pal.mutedInk,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: AppThemePreference.values
                              .map((AppThemePreference pref) {
                            final bool active =
                                pref == settings.themePreference;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: pref == AppThemePreference.dark ? 0 : 8,
                                ),
                                child: TactileSurface(
                                  key: ValueKey<String>('theme_${pref.name}'),
                                  semanticLabel: 'Tema ${pref.label}',
                                  onTap: () => progressRepository.updateSettings(
                                    settings.copyWith(themePreference: pref),
                                  ),
                                  backgroundColor:
                                      active ? pal.softViolet : pal.canvas,
                                  borderColor: active
                                      ? TabulandoColors.violet
                                      : pal.cardOutline,
                                  rimColor: active
                                      ? TabulandoColors.violetRim
                                      : pal.cardRim,
                                  borderRadius: 14,
                                  rimHeight: 3,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 11,
                                    horizontal: 6,
                                  ),
                                  child: Column(
                                    children: <Widget>[
                                      Text(
                                        pref.emoji,
                                        style: const TextStyle(fontSize: 20),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        pref.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w900,
                                          color:
                                              active ? pal.violetText : pal.ink,
                                        ),
                                      ),
                                    ],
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

                  // Accessibility Section
                  _SettingsSectionCard(
                    title: 'Acessibilidade',
                    icon: Icons.accessibility_new_rounded,
                    iconColor: TabulandoColors.meadowGreen,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Tamanho das letras',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: pal.ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: AppTextScale.values.map((AppTextScale ts) {
                            final bool active = ts == settings.textScale;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: ts == AppTextScale.extraLarge ? 0 : 8,
                                ),
                                child: TactileSurface(
                                  key: ValueKey<String>('text_scale_${ts.name}'),
                                  semanticLabel: 'Tamanho de texto ${ts.label}',
                                  onTap: () => progressRepository.updateSettings(
                                    settings.copyWith(textScale: ts),
                                  ),
                                  backgroundColor:
                                      active ? pal.softMint : pal.canvas,
                                  borderColor: active
                                      ? TabulandoColors.meadowGreen
                                      : pal.cardOutline,
                                  rimColor: active
                                      ? TabulandoColors.meadowGreenRim
                                      : pal.cardRim,
                                  borderRadius: 14,
                                  rimHeight: 3,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 11,
                                    horizontal: 6,
                                  ),
                                  child: Column(
                                    children: <Widget>[
                                      Text(
                                        'Aa',
                                        style: TextStyle(
                                          fontSize: 14 * ts.scale,
                                          fontWeight: FontWeight.w900,
                                          color: active
                                              ? pal.greenText
                                              : pal.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        ts.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                          color: active
                                              ? pal.greenText
                                              : pal.mutedInk,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 10),
                        SwitchListTile(
                          key: const ValueKey<String>('switch_high_contrast'),
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: TabulandoColors.meadowGreen,
                          title: Text(
                            'Alto contraste',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: pal.ink,
                            ),
                          ),
                          subtitle: Text(
                            'Bordas mais fortes e cores mais nítidas para facilitar a leitura',
                            style: TextStyle(color: pal.mutedInk),
                          ),
                          value: settings.highContrast,
                          onChanged: (bool value) {
                            progressRepository.updateSettings(
                              settings.copyWith(highContrast: value),
                            );
                          },
                        ),
                        const Divider(height: 12),
                        SwitchListTile(
                          key: const ValueKey<String>('switch_reduce_motion'),
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: TabulandoColors.meadowGreen,
                          title: Text(
                            'Reduzir animações',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: pal.ink,
                            ),
                          ),
                          subtitle: Text(
                            'Diminui transições e movimentos na tela para maior conforto visual',
                            style: TextStyle(color: pal.mutedInk),
                          ),
                          value: settings.reduceMotion,
                          onChanged: (bool value) {
                            progressRepository.updateSettings(
                              settings.copyWith(reduceMotion: value),
                            );
                          },
                        ),
                        const Divider(height: 12),
                        SwitchListTile(
                          key: const ValueKey<String>('switch_calm_mode'),
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: TabulandoColors.meadowGreen,
                          title: Text(
                            'Modo Calmo (sem cronômetro)',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: pal.ink,
                            ),
                          ),
                          subtitle: Text(
                            'Desliga a contagem regressiva no Modo Corrida para responder sem pressão',
                            style: TextStyle(color: pal.mutedInk),
                          ),
                          value: settings.calmModeNoTimer,
                          onChanged: (bool value) {
                            progressRepository.updateSettings(
                              settings.copyWith(calmModeNoTimer: value),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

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
                          title: Text(
                            'Efeitos sonoros',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: pal.ink,
                            ),
                          ),
                          subtitle: Text(
                            'Sons alegres ao acertar, combos e alerta suave ao errar',
                            style: TextStyle(color: pal.mutedInk),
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
                          title: Text(
                            'Atalhos de teclado (1 a 4)',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: pal.ink,
                            ),
                          ),
                          subtitle: Text(
                            'Mostra os números 1–4 nos cartões do Modo Corrida (ótimo no PC)',
                            style: TextStyle(color: pal.mutedInk),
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
                        Text(
                          'Velocidade padrão do cronômetro',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: pal.ink,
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
                                  backgroundColor:
                                      active ? pal.softYellow : pal.canvas,
                                  borderColor: active
                                      ? TabulandoColors.duckYellowRim
                                      : pal.cardOutline,
                                  rimColor: active
                                      ? TabulandoColors.duckYellowRim
                                      : pal.cardRim,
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
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                          color: pal.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.subtitle,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: pal.mutedInk,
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
                        Text(
                          'Quantidade de perguntas por corrida',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: pal.ink,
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
                                  backgroundColor:
                                      active ? pal.softMint : pal.canvas,
                                  borderColor: active
                                      ? TabulandoColors.meadowGreen
                                      : pal.cardOutline,
                                  rimColor: active
                                      ? TabulandoColors.meadowGreenRim
                                      : pal.cardRim,
                                  borderRadius: 14,
                                  rimHeight: 3,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 8,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '$count contas',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w900,
                                        color: active ? pal.greenText : pal.ink,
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
                        Text(
                          'Tabulando v1.0 • Modo Offline',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                            color: pal.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Seu progresso, medalhas, acessibilidade e o visual do Patinho ficam salvos direto neste dispositivo sem precisar de login.',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: pal.mutedInk,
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
    final TabulandoPalette pal = TabulandoPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: pal.cardOutline, width: pal.borderWidth),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: pal.cardRim,
            offset: const Offset(0, 4),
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
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: pal.ink,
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
