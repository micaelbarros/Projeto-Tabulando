# AGENTS.md — Projeto Tabulando

## Visão Geral
**Tabulando** é um aplicativo educacional lúdico de matemática em **Flutter** (Android APK + PC Web/Windows), estrelado pelo **Pato mascote**, criado para ensinar matemática do **Ensino Fundamental** ao **Ensino Médio** de forma divertida e gamificada.

Consulte [SPEC.md](./SPEC.md) para requisitos completos e [DESIGN.md](./DESIGN.md) para o sistema visual.

## Skills Ativas neste Projeto
As skills selecionadas estão instaladas localmente em `.agents/skills/` (junto às skills oficiais do plugin **Dart e Flutter**):
- **Flutter & Mobile:** `flutter-expert`, `mobile-design`, `android-dev`
- **Design & UX:** `ui-ux-pro-max`, `stitch-ui-design`, `design-md`, `design-spells`
- **Qualidade & Fluxo:** `spec-driven-development`, `systematic-debugging`, `verification-before-completion`

## Regras de Arquitetura e Código
1. **Camadas (MVVM + Repository):** mantenha `lib/data`, `lib/domain` e `lib/ui` estritamente separados.
2. **Responsividade obrigatória:** todo ecrã deve funcionar bem em mobile (`~390px`) e PC (`>=900px`) usando `LayoutBuilder` e `ConstrainedBox`.
3. **Tom pedagógico:** linguagem em **pt-BR**, alegre e encorajadora. Erros nunca devem punir ou desmotivar o aluno; sempre mostrar a resposta certa de forma acolhedora.
4. **Escalabilidade curricular:** toda lógica de questões deve respeitar abstrações genéricas (`MathQuestion`, `EducationTrack`) para facilitar futuros módulos do Fundamental II e Ensino Médio.
5. **Commits incrementais:** faça commits pequenos e organizados em Conventional Commits ao concluir cada marco.
6. **Validação obrigatória:** rode `dart analyze` e `flutter test` antes de finalizar qualquer entrega.
