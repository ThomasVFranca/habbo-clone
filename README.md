# Quarto Isométrico (multijogador)

Site estático (um único `index.html`) + Supabase Realtime para os jogadores se verem.

## 1. Criar o projeto no Supabase (grátis)
1. Entre em supabase.com e crie um projeto novo.
2. Vá em Project Settings > API e copie a **Project URL** e a chave **anon public**.
3. Não precisa criar tabelas. O Realtime já vem ativo.
4. Abra o `index.html`, procure `COLE_AQUI` e cole os dois valores.

A chave anon é pública por design, pode ficar no código do site.

## 2. Publicar na Vercel
Opção A, pelo GitHub (recomendada):
1. Crie um repositório e suba esta pasta (`index.html` e este README).
2. Em vercel.com/new, importe o repositório e clique em Deploy (sem configurar nada).

Opção B, pelo terminal:
```
npm i -g vercel
cd quarto-vercel
vercel --prod
```

## 3. Testar com 2 pessoas
Abra a URL da Vercel em dois dispositivos (ou uma aba normal e uma anônima), entre com apelidos diferentes e clique no chão. Cada um deve ver o outro andando e falando. O contador embaixo do quarto mostra "Sala online: 2 jogadores".

## Observações
- Se o contador mostrar "Sem conexão com a sala online", confira a URL e a chave coladas.
- O canal é público: qualquer pessoa com o link entra no quarto. Para um jogo aberto, o próximo passo é limitar abuso (por exemplo, moderação e limite de mensagens).
