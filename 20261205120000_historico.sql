-- Histórico permanente do Quarto Isométrico: entradas/saídas e mensagens do chat.
-- Pode ser executado mais de uma vez sem erro.

create table if not exists public.entradas (
  id bigint generated always as identity primary key,
  sessao uuid not null unique,
  segredo uuid not null,
  apelido text not null check (char_length(apelido) between 2 and 14),
  entrou_em timestamptz not null default now(),
  ultimo_sinal timestamptz not null default now(),
  saiu_em timestamptz
);

create table if not exists public.mensagens (
  id bigint generated always as identity primary key,
  sessao uuid not null,
  seq integer not null check (seq >= 0),
  apelido text not null check (char_length(apelido) between 2 and 14),
  cor smallint not null default 0 check (cor between 0 and 4),
  texto text not null check (char_length(texto) between 1 and 160),
  criado_em timestamptz not null default now(),
  unique (sessao, seq)
);

create index if not exists entradas_entrou_em_idx on public.entradas (entrou_em desc);
create index if not exists mensagens_criado_em_idx on public.mensagens (criado_em desc);

alter table public.entradas enable row level security;
alter table public.mensagens enable row level security;

-- Permissões mínimas: ler e inserir. Ninguém altera nem apaga pelo navegador.
-- A coluna "segredo" nunca é legível pelo navegador.
revoke all on public.entradas from anon, authenticated;
revoke all on public.mensagens from anon, authenticated;
grant select (id, sessao, apelido, entrou_em, ultimo_sinal, saiu_em) on public.entradas to anon, authenticated;
grant insert (sessao, segredo, apelido) on public.entradas to anon, authenticated;
grant select on public.mensagens to anon, authenticated;
grant insert (sessao, seq, apelido, cor, texto) on public.mensagens to anon, authenticated;

drop policy if exists "ler entradas" on public.entradas;
create policy "ler entradas" on public.entradas for select to anon, authenticated using (true);
drop policy if exists "registrar entrada" on public.entradas;
create policy "registrar entrada" on public.entradas for insert to anon, authenticated with check (true);
drop policy if exists "ler mensagens" on public.mensagens;
create policy "ler mensagens" on public.mensagens for select to anon, authenticated using (true);
drop policy if exists "enviar mensagem" on public.mensagens;
create policy "enviar mensagem" on public.mensagens for insert to anon, authenticated with check (true);

-- Saída e "sinal de vida": só quem conhece o segredo da própria sessão consegue atualizar.
create or replace function public.registrar_saida(p_sessao uuid, p_segredo uuid)
returns void language sql security definer set search_path = '' as $$
  update public.entradas
     set saiu_em = now(), ultimo_sinal = now()
   where sessao = p_sessao and segredo = p_segredo and saiu_em is null;
$$;

create or replace function public.registrar_sinal(p_sessao uuid, p_segredo uuid)
returns void language sql security definer set search_path = '' as $$
  update public.entradas
     set ultimo_sinal = now()
   where sessao = p_sessao and segredo = p_segredo and saiu_em is null;
$$;

revoke all on function public.registrar_saida(uuid, uuid) from public;
revoke all on function public.registrar_sinal(uuid, uuid) from public;
grant execute on function public.registrar_saida(uuid, uuid) to anon, authenticated;
grant execute on function public.registrar_sinal(uuid, uuid) to anon, authenticated;

-- Limite simples contra spam: no máximo 1 mensagem por segundo por sessão.
create or replace function public.limitar_mensagens()
returns trigger language plpgsql set search_path = '' as $$
begin
  if exists (
    select 1 from public.mensagens
     where sessao = new.sessao and criado_em > now() - interval '1 second'
  ) then
    raise exception 'Mensagens rápidas demais';
  end if;
  return new;
end;
$$;

drop trigger if exists mensagens_limite on public.mensagens;
create trigger mensagens_limite before insert on public.mensagens
  for each row execute function public.limitar_mensagens();
