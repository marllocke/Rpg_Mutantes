# MUTANTIS — RPG de Super-Heróis Mutantes

Jogo mobile de mundo aberto: crie seu mutante, explore a cidade, batalhe com cartas de habilidade (220 cartas: começa com 4 básicas e conquista as outras jogando; mão em leque, energia e d20 no golpe), ganhe moedas, compre heróis do Top 100, crie seu próprio herói com imagem e poder sorteado, evolua sua carta até SSS, jogue coop por código ou sala ao vivo com seu irmão, desafie outros jogadores no PvP e guarde seu progresso com conta local (nome + PIN) e código de salvamento exportável.

## Como jogar
Jogue online: https://marllocke.github.io/Rpg_Mutantes/ (conta online, ranking global e multiplayer ativos via Supabase). Ou abra o `index.html` no celular.

## Conteúdo
- `index.html` — jogo completo (CSS/JS inline; conta local com PIN, perfis separados e código de salvamento pra restaurar em outro celular — sem servidor, o código é o backup)
- `assets/` — artes geradas: capa, mapa, fundos de batalha, loja, campanha, Kairo, Dreadtal, 112 retratos de heróis e 16 vilões
- `build_dist.py` — reconstrói `../mutantis-github-dist/` (artes em base64 em `assets-js/part*.js`) pro GitHub Pages
- `supabase_setup.sql` + `CONTA_ONLINE.md` — conta online (e-mail/senha), ranking global e multiplayer (PvP assíncrono contra perfis publicados + sala ao vivo PvP/coop com chat via Supabase Realtime) ; sem configurar, o jogo roda 100% local com PvP simulado rotulado e coop por código
