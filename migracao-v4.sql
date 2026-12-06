-- =====================================================================
-- BORAÊ — MIGRAÇÃO v4 (opt-in de novidades)
-- Necessária uma única vez, no SQL Editor do Supabase.
-- O quiz funciona sem ela (o código reenvia sem o campo ausente),
-- mas com ela o painel passa a mostrar quem aceitou receber novidades.
-- =====================================================================

alter table public.leads
  add column if not exists consentimento_marketing boolean not null default false;

comment on column public.leads.consentimento_marketing is
  'Opt-in para novidades e outras viagens, separado do contato sobre a viagem de interesse.';

-- Conferência
select column_name, data_type, is_nullable, column_default
from information_schema.columns
where table_schema = 'public'
  and table_name = 'leads'
  and column_name = 'consentimento_marketing';
