# Design System: Tabulando
**Project ID:** `12496113406067033223`  
**Stitch Design System Asset:** `assets/4654e9f7583b49ce9566590589782c23`

---

## 1. Visual Theme & Atmosphere

**Tabulando** combina ilustração vetorial vibrante com uma estética **Tactile Flat-3D** inspirada no Duolingo, criada sob medida para transformar o aprendizado de matemática (Ensino Fundamental → Ensino Médio) em um playground seguro, alegre e sem ansiedade.

Em vez de sombras borradas genéricas, a profundidade é construída com **bordas inferiores sólidas extrudadas (`4px`–`6px`)** que simulam blocos de brinquedo físicos. Ao tocar ou clicar em qualquer botão, alternativa ou cartão de tabuada, o elemento **afunda fisicamente** (`translateY`) e recolhe sua borda inferior, entregando feedback tátil instantâneo.

O coração emocional da interface é o **Pato Mascote** (amarelo ensolarado com lenço verde de explorador), que acompanha o aluno em 3 estados ilustrados:
- `assets/images/pato_feliz.jpg` — Saudação, exploração no Modo Aprender e torcida nas perguntas.
- `assets/images/pato_comemorando.jpg` — Celebração de acertos em sequência (combos) e vitória com estrelas no fim do desafio.
- `assets/images/pato_pensando.jpg` — Incentivo carinhoso e curioso quando o aluno erra ou o tempo acaba (zero tom punitivo).

---

## 2. Color Palette & Roles

| Nome Semântico | Hex | Borda 3D (Rim) | Papel Funcional |
| :--- | :--- | :--- | :--- |
| **Warm Cream Canvas** | `#FFFDF7` | — | Fundo principal acolhedor e livre de brilho agressivo para leitura confortável |
| **Pure Card Surface** | `#FFFFFF` | `#D5DCE6` (outline `#E5E9F0`) | Cartões de tabuada, alternativas do quiz e balões de fala do Pato |
| **Meadow Green (Primary)** | `#58CC02` | `#46A302` | Botão principal (CTA), acertos, barra de progresso e conquistas concluídas |
| **Duck Sunny Yellow (Secondary)** | `#FFD43B` | `#E6BD2A` | Identidade do Pato mascote, estrelas, XP, combos e destaques positivos |
| **Sky Blue (Tertiary)** | `#1CB0F6` | `#1899D6` | Seleção ativa, Modo Aprender, dicas visuais e categorias matemáticas |
| **Tangerine Orange** | `#FF9600` | `#E08200` | Cronômetro em atenção, ofensiva/streak e energia |
| **Vibrant Violet** | `#7C3AED` | `#5B21B6` | Banner especial "Desafio Misto (XP em Dobro)" e trilhas avançadas |
| **Coral Red** | `#FF4B4B` | `#D93636` | Erro temporário no quiz (com explicação imediata) e últimos segundos do cronômetro |
| **Deep Slate Ink** | `#2B3445` | — | Tipografia principal de alto contraste (mais suave que preto puro) |
| **Muted Slate** | `#64748B` | — | Subtítulos, rótulos secundários e itens futuros ("Em breve") |
| **Soft Mint Tint** | `#F2FCE8` | `#58CC02` | Fundo suave de confirmação de acerto |
| **Soft Ice Tint** | `#E8F7FE` | `#1CB0F6` | Fundo suave de estado selecionado ou explicação visual |
| **Soft Coral Tint** | `#FFF0F0` | `#FF4B4B` | Fundo suave de revisão/erro |

---

## 3. Typography Rules

- **Família Principal:** `Nunito` / `Nunito Sans` (terminais arredondados e amigáveis, altíssima legibilidade para crianças e telas de celular/PC).
- **Pesos dominantes:** `800` (ExtraBold) para títulos, botões e badges; `900` (Black) para números das contas (`2 × 6 = ?`), pontuação e contadores; `600`/`700` para textos de apoio.
- **Números Tabulares (`tabularFigures`):** obrigatório em equações, cronômetro e contadores de XP para evitar tremulação horizontal durante a contagem regressiva.
- **Escala principal:**
  - `Display Hero` (equação do quiz): `44px` (PC) / `36px` (Mobile), peso `900`.
  - `Headline LG`: `28px`–`32px`, peso `800`.
  - `Headline MD`: `22px`, peso `800`.
  - `Body LG / Alternativas`: `20px`–`24px`, peso `800`.
  - `Body MD`: `16px`, peso `600`.
  - `Label / Badges`: `12px`–`14px`, peso `800`.

---

## 4. Component Stylings

- **Chunky Push-Buttons (Botões 3D):** Cantos generosamente arredondados (`20px`), altura mínima `56dp`, contorno de `2px` e base extrudada de `4px`–`5px` mais escura. Ao pressionar, desliza `4px` para baixo e reduz a borda inferior para sensação física de clique.
- **Cartões de Tabuada (1 a 10):** Superfície branca (`#FFFFFF`) com cantos de `20px`, borda `2px` (`#E5E9F0`), base extrudada `4px` (`#D5DCE6`), selo numérico colorido (`×1` a `×10`), 3 estrelas de maestria e mini barra de progresso.
- **Alternativas do Quiz (2×2 Grid):** Altura mínima `68dp`–`76dp`, números centralizados em `24px` Black, atalhos de teclado (`1`, `2`, `3`, `4`) visíveis no PC para jogar como no Duolingo desktop.
- **Barra de Cronômetro & Progresso:** Cápsula totalmente arredondada (`9999px`) com faixa de fundo `#E5E9F0` e brilho especular sutil no topo da barra preenchida; muda de cor dinamicamente (Verde → Laranja → Coral) conforme o tempo restante.
- **Pílulas de Status (XP, Ofensiva, Estrelas):** Contêineres em formato pílula com fundo pastel suave, ícone colorido e número em peso `900`.

---

## 5. Layout Principles & Responsividade

- **Mobile (`< 720px`):** Navegação inferior limpa (3 abas: *Trilha*, *Desafio Misto*, *Medalhas*), margem lateral de `16px`, grid de 2 colunas para tabuadas e matriz `2×2` para alternativas do quiz. Alvos de toque mínimos de `48×48dp`.
- **PC / Tablet Largo (`>= 720px`):** Barra lateral esquerda fixa estilo Duolingo (`240px`) com o mascote/logo **Tabulando** no topo, área principal centralizada com `ConstrainedBox(maxWidth: 920)` na Home/Aprender e `maxWidth: 640` no Quiz para manter leitura confortável e cliques rápidos com mouse ou teclado.
