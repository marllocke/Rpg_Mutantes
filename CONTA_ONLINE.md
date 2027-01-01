# MUTANTIS — Ativar conta online + ranking global (Supabase grátis)

O jogo já está pronto: aba **Conta → Conta online** (criar conta, entrar,
recuperar senha, sincronizar save na nuvem) e aba **Ranking** (ranking
global da temporada mensal). **Status: ATIVADO** — projeto Supabase criado,
SQL rodado, Site URL configurada e config preenchida no jogo
(https://marllocke.github.io/Rpg_Mutantes/). O passo a passo abaixo fica
como registro de como foi ligado.

## Passo a passo (10 min, no computador)

1. Crie uma conta em **supabase.com** e clique em **New project**.
   - Nome: `mutantis`
   - Senha do banco: invente uma forte e guarde (não é a senha do jogo).
   - Região: a mais perto do Brasil que aparecer (ex.: São Paulo).
   - Plano **Free** mesmo.
2. Com o projeto aberto, vá em **SQL Editor → New query**, cole o conteúdo
   inteiro do arquivo **`supabase_setup.sql`** e clique em **Run**.
   Deve terminar sem erro. Pode rodar de novo quando quiser: ele não apaga dados.
3. Vá em **Authentication → Providers → Email** e deixe **Email** ativado.
   - Se quiser o jogador entrar sem confirmar e-mail, desative
     **Confirm email**. Se deixar ativado, o jogo avisa pra confirmar
     pelo link antes de entrar (os dois jeitos funcionam).
4. Vá em **Authentication → URL Configuration** e coloque em
   **Site URL** o endereço do jogo:
   `https://marllocke.github.io/Rpg_Mutantes/`
   (é pra lá que o link de recuperação de senha volta.)
5. Vá em **Settings → API** e copie dois dados:
   - **Project URL** (algo como `https://abcdefgh.supabase.co`)
   - **anon public** key (a chave longa marcada como `anon` / `public`)
6. **Me passe esses dois dados** (Project URL + anon public key) que eu
   ligo no jogo, publico e testo com você.

> ⚠️ **Nunca me passe a `service_role` key** — nem pra mim, nem pra
> ninguém. Ela ignora toda a segurança do banco. A `anon public` é
> pública por design: pode ficar no código do jogo, porque quem protege
> os dados são as regras (RLS) do `supabase_setup.sql`:
> cada jogador só lê/escreve o próprio save, e o ranking público só
> mostra nome, nível, vitórias, pontos e elemento do avatar.

## Como funciona depois de ligado

- Criar conta com e-mail + senha na aba **Conta**; o save sincroniza na
  nuvem automaticamente enquanto joga (com alguns segundos de espera).
- Ao entrar em outro celular, se o save da nuvem estiver diferente do
  aparelho, o jogo pergunta qual manter antes de sobrescrever.
- A pontuação (vitórias, capítulos, coleção, tier, nível) é publicada no
  **Ranking Global** da temporada do mês; todo mês recomeça.
- Conta local com PIN e código de salvamento continuam funcionando como
  backup, mesmo sem internet.

## Limite conhecido (beta)

Os pontos do ranking são calculados no aparelho do jogador. O banco tem
tetos e validações que barram abuso grosseiro, mas um jogador técnico
ainda consegue inflar a própria pontuação. Pra ranking 100% confiável,
o próximo passo é validar batalhas numa Edge Function do Supabase —
isso fica pra quando o jogo tiver bastante gente jogando.

## Multiplayer (PvP + sala ao vivo)

Com o mesmo projeto Supabase ligado, a aba **Multiplayer** acende:

- **PvP assíncrono:** ao sincronizar/publicar, o jogo publica seu
  `battle_profile` (nome, carta, elemento, nível, tier e atributos —
  sem e-mail e sem save). Outros jogadores veem seu perfil na lista de
  oponentes e lutam contra sua carta/stats; vitória PvP rende pontos
  extras no ranking da temporada. Só você escreve seu perfil (RLS);
  a leitura pública é pela view `battle_profiles_public`.
- **Sala ao vivo (PvP ou coop):** crie a sala, mande o código de
  6 caracteres pro seu irmão/amigo e ele entra pelo celular dele.
  Presença, turnos da batalha (d20/dano) e chat rápido sincronizam via
  **Supabase Realtime Broadcast + Presence** — não precisa criar tabela
  nem ativar nada extra no painel (Realtime já vem ligado no projeto).
  O canal é público pra quem tem o código: trate o código como convite.
- **Sem servidor/logado:** o PvP cai para perfis **simulados**,
  rotulados como SIMULADO na tela, e o coop por código da aba Equipe
  continua funcionando offline.

> Limite beta do multiplayer: d20, dano e pontos são calculados no
> aparelho e validados por faixa/sequência ao receber. Um jogador
> técnico ainda pode trapacear; o passo sério é validar ações numa
> Edge Function e ativar Realtime Authorization — fica pra quando o
> jogo tiver bastante gente.
