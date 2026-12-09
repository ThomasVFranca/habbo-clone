-- Aumenta o limite das mensagens do chat de 60 para 160 caracteres.
-- Pode ser executado mais de uma vez sem erro.
alter table public.mensagens drop constraint if exists mensagens_texto_check;
alter table public.mensagens
  add constraint mensagens_texto_check check (char_length(texto) between 1 and 160);
