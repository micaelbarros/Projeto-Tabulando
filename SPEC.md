# Spec: Tabulando — Aplicativo Lúdico de Matemática

> Documento vivo de especificação técnica e pedagógica do **Projeto Tabulando**.

---

## 1. Objetivo

Construir um aplicativo educacional **lúdico, colorido e gamificado** (inspirado no Duolingo), estrelado pelo **Pato mascote**, para ajudar alunos a aprender e praticar matemática de forma divertida — começando pelo **Ensino Fundamental (Tabuada 1 a 10)** e estruturado desde o dia 1 em **Trilhas/Mundos modulares** para expandir até o **Ensino Médio**.

### Público-alvo
- **Fase 1 (MVP):** Alunos do Ensino Fundamental (uso em sala de aula e em casa, no celular Android via `.apk` e no PC via Web/Windows, 100% offline e sem login obrigatório).
- **Fases futuras:** Alunos do Fundamental II e Ensino Médio (frações, equações, funções, Bhaskara, trigonometria, logaritmos).

### Escopo do MVP (Fase 1 — Mundo da Tabuada)
1. **Tela Inicial / Trilha Lúdica (Home):**
   - Saudação do **Pato mascote** com balão motivador dinâmico.
   - Painel superior de gamificação: **XP total**, **Sequência (ofensiva/combo)** e **Estrelas conquistadas** (salvos localmente no aparelho).
   - Seleção das **Trilhas de Ensino** (*Ensino Fundamental* ativo + *Fundamental II* e *Ensino Médio* visíveis como "Em breve" para mostrar a evolução do app).
   - Grade interativa das **Tabuadas de 1 a 10** (e um botão especial **"Desafio Misto"**), cada card exibindo progresso (0 a 3 estrelas) e melhor pontuação.
2. **Modo Aprender (Explorar a Tabuada escolhida):**
   - Visualização clara e interativa da tabuada selecionada (`N × 1` até `N × 10`).
   - Ao tocar em qualquer linha (ex.: `2 × 6 = 12`), mostra uma **representação visual em blocos/patinhos agrupados** (`2 grupos de 6`) + destaque animado para fixação visual real (não só decoreba).
   - Opção de "Ocultar resultados" (modo flashcard rápido para auto-teste) e botão direto **"Partiu Desafio!"**.
3. **Modo Teste / Desafio (Quiz Gamificado com Cronômetro):**
   - Rodada de **10 perguntas aleatórias** (de uma tabuada específica ou do modo misto 1–10).
   - **4 alternativas** por pergunta, geradas com **distratores inteligentes** (ex.: para `2 × 6 = 12`, gera opções plausíveis próximas como `10`, `14`, `18`, nunca números repetidos ou absurdos).
   - **Cronômetro visual** por pergunta (barra animada que muda de verde → amarelo → vermelho, configurável entre *Tranquilo 15s*, *Normal 10s* e *Turbo 6s*).
   - **Pontuação dinâmica:** pontos base + bônus de velocidade + multiplicador de **combo** (acertos seguidos).
   - **Feedback imediato com o Pato mascote:**
     - Acerto: Pato comemora, confetes/brilho, `+XP` animado e som/feedback visual positivo.
     - Erro ou tempo esgotado: Pato incentiva com carinho (sem punição frustrante) e mostra a resposta certa com explicação visual rápida (`2 × 6 = 12`).
4. **Tela de Resultado & Recompensas:**
   - Pato comemorando com **1 a 3 estrelas** conforme desempenho (≥50% = 1★, ≥80% = 2★, 100% = 3★).
   - Resumo: XP ganho, taxa de acerto, maior combo e tempo médio.
   - Lista de **Revisão** das questões erradas (se houver) + botões **"Jogar de novo"** e **"Voltar para Tabuadas"**.
5. **Conquistas & Progresso (Offline):**
   - Medalhas desbloqueáveis (ex.: *Primeiro Quack*, *Mestre do Combo*, *Velocista*, *Tabuada Perfeita*, *Explorador Completo*).
   - Persistência local via `SharedPreferences` (funciona offline no Android, Web e Windows).

---

## 2. Tech Stack

- **Framework:** Flutter 3.x / Dart 3.x (null-safety, pattern matching, sealed classes/immutable models)
- **Plataformas Alvo:** Android (`.apk`), Web (PC estilo Duolingo) e Windows Desktop (`.exe`)
- **Arquitetura:** Camadas recomendadas Flutter (**UI MVVM + Domain + Data/Repositories + Services**) com `ChangeNotifier` + `ListenableBuilder`
- **Navegação:** `go_router` com suporte a URLs limpas na Web
- **Persistência Local (MVP Offline):** `shared_preferences`
- **Tipografia:** `google_fonts` (`Fredoka` para títulos lúdicos + `Nunito` para leitura clara) com fallback offline gracioso

---

## 3. Comandos Principais

```bash
# Instalar dependências
flutter pub get

# Análise estática e formatação
dart analyze
dart format --output=none --set-exit-if-changed .

# Testes unitários e de widgets
flutter test

# Rodar no navegador (versão PC Web)
flutter run -d chrome

# Build Web (produção / Vercel)
flutter build web --release

# Build Android APK
flutter build apk --release

# Build Windows Desktop
flutter build windows --release
```

---

## 4. Estrutura do Projeto

