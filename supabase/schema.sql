-- Banco do Trovero no Supabase: categorias, coleções, itens e fotos.
-- Rode uma vez no SQL Editor. Se algo falhar, nada é criado.
--
-- As tabelas espelham os modelos do app. A exclusão é uma marca (deleted_at),
-- para os outros aparelhos do usuário ficarem sabendo.

begin;

-- 1) Tabelas -----------------------------------------------------------------
-- As ligações entre elas não são chaves estrangeiras de propósito: offline, um
-- item pode chegar à nuvem antes da categoria dele.

create table public.categories (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id uuid not null,
  name text not null,
  icon_key text not null,
  color_key text not null,
  -- Nomes dos três status. Nulo: os nomes padrão.
  status_names text[] check (cardinality(status_names) = 3),
  -- Os itens guardam onde a pessoa parou.
  tracks_progress boolean not null default false,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  synced_at timestamptz not null default now(),
  primary key (user_id, id)
);

create table public.collections (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id uuid not null,
  name text not null,
  description text,
  cover jsonb,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  synced_at timestamptz not null default now(),
  primary key (user_id, id)
);

create table public.items (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id uuid not null,
  name text not null,
  -- Nulo só em item criado para uma coleção.
  category_id uuid,
  status_id text not null,
  description text,
  notes text,
  link text,
  image jsonb,
  -- Nota, comentário e dia em que foi concluído.
  review jsonb,
  -- Onde a pessoa parou, como "T2 E5".
  progress text,
  -- Quero muito: sobe na lista.
  is_wanted boolean not null default false,
  collection_ids uuid[] not null default '{}',
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  synced_at timestamptz not null default now(),
  primary key (user_id, id)
);

-- O app baixa só o que mudou desde a última sincronização.
create index categories_synced_at on public.categories (user_id, synced_at);
create index collections_synced_at on public.collections (user_id, synced_at);
create index items_synced_at on public.items (user_id, synced_at);

-- 2) Conflitos: vale a alteração mais recente. E o que foi excluído perde o conteúdo.

create function public.keep_latest()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' and new.updated_at < old.updated_at then
    return null; -- A nuvem já tem uma versão mais nova: ignora esta.
  end if;
  if new.deleted_at is not null then
    -- Fica só a marca da exclusão, para os outros aparelhos ficarem sabendo. As
    -- colunas que a tabela não tem são ignoradas.
    new := jsonb_populate_record(new, '{
      "name": "", "status_names": null, "description": null, "notes": null,
      "link": null, "image": null, "cover": null, "review": null,
      "progress": null, "collection_ids": []
    }'::jsonb);
  end if;
  new.synced_at := now();
  return new;
end;
$$;

create trigger keep_latest before insert or update on public.categories
  for each row execute function public.keep_latest();
create trigger keep_latest before insert or update on public.collections
  for each row execute function public.keep_latest();
create trigger keep_latest before insert or update on public.items
  for each row execute function public.keep_latest();

-- 3) Segurança: cada usuário só acessa o que é dele ---------------------------

alter table public.categories enable row level security;
alter table public.collections enable row level security;
alter table public.items enable row level security;

revoke all on public.categories, public.collections, public.items
  from anon, authenticated;
grant select, insert, update on public.categories, public.collections, public.items
  to authenticated;

create policy "Só o dono" on public.categories for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy "Só o dono" on public.collections for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy "Só o dono" on public.items for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- 4) Fotos: pasta privada, em <id do usuário>/<arquivo> -----------------------

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', false, 5242880, array['image/*']);

create policy "Fotos: só o dono" on storage.objects for all to authenticated
  using (
    bucket_id = 'photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

-- 5) Excluir a conta pelo app ------------------------------------------------
-- Apaga só a conta de quem chama. Categorias, coleções e itens vão junto, pela
-- ligação das tabelas com a conta. As fotos, o app apaga antes.

create function public.delete_account()
returns void
language sql
security definer
set search_path = ''
as $$
  delete from auth.users where id = (select auth.uid());
$$;

revoke all on function public.delete_account() from public, anon;
grant execute on function public.delete_account() to authenticated;

commit;

-- Conferência: devem aparecer três linhas, todas com "true".
select tablename as tabela, rowsecurity as protegida
from pg_tables
where schemaname = 'public' and tablename in ('categories', 'collections', 'items')
order by tablename;
