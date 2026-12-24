-- "Como foi?" dos itens: nota, comentário e data em que foi concluído.
-- Rode no SQL Editor antes de instalar a versão do app que usa o campo. Pode
-- rodar mais de uma vez: se a coluna já existir, nada muda.

alter table public.items add column if not exists review jsonb;

-- Faz a API enxergar a coluna nova na hora.
notify pgrst, 'reload schema';

-- Conferência: deve aparecer uma linha, "review" e "jsonb".
select column_name as coluna, data_type as tipo
from information_schema.columns
where table_schema = 'public' and table_name = 'items' and column_name = 'review';
