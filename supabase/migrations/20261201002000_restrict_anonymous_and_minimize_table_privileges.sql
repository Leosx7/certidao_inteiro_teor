revoke all privileges on table public.certidoes, public.alertas_certidoes
  from anon, authenticated, public;

grant select, insert, update, delete
  on table public.certidoes, public.alertas_certidoes
  to authenticated;
