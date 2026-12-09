# Quarto Isométrico

Jogo 2D isométrico multijogador (estilo Habbo Hotel). Site estático em um único `index.html`, com Supabase para o tempo real e para o histórico permanente.

## Estrutura
```
index.html                                        o jogo
supabase/config.toml                              configuração mínima do Supabase
supabase/migrations/20261205120000_historico.sql  tabelas do histórico (entradas e chat)
supabase/migrations/20261206120000_mensagens_160.sql  aumenta o limite das mensagens para 160 caracteres
```

## 1. Criar as tabelas do histórico (uma vez)

Opção A, pelo painel (mais simples):
1. No painel do Supabase, abra **SQL Editor** e clique em **New query**.
2. Cole todo o conteúdo de `supabase/migrations/20261205120000_historico.sql` e clique em **Run**.
3. Em **Table Editor** devem aparecer as tabelas `entradas` e `mensagens`.

Opção B, pelo terminal (Supabase CLI):
```
npx supabase login
npx supabase link --project-ref SEU_PROJECT_REF
npx supabase db push
```
O `SEU_PROJECT_REF` é o trecho da Project URL antes de `.supabase.co`.

Depois rode também `supabase/migrations/20261206120000_mensagens_160.sql` do mesmo jeito. Sem ele, mensagens com mais de 60 caracteres aparecem no jogo mas não são salvas no histórico.

Os SQLs podem ser executados mais de uma vez sem dar erro.

## 2. Ligar ao GitHub
```
git add .
git commit -m "Histórico permanente no Supabase"
git push
```
A Vercel publica sozinha a cada push.

Opcional: para o Supabase aplicar as migrações sozinho a cada merge na `main`, abra **Project Settings > Integrations > GitHub**, clique em **Authorize GitHub**, escolha o repositório, deixe o campo **Working directory** como `.` e marque **Deploy to production**.

## O que fica salvo
- `entradas`: quem entrou, quando, quando saiu e o último sinal de vida (a página avisa a cada minuto que ainda está aberta).
- `mensagens`: apelido, cor, texto e horário de cada mensagem do chat.

O navegador só consegue ler e inserir. Não consegue alterar nem apagar registros. A saída de uma sessão só é gravada por quem tem o segredo daquela sessão.

## Limites
- Qualquer pessoa com o link do jogo pode ler o histórico e escrever nele, porque não há login com senha.
- Os apelidos não são verificados: alguém pode usar o nome de outra pessoa.
- Há um limite simples de 1 mensagem por segundo por sessão, mas isso não impede abuso de quem cria sessões novas o tempo todo.
