-- =====================================================================
-- BORAÊ — LIMPEZA DOS DADOS DE TESTE
-- Remove apenas registros criados nos testes de integração
-- (prefixos qa-, diag- e teste-). Seus leads reais não são afetados,
-- porque sessões reais usam UUID.
-- Rode no SQL Editor do Supabase.
-- =====================================================================
delete from public.leads
 where session_id like 'qa-%'
    or session_id like 'diag-%'
    or session_id like 'teste-%';

delete from public.quiz_respostas
 where session_id like 'qa-%'
    or session_id like 'diag-%'
    or session_id like 'teste-%';

-- Conferência final
select
  (select count(*) from public.leads)          as leads_restantes,
  (select count(*) from public.quiz_respostas) as respostas_restantes;
