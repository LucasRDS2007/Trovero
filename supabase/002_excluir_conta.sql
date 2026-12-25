-- Excluir a conta pelo app. Rode uma vez no SQL Editor.

begin;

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

-- Conferência: deve aparecer uma linha, com "true" e "false".
select
  has_function_privilege('authenticated', 'public.delete_account()', 'execute') as quem_entrou_pode,
  has_function_privilege('anon', 'public.delete_account()', 'execute') as quem_nao_entrou_pode;
