create table public.certidoes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  cliente text not null check (char_length(trim(cliente)) between 1 and 240),
  matricula text not null check (char_length(trim(matricula)) between 1 and 80),
  cartorio text not null check (char_length(trim(cartorio)) between 1 and 240),
  data_emissao date not null,
  data_vencimento date generated always as (data_emissao + 30) stored,
  trecho text,
  arquivo_path text,
  arquivo_nome text,
  arquivo_mime text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index certidoes_user_vencimento_idx
  on public.certidoes (user_id, data_vencimento);

create table public.alertas_certidoes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  certidao_id uuid not null references public.certidoes(id) on delete cascade,
  marco_dias smallint not null check (marco_dias in (7, 3, 1)),
  canal text not null default 'painel' check (canal in ('painel', 'email', 'whatsapp')),
  status text not null default 'pendente' check (status in ('pendente', 'enviado', 'falhou')),
  agendado_para timestamptz,
  enviado_em timestamptz,
  erro text,
  created_at timestamptz not null default now(),
  unique (certidao_id, marco_dias, canal)
);

create index alertas_certidoes_user_status_idx
  on public.alertas_certidoes (user_id, status, agendado_para);

alter table public.certidoes enable row level security;
alter table public.alertas_certidoes enable row level security;

grant usage on schema public to authenticated;
grant select, insert, update, delete on public.certidoes to authenticated;
grant select, insert, update, delete on public.alertas_certidoes to authenticated;

create policy "Usuário consulta suas certidões"
  on public.certidoes for select to authenticated
  using ((select auth.uid()) = user_id);

create policy "Usuário cadastra suas certidões"
  on public.certidoes for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy "Usuário atualiza suas certidões"
  on public.certidoes for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Usuário exclui suas certidões"
  on public.certidoes for delete to authenticated
  using ((select auth.uid()) = user_id);

create policy "Usuário consulta seus alertas"
  on public.alertas_certidoes for select to authenticated
  using ((select auth.uid()) = user_id);

create policy "Usuário cadastra seus alertas"
  on public.alertas_certidoes for insert to authenticated
  with check (
    (select auth.uid()) = user_id
    and exists (
      select 1 from public.certidoes c
      where c.id = certidao_id and c.user_id = (select auth.uid())
    )
  );

create policy "Usuário atualiza seus alertas"
  on public.alertas_certidoes for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "Usuário exclui seus alertas"
  on public.alertas_certidoes for delete to authenticated
  using ((select auth.uid()) = user_id);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'certidoes-pdf',
  'certidoes-pdf',
  false,
  20971520,
  array['application/pdf', 'image/jpeg', 'image/png']
);

create policy "Usuário lê seus PDFs de certidões"
  on storage.objects for select to authenticated
  using (
    bucket_id = 'certidoes-pdf'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "Usuário envia seus PDFs de certidões"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'certidoes-pdf'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "Usuário atualiza seus PDFs de certidões"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'certidoes-pdf'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'certidoes-pdf'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "Usuário exclui seus PDFs de certidões"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'certidoes-pdf'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );