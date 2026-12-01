-- =====================================================================
-- JURIS ESTUDOS — Assuntos salvos ("Meus estudos")
-- Se você JÁ executou o schema.sql anterior, rode apenas este arquivo.
-- (O schema.sql completo também já inclui este trecho.)
-- =====================================================================
create table if not exists public.assuntos_salvos (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  assunto_id uuid not null references public.assuntos(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, assunto_id)
);

create index if not exists assuntos_salvos_user_idx on public.assuntos_salvos(user_id, created_at desc);

alter table public.assuntos_salvos enable row level security;

drop policy if exists "Aluno le os proprios salvos" on public.assuntos_salvos;
create policy "Aluno le os proprios salvos"
  on public.assuntos_salvos for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Aluno salva para si" on public.assuntos_salvos;
create policy "Aluno salva para si"
  on public.assuntos_salvos for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Aluno remove os proprios salvos" on public.assuntos_salvos;
create policy "Aluno remove os proprios salvos"
  on public.assuntos_salvos for delete
  to authenticated
  using (auth.uid() = user_id);

revoke all on public.assuntos_salvos from anon;
grant select, insert, delete on public.assuntos_salvos to authenticated;
