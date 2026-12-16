# Liga Agreste Manager

Aplicativo para gerenciar campeonatos de futebol (campo), fut7
(society) e futsal, com planos
para organizadores e, no futuro, transmissões dentro do próprio app.

Um aplicativo só — o papel do login decide a visão:

- **Organizador**: cria campeonatos, cadastra times, gera jogos ou
  cadastra jogo manual, lança resultados e a tabela é calculada
  automaticamente. Formatos:
  - **Pontos corridos**: tabela única, só ida ou ida e volta.
  - **Grupos + mata-mata**: define grupos de quantos times (ex.: 20
    times em grupos de 5) ou quantos grupos, quantos se classificam
    por grupo e se a fase de grupos é só ida ou ida e volta. O botão
    "Sortear grupos" (aba Times) distribui os times de forma
    aleatória e equilibrada; dá para refazer o sorteio e trocar um
    time de grupo manualmente antes dos jogos. Depois, "Jogos dos
    grupos" gera os confrontos dentro de cada grupo e, com todos os
    resultados lançados, "Gerar mata-mata" cruza os classificados
    (1º de um grupo x 2º de outro). Empate no mata-mata pede os
    pênaltis e o vencedor avança sozinho; se os classificados não
    fecharem potência de 2, os melhores passam direto (folga).
  - **Mata-mata direto**: chaveamento com os times cadastrados.
- **Dirigente**: cadastra a própria equipe, inscreve num campeonato
  (o organizador aprova a inscrição) e cadastra seus jogadores.
  Só edita a própria equipe. O organizador também pode cadastrar
  times e jogadores de qualquer equipe do campeonato dele.
- **Atleta**: espaço do jogador com time, jogos e estatísticas
  (gols, assistências, cartões e suspensão).
- **Súmula**: PDF pronto para imprimir, preenchido com campeonato,
  data/hora/local, equipes e atletas cadastrados, com espaços para
  assinatura, gols, cartões, substituições e observações. Depois do
  jogo, o organizador registra gols, assistências e cartões no app
  e o placar, a tabela, a artilharia e o controle de cartões/
  suspensões são atualizados automaticamente. Regra padrão
  configurável: 3 amarelos acumulados ou vermelho suspendem do
  próximo jogo.
- **Torcedor**: acompanha tabela (ou tabelas por grupo e o chaveamento
  do mata-mata), resultados e próximos jogos **sem login**
  e sem pagar. Se o jogo tiver link de transmissão, assiste com um toque.

## Rodar em modo demonstração (sem backend)

Sem nenhuma configuração, o app abre com dados de exemplo rotulados
("Modo demonstração") e login de teste com qualquer email/senha.
Em "Minha área" dá para trocar o papel e testar cada visão.

```bash
flutter pub get
flutter run
```

## Conectar o backend de verdade (Supabase, grátis)

Parte manual do William (uma vez só):

1. Criar conta em https://supabase.com e um projeto novo (plano grátis).
2. No painel do projeto, abrir **SQL Editor**, colar o conteúdo de
   [`supabase/schema.sql`](supabase/schema.sql) e clicar em **Run**.
3. Em **Project Settings → API**, copiar a **Project URL** e a chave
   **anon public**.
4. Rodar o app passando as chaves (elas nunca ficam no código):

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=SUA-CHAVE-ANON
```

Com as chaves, login/cadastro, campeonatos, times, atletas e jogos são
salvos de verdade, com as regras de acesso do `schema.sql`
(organizador só mexe nos campeonatos dele, dirigente só no time dele,
torcedor lê campeonato ativo).

> Dica: em **Authentication → Providers → Email**, dá para desligar a
> confirmação de email durante os testes, para entrar direto após o cadastro.

## Estrutura

```
lib/
  main.dart                  entrada; inicializa Supabase se houver chaves
  src/
    app/                     MaterialApp + navegação (Início/Minha área/Planos)
    core/
      config/                chaves via --dart-define; modo demonstração
      theme/                 tema escuro preto + dourado
      models/                modelos, tabela automática, geração de jogos
      data/                  controlador de estado + dados de exemplo
      widgets/               componentes comuns
    features/
      home/                  início público do torcedor
      auth/                  entrar, criar conta (com papel), esqueci senha
      dashboard/             minha área conforme o papel
      championship/          detalhe (tabela/jogos/times), formulários
      team/                  página do time e atletas
      plans/                 planos do organizador (visual, sem cobrança)
supabase/schema.sql          tabelas + regras de acesso (RLS)
test/                        testes da tabela, dos jogos e da abertura do app
```

## Próximos passos sugeridos

1. Conectar o Supabase e testar com um campeonato real pequeno.
2. Vincular dirigente/atleta ao time pela tela do organizador
   (hoje o vínculo é `profiles.team_id` / `teams.manager_id` no banco).
3. Cobrança dos planos por campeonato (Pix) e limites do plano grátis.
4. Mata-mata com chaveamento automático e artilharia.
5. Transmissão dentro do app (hoje é link externo da live).
6. Publicar nas lojas (Google Play / App Store).


## Planos (modelo por campeonato)

O organizador paga por campeonato, sem mensalidade obrigatória;
atleta, dirigente e torcida não pagam. Administração pelo site e
pelo aplicativo com a mesma conta e os mesmos dados (o mesmo app
Flutter gera web e mobile; em tela larga vira painel com barra
lateral).

- **Grátis**: tabela/sorteio/chaveamento, inscrição de equipes pelo
  dirigente com aprovação, cadastro de times/jogadores, gols e
  cartões na súmula do app, página pública.
- **Prata — R$ 79/campeonato**: tudo do grátis sem limite de times,
  artilharia/assistências/cartões, súmula impressa em PDF, suspensão
  automática, espaço do jogador, link da transmissão no jogo.
- **Ouro — R$ 129/campeonato**: tudo do Prata e, em breve, seleção
  da rodada, ranking, artes, patrocinadores e notícias.
- **Liga Ilimitado — R$ 249/mês**: campeonatos ilimitados no nível
  Ouro, para ligas.

Cobrança ainda não está ativa nesta versão.

Site publicado: https://williamgabryell-maker.github.io/liga-agreste-manager/
