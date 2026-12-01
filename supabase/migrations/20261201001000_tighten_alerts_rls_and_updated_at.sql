drop policy "Usuário atualiza seus alertas" on public.alertas_certidoes;
create policy "Usuário atualiza seus próprios alertas"
  on public.alertas_certidoes for update to authenticated
  using ((select auth.uid()) = user_id)
  with check (
    (select auth.uid()) = user_id
    and exists (
      select 1 from public.certidoes c
      where c.id = certidao_id and c.user_id = (select auth.uid())
    )
  );

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger certidoes_set_updated_at
before update on public.certidoes
for each row execute function public.set_updated_at();