```text
lib/
├── main.dart                     # Entry point, DI simples e router
├── app.dart                      # MaterialApp.router + tema Tabulando
├── routing/
│   └── app_router.dart           # Rotas GoRouter (Home, Aprender, Quiz, Resultado, Conquistas)
├── data/
│   ├── repositories/
│   │   └── progress_repository.dart  # Fonte única de verdade do progresso do aluno
│   └── services/
│       └── local_storage_service.dart # Wrapper sobre SharedPreferences (JSON)
├── domain/
│   ├── models/
│   │   ├── education_track.dart      # Trilhas (Fundamental I, II, Médio — escalabilidade)
│   │   ├── math_question.dart        # Modelo genérico de questão (reutilizável no Ensino Médio)
│   │   ├── quiz_config.dart          # Dificuldade/tempo e escopo (tabuada única ou mista)
│   │   ├── quiz_result.dart          # Resultado da rodada, estrelas, acertos e revisão
│   │   ├── student_progress.dart     # XP, streak, recordes por tabuada, medalhas
│   │   └── achievement.dart          # Conquistas/medalhas desbloqueáveis
│   └── use_cases/
│       └── multiplication_generator.dart # Gerador aleatório + distratores pedagógicos inteligentes
└── ui/
    ├── core/
    │   ├── theme/
    │   │   └── app_theme.dart        # Tokens do DESIGN.md (cores, bordas 3D, tipografia)
    │   └── widgets/
    │       ├── duck_mascot.dart      # Widget do Pato com animações de estado e balão de fala
    │       ├── tactile_button.dart   # Botão 3D estilo Duolingo com feedback tátil
    │       ├── adaptive_scaffold.dart# Layout responsivo (Sidebar PC / BottomNav Mobile)
    │       └── star_rating.dart      # Estrelinhas animadas
    └── features/
        ├── home/                     # Trilha, seleção de tabuada 1-10 e status do aluno
        ├── learn/                    # Modo Aprender interativo + visualização em blocos
        ├── quiz/                     # Modo Desafio cronometrado com 4 alternativas + combos
        └── achievements/             # Painel de medalhas e estatísticas do aluno
```

---

## 5. Convenções de Código

- Separação estrita de camadas: **Views nunca acessam `SharedPreferences` ou geram lógica de negócio diretamente**; delegam a `ViewModel` (`ChangeNotifier`) e `UseCase`/`Repository`.
- Layouts sempre responsivos usando `LayoutBuilder` e `ConstrainedBox` (nunca assumir apenas tela de celular).
- Widgets com `const` sempre que possível, alvos de toque mínimos de `48×48dp` para crianças e bom contraste WCAG.
- Modelos imutáveis com `copyWith` e serialização JSON clara.
- Commits atômicos e frequentes em formato *Conventional Commits* (`chore:`, `docs:`, `feat:`, `test:`, `fix:`).

---

## 6. Estratégia de Testes

- **Unit Tests (`test/domain/`):**
  - `multiplication_generator_test.dart`: garante 4 alternativas únicas, resposta correta sempre presente, distratores positivos e plausíveis, e geração correta tanto para tabuada única quanto modo misto.
  - `progress_repository_test.dart`: garante cálculo de estrelas, acúmulo de XP, preservação do melhor recorde e desbloqueio de medalhas.
- **Widget Tests (`test/ui/`):**
  - Fluxo completo da Home → seleção da Tabuada → Modo Aprender → Modo Quiz (responder questão, atualizar pontuação, finalizar rodada).
  - Verificação de renderização sem overflow em telas pequenas (mobile `390×844`) e largas (PC `1280×800`).

---

## 7. Fronteiras (Boundaries)

- **Sempre fazer:** rodar `dart analyze` e `flutter test` antes de concluir etapas; manter commits pequenos e descritivos; preservar acessibilidade e linguagem acolhedora em português (pt-BR).
- **Perguntar antes:** adicionar backend pago/autenticação, alterar pacote Android após publicação ou adicionar dependências pesadas.
- **Nunca fazer:** hardcodar segredos/chaves; misturar lógica de negócio dentro de `build()`; usar mensagens punitivas ou frustrantes para alunos quando erram.

---

## 8. Critérios de Sucesso do MVP

- [ ] Aluno seleciona qualquer tabuada de **1 a 10** (ou **Misto**).
- [ ] **Modo Aprender** exibe todas as contas da tabuada com visualização interativa em blocos/grupos e modo flashcard.
- [ ] **Modo Desafio** sorteia perguntas aleatórias com **4 alternativas**, **cronômetro**, **combos** e **pontuação (XP)**.
- [ ] **Pato mascote** reage visualmente na Home, no aprendizado, nos acertos, nos erros e na vitória.
- [ ] Progresso (XP, estrelas por tabuada, melhor pontuação e medalhas) persiste localmente offline.
- [ ] Interface responsiva e polida tanto em **mobile** quanto em **PC (Web/Desktop)**.
- [ ] `dart analyze` sem erros e `flutter test` 100% passando.

---

## 9. Roadmap de Evolução (Fundamental → Ensino Médio)

- **Fase 1 (Atual — MVP):** Tabuada (1 a 10 + Misto), Modo Aprender visual, Quiz cronometrado, Pato mascote, XP/Estrelas/Medalhas offline.
- **Fase 2 (Fundamental I & II):** Adição, Subtração, Divisão, Expressões numéricas, Frações visuais e Equações de 1º grau.
- **Fase 3 (Ensino Médio):** Equações de 2º grau (Bhaskara), Funções afim/quadrática, Trigonometria e Logaritmos (com renderização matemática).
- **Fase 4 (Conectado — Opcional):** Contas de alunos, ranking de turma e painel do professor com mapa de calor das dificuldades.
