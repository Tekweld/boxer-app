-- Itens novos do Supply (somente_2027 = true) entram na Revendas como "Pecas de produto" (provisorio, ate a classificacao pela BOM do Supply).
-- Aditiva: so cria a categoria, a config oculta do Hub e preenche categoria dos itens somente_2027 que estao sem categoria.
-- Nenhuma linha existente (somente_2027 = false) e tocada. O Supply e a base; ver docs/regras-de-preco.md.

insert into public.categorias (tabela_id, nome, ordem, categoria_grupo)
select 1, 'Peças de produto', 26, null
where not exists (select 1 from public.categorias where tabela_id = 1 and nome = 'Peças de produto');

-- Hub: categoria oculta, mesmo padrao da "PEÇAS" (grupo Pecas)
insert into comercial.hub_categoria_config (categoria_nome, grupo, grupo_ordem, ordem, oculta, ativo, reposicao)
select 'Peças de produto', 'Peças', 7, 5, true, true, false
where not exists (select 1 from comercial.hub_categoria_config where categoria_nome = 'Peças de produto');

update public.produtos
   set categoria_id = (select id from public.categorias where tabela_id = 1 and nome = 'Peças de produto')
 where tabela_id = 1 and somente_2027 = true and categoria_id is null;

-- Hub: a view le produtos com o token do usuario logado (que enxerga tudo). Sem este filtro, ter categoria_id faria
-- as pecas do Hub deixarem de ser "sem preco na tabela". Itens somente_2027 ficam fora do CTE "preco" (comportamento de hoje).
do $$
declare d text;
begin
  d := pg_get_viewdef('comercial.hub_v_catalogo'::regclass, true);
  if d ~ 'somente_2027' then return; end if;
  if d !~ 'pp\.ativo = true AND pp\.tabela_id = 1' then raise exception 'hub_v_catalogo: padrao do CTE preco nao encontrado'; end if;
  d := regexp_replace(d, '(pp\.ativo = true AND pp\.tabela_id = 1)', '\1 AND pp.somente_2027 = false');
  execute 'create or replace view comercial.hub_v_catalogo as ' || rtrim(d, ';');
end $$;
