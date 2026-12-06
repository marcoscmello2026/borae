-- =====================================================================
-- BORAÊ VIAGENS — BANCO DE DADOS (Supabase / PostgreSQL)
-- Rode este arquivo inteiro no SQL Editor do Supabase, de uma vez.
-- É seguro rodar mais de uma vez (usa IF NOT EXISTS).
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. LEADS (dados pessoais — acesso restrito)
-- ---------------------------------------------------------------------
create table if not exists public.leads (
  id                          uuid primary key default gen_random_uuid(),
  data_hora_cadastro          timestamptz not null default now(),
  session_id                  text not null unique,

  nome                        text,
  whatsapp                    text,
  email                       text,

  destino_prioritario         text,
  valor_destino_prioritario   int,
  destinos_selecionados       text,
  formato_viagem              text,
  tipo_experiencia            text,
  companhia                   text,

  quantidade_passageiros      text,
  passageiros_min             int,
  passageiros_max             int,
  potencial_grupo             boolean,

  faixa_investimento          text,
  valor_minimo_declarado      int,
  orcamento_compativel        boolean,
  ticket_minimo_aplicado      int,
  intencao_viagem             text,
  prazo_dias                  int,
  cidade_embarque             text,
  objecao_principal           text,

  perfil_recomendado          text,
  destinos_recomendados       text,
  destino_match_pct           int,
  lead_score                  int,
  classificacao_comercial     text,
  receita_potencial           int,

  utm_source                  text,
  utm_medium                  text,
  utm_campaign                text,
  utm_content                 text,
  utm_term                    text,
  fbclid                      text,
  referrer                    text,
  dispositivo                 text,

  consentimento_contato       boolean,
  consentimento_data_hora     timestamptz,
  consentimento_marketing     boolean not null default false,
  consentimento_rastreamento  boolean,
  versao_politica_privacidade text,

  status                      text not null default 'novo',
  observacao                  text
);

comment on table  public.leads is 'Cadastros do quiz da Boraê. Contém dados pessoais (LGPD).';
comment on column public.leads.status is 'novo | contatado | qualificado | sem_resposta | perdido';

-- ---------------------------------------------------------------------
-- 2. RESPOSTAS ANÔNIMAS (quem concluiu o quiz, com ou sem cadastro)
-- ---------------------------------------------------------------------
create table if not exists public.quiz_respostas (
  id             uuid primary key default gen_random_uuid(),
  quando         timestamptz not null default now(),
  session_id     text not null unique,
  destinos       text,
  formato        text,
  experiencia    text,
  companhia      text,
  quantidade     text,
  investimento   text,
  prazo          text,
  embarque       text,
  perfil         text,
  destino_topo   text,
  valor_topo     int,
  classificacao  text,
  score          int,
  utm_source     text
);

comment on table public.quiz_respostas is 'Respostas agregáveis do quiz. Não guarda nome, WhatsApp nem e-mail.';

-- ---------------------------------------------------------------------
-- 3. ÍNDICES
-- ---------------------------------------------------------------------
create index if not exists idx_leads_data        on public.leads (data_hora_cadastro desc);
create index if not exists idx_leads_destino     on public.leads (destino_prioritario);
create index if not exists idx_leads_classif     on public.leads (classificacao_comercial);
create index if not exists idx_leads_status      on public.leads (status);
create index if not exists idx_resp_quando       on public.quiz_respostas (quando desc);

-- ---------------------------------------------------------------------
-- 4. ROW LEVEL SECURITY (é isso que protege sua base)
--    anon  = qualquer visitante com a chave pública (só INSERE)
--    authenticated = você, logado no painel (lê, edita, apaga)
-- ---------------------------------------------------------------------
alter table public.leads          enable row level security;
alter table public.quiz_respostas enable row level security;

-- LEADS
drop policy if exists "leads_insert_publico" on public.leads;
create policy "leads_insert_publico" on public.leads
  for insert to anon, authenticated
  with check (true);

drop policy if exists "leads_select_adm" on public.leads;
create policy "leads_select_adm" on public.leads
  for select to authenticated
  using (true);

drop policy if exists "leads_update_adm" on public.leads;
create policy "leads_update_adm" on public.leads
  for update to authenticated
  using (true) with check (true);

drop policy if exists "leads_delete_adm" on public.leads;
create policy "leads_delete_adm" on public.leads
  for delete to authenticated
  using (true);

-- RESPOSTAS
drop policy if exists "respostas_insert_publico" on public.quiz_respostas;
create policy "respostas_insert_publico" on public.quiz_respostas
  for insert to anon, authenticated
  with check (true);

drop policy if exists "respostas_select_adm" on public.quiz_respostas;
create policy "respostas_select_adm" on public.quiz_respostas
  for select to authenticated
  using (true);

drop policy if exists "respostas_delete_adm" on public.quiz_respostas;
create policy "respostas_delete_adm" on public.quiz_respostas
  for delete to authenticated
  using (true);

-- ---------------------------------------------------------------------
-- 5. TRAVA EXTRA: o visitante não pode forjar o próprio status/observação
--    (ele só insere; não consegue atualizar nada porque não há policy de
--    update para "anon"). Este trigger garante consistência na entrada.
-- ---------------------------------------------------------------------
create or replace function public.normalizar_lead()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  new.status      := 'novo';
  new.observacao  := null;
  if new.data_hora_cadastro is null then
    new.data_hora_cadastro := now();
  end if;
  if new.nome is not null then
    new.nome := left(trim(new.nome), 40);
  end if;
  if new.whatsapp is not null then
    new.whatsapp := left(trim(new.whatsapp), 20);
  end if;
  if new.receita_potencial is not null and new.receita_potencial > 100000 then
    new.receita_potencial := 100000;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_normalizar_lead on public.leads;
create trigger trg_normalizar_lead
  before insert on public.leads
  for each row execute function public.normalizar_lead();

-- ---------------------------------------------------------------------
-- 6. CONSULTAS PRONTAS (para o SQL Editor do Supabase)
-- ---------------------------------------------------------------------
-- Demanda por destino (só respostas, inclui quem não se cadastrou):
--   select destino_topo, count(*) as votos
--   from public.quiz_respostas group by 1 order by 2 desc;
--
-- Quantos aceitam o ticket mínimo:
--   select count(*) filter (where orcamento_compativel) as aceitam,
--          count(*) as total from public.leads;
--
-- Receita potencial e ticket médio:
--   select sum(receita_potencial) as receita,
--          round(avg(valor_destino_prioritario)) as ticket_medio
--   from public.leads;
--
-- Funil por origem:
--   select utm_source, count(*) as leads, round(avg(lead_score)) as score_medio
--   from public.leads group by 1 order by 2 desc;
--
-- Leads para atender hoje (quentes, ainda sem contato):
--   select nome, whatsapp, destino_prioritario, faixa_investimento
--   from public.leads
--   where classificacao_comercial = 'QUENTE' and status = 'novo'
--   order by data_hora_cadastro desc;
