# 🦆 Tabulando

Aplicativo educacional lúdico e gamificado para ajudar alunos a aprender matemática de forma divertida — começando pela **Tabuada (Ensino Fundamental)** e projetado para evoluir até o **Ensino Médio**.

Desenvolvido em **Flutter** para rodar tanto em **Android (`.apk`)** quanto no **PC (Web / Windows)** com a mesma base de código e funcionamento **100% offline** no MVP.

## ✨ Funcionalidades do MVP
- 🦆 **Mascote Pato interativo** que guia, comemora acertos e incentiva quando o aluno erra.
- 📚 **Modo Aprender (Tabuadas 1 a 10):** tabela interativa com visualização em grupos/blocos e modo flashcard (ocultar resultados).
- ⚡ **Modo Desafio (Quiz cronometrado):** perguntas aleatórias, 4 alternativas inteligentes, cronômetro configurável, combos, XP e sistema de 1 a 3 estrelas.
- 🏆 **Medalhas e Progresso Offline:** progresso salvo localmente no aparelho sem necessidade de login.
- 📱💻 **Responsivo:** adaptado para celulares Android e telas grandes de PC (estilo Duolingo).

## 📄 Documentação
- [SPEC.md](./SPEC.md) — Especificação técnica, pedagógica, arquitetura e roadmap (Fundamental → Ensino Médio).
- [DESIGN.md](./DESIGN.md) — Identidade visual, paleta, tipografia e componentes táteis.
- [AGENTS.md](./AGENTS.md) — Diretrizes de desenvolvimento e skills ativas do projeto.

## 🚀 Como rodar localmente
```bash
flutter pub get
flutter test
flutter run -d chrome   # Versão PC (navegador)
flutter build apk --release  # Gerar APK Android
```
