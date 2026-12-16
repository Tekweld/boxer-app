-- Ja aplicado em producao em 16/12/2026: item oculto (somente_2027) com pv_sp>0 deixa de ser sem_preco_tabela no catalogo do Hub.
do $$
declare d text; n int;
begin
  select pg_get_viewdef('comercial.hub_v_catalogo'::regclass, false) into d;
  if position('(pr.sku_norm IS NULL) AS sem_preco_tabela' in d) = 0 then raise exception 'trecho sem_preco_tabela nao encontrado'; end if;
  if position('fotos AS (' in d) = 0 or position('LEFT JOIN fotos f ON' in d) = 0 then raise exception 'trechos de CTE/join nao encontrados'; end if;
  d := replace(d, 'fotos AS (', 'tem_preco AS (SELECT DISTINCT upper(TRIM(BOTH FROM tp0.codigo)) AS sku_norm FROM produtos tp0 WHERE tp0.ativo = true AND tp0.tabela_id = 1 AND tp0.pv_sp > 0), fotos AS (');
  d := replace(d, 'LEFT JOIN fotos f ON', 'LEFT JOIN tem_preco tp ON (tp.sku_norm = upper(TRIM(BOTH FROM p.sku))) LEFT JOIN fotos f ON');
  d := replace(d, '(pr.sku_norm IS NULL) AS sem_preco_tabela', '(pr.sku_norm IS NULL AND tp.sku_norm IS NULL) AS sem_preco_tabela');
  execute 'create or replace view comercial.hub_v_catalogo as ' || d;
  insert into public.log_alteracoes (usuario_email, tabela_ref, campo, valor_novo)
    values ('claude (pedido do Andre)', 'comercial.hub_v_catalogo', 'sem_preco_tabela', 'item oculto (somente_2027) com pv_sp>0 deixa de ser marcado sem preco na tabela');
end $$;


