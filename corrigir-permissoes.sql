-- =====================================================================
-- BORAÊ — SCRIPT DE REPARO DAS PERMISSÕES (RLS)
-- Rode no SQL Editor do Supabase se o diagnóstico acusar:
--   42501 / "new row violates row-level security policy"
-- É idempotente: pode rodar quantas vezes quiser.
-- =====================================================================

-- 1. RLS ligada (protege leitura)
alter table public.leads          enable row level security;
alter table public.quiz_respostas enable row level security;

-- 2. Privilégios de tabela para os papéis do Supabase
grant usage on schema public to anon, authenticated;
grant insert on public.leads, public.quiz_respostas to anon;
grant select, insert, update, delete on public.leads, public.quiz_respostas to authenticated;

-- 3. LEADS — visitante só INSERE; admin lê/edita/apaga
drop policy if exists "leads_insert_publico" on public.leads;
create policy "leads_insert_publico" on public.leads
  for insert to anon, authenticated with check (true);

drop policy if exists "leads_select_adm" on public.leads;
create policy "leads_select_adm" on public.leads
  for select to authenticated using (true);

drop policy if exists "leads_update_adm" on public.leads;
create policy "leads_update_adm" on public.leads
  for update to authenticated using (true) with check (true);

drop policy if exists "leads_delete_adm" on public.leads;
create policy "leads_delete_adm" on public.leads
  for delete to authenticated using (true);

-- 4. RESPOSTAS — visitante só INSERE; admin lê/apaga
drop policy if exists "respostas_insert_publico" on public.quiz_respostas;
create policy "respostas_insert_publico" on public.quiz_respostas
  for insert to anon, authenticated with check (true);

drop policy if exists "respostas_select_adm" on public.quiz_respostas;
create policy "respostas_select_adm" on public.quiz_respostas
  for select to authenticated using (true);

drop policy if exists "respostas_delete_adm" on public.quiz_respostas;
create policy "respostas_delete_adm" on public.quiz_respostas
  for delete to authenticated using (true);

-- 5. CONFERÊNCIA: deve listar 7 policies (4 em leads, 3 em quiz_respostas)
select tablename, policyname, cmd, roles
from pg_policies
where schemaname = 'public'
  and tablename in ('leads','quiz_respostas')
order by tablename, cmd;

-- =====================================================================
-- IMPORTANTE: o quiz NÃO usa "ON CONFLICT" de propósito.
-- Com RLS, "insert ... on conflict" precisa de policy de SELECT para
-- checar o conflito, e o anon não tem (nem deve ter) essa permissão.
-- Duplicata é tratada pelo código: HTTP 409 = já gravado, segue o jogo.
-- =====================================================================
