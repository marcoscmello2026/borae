/* =====================================================================
   BORAÊ — CONFIGURAÇÃO (usada pelo quiz e pelo painel)
   Preencha aqui e os dois arquivos passam a usar o banco.
   Nunca coloque a chave "service_role" neste arquivo.
   A chave publicável (anon / sb_publishable_...) pode ficar aqui:
   ela só permite INSERIR (as regras estão no banco, em supabase.sql).
   ===================================================================== */
window.BORAE_CONFIG = {
  supabaseUrl:     "https://ggxypsrfkqqlvexgusct.supabase.co",
  supabaseAnonKey: "sb_publishable_54A9Olk_eltieEez06DNtA_lCgYlVz_",

  /* Meta de validação (aparece no painel) */
  metaRespostas:   300,

  /* Piso do bate e volta: usado para classificar lead QUENTE x FRIO */
  ticketMinimo:    150,

  /* Opcional: n8n / Make / Formspree. Só é usado se o Supabase estiver vazio. */
  webhookUrl:      ""
};
