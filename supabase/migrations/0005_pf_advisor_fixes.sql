-- Avisos do Security Advisor do Supabase (revisão de 2026-12-02).
-- Aplicado em 2026-12-02 como migration "pf_advisor_fixes".
--
-- 1. pf_is_admin sai do schema public e vai para o schema private, que a API
--    do Supabase não expõe. Assim some o endpoint /rest/v1/rpc/pf_is_admin.
--    As políticas de RLS (tabelas e bucket cv) guardam a função pelo OID, não
--    pelo nome, então continuam valendo sem recriar nenhuma. anon e
--    authenticated mantêm EXECUTE porque a política roda com o papel de quem
--    consulta (o público lê projetos e novidades por elas).
-- 2. pf_register_login_attempt e pf_send_contact continuam chamáveis por anon
--    e authenticated DE PROPÓSITO: o site chama as duas pelo servidor com a
--    publishable key (login ainda sem sessão e formulário de contato). Quem
--    protege é o segredo PF_SERVER_SECRET (0002). O aviso do linter para
--    essas duas é esperado e fica.
-- 3. pf_admins, pf_config e pf_login_attempts ficam com RLS ligado e sem
--    política de propósito: só as funções security definer mexem nelas.
-- 4. pf_tmp_backup (cópia antiga dos textos do site, sem acesso pela API) não
--    é apagada aqui. Se não precisar mais dela, descomente a última linha.
-- 5. Proteção contra senhas vazadas é configuração do Auth, não do banco, e só
--    existe no plano Pro. No plano Free, use senha mínima de 12 caracteres e
--    exija letras, números e símbolos em Authentication > Sign In / Providers
--    > Email.

create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to anon, authenticated;

alter function public.pf_is_admin() set schema private;

comment on function public.pf_register_login_attempt(text, text) is
  'Pública de propósito: chamada pelo servidor do site, protegida por PF_SERVER_SECRET.';
comment on function public.pf_send_contact(text, text, text, text, text) is
  'Pública de propósito: chamada pelo servidor do site, protegida por PF_SERVER_SECRET.';

-- drop table public.pf_tmp_backup;
