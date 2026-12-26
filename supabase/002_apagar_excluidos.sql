-- Apaga do banco o conteúdo do que a pessoa exclui (nome, descrição, observações...).
-- Fica só a marca da exclusão, sem nada escrito. Rode uma vez no SQL Editor. Se algo
-- falhar, nada muda.

begin;

create or replace function public.keep_latest()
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

-- O que já estava excluído: gravar de novo faz a função acima limpar.
update public.categories set updated_at = updated_at where deleted_at is not null;
update public.collections set updated_at = updated_at where deleted_at is not null;
update public.items set updated_at = updated_at where deleted_at is not null;

commit;

-- Conferência: as duas colunas devem ter o mesmo número.
select
  count(*) as excluidos,
  count(*) filter (
    where name = '' and description is null and notes is null and link is null
      and image is null and review is null and progress is null
  ) as sem_conteudo
from public.items
where deleted_at is not null;
