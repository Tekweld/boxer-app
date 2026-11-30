-- Importa aumentos por SKU (planilha Aumentos_SKUs.xlsx) no plano 'Reajuste JAN/2027'.
-- Rodar no SQL Editor do Supabase (projeto boxer-sistemas). Nao altera precos: so registra regras.
-- Ajuste a lista de tabelas abaixo se os SKUs tambem valerem em outras (1=Revendas, 2=BMAX, 3=Revendas Teste).
do $$
declare v_plano uuid; v_tabs int[] := array[1]; v_t int; v_n int;
begin
  select id into v_plano from public.reajuste_planos where nome = 'Reajuste JAN/2027' and ativo order by criado_em desc limit 1;
  if v_plano is null then raise exception 'Plano Reajuste JAN/2027 nao encontrado'; end if;
  foreach v_t in array v_tabs loop
    insert into public.reajuste_regras (plano_id, tabela_id, escopo, codigo, percentual, observacao, criado_por)
    select v_plano, v_t, 'sku', s.codigo, s.pct, 'Planilha Aumentos_SKUs', 'importacao'
    from (values
    ('99489', 5.0),
    ('99488', 5.0),
    ('2005026', 5.0),
    ('99487', 8.0),
    ('2005013', 5.0),
    ('99023', 3.0),
    ('99486', 5.0),
    ('99085', 0.0),
    ('99289', -8.0),
    ('3005046', 0.0),
    ('3005014', 2.0),
    ('99940', 5.0),
    ('3005010', 0.0),
    ('1570003', 0.0),
    ('5005019', 0.0),
    ('7005004', 4.0),
    ('7005005', 0.0),
    ('99599', -4.0),
    ('1005023', 8.0),
    ('2005023', 5.0),
    ('99304', 2.0),
    ('99302', -6.0),
    ('2005035', 0.0),
    ('3005041', 5.0),
    ('3005048', 10.0),
    ('7005011', 2.0),
    ('99043', 0.0),
    ('4005007', 8.0),
    ('4005006', 8.0),
    ('99939', 4.0),
    ('2005036', 5.0),
    ('99968', -5.0),
    ('2005034', -5.0),
    ('99082', 3.0),
    ('2005041', 5.0),
    ('4005016', 5.0),
    ('1570001', -5.0),
    ('330053', 5.0),
    ('4005015', 5.0),
    ('7005008', 0.0),
    ('99305', 2.0),
    ('99969', -8.0),
    ('1570024', -15.0),
    ('7005007', 10.0),
    ('3005026', 10.0),
    ('3005050', 8.0),
    ('99303', 0.0),
    ('99919', 0.0),
    ('2005042', 4.0),
    ('3005047', 4.0),
    ('99065', 0.0),
    ('703725', 0.0),
    ('3005024', 10.0),
    ('703553', 0.0),
    ('100207', 0.0),
    ('1570007', 0.0)
    ) as s(codigo, pct)
    where exists (select 1 from public.produtos p where p.tabela_id = v_t and p.codigo = s.codigo)
    on conflict do nothing;
    get diagnostics v_n = row_count;
    raise notice 'tabela %: % regras de SKU inseridas', v_t, v_n;
    -- DEMAIS: regra da tabela inteira; SKUs listados (inclusive os 0%) mantem a propria regra por precedencia
    insert into public.reajuste_regras (plano_id, tabela_id, escopo, percentual, observacao, criado_por)
    values (v_plano, v_t, 'tabela', 7.0, 'Planilha Aumentos_SKUs: DEMAIS', 'importacao') on conflict do nothing;
  end loop;
end $$;

-- Conferencia: SKUs da planilha que nao existem em produtos (tabela 1)
select s.codigo from (values ('99489'), ('99488'), ('2005026'), ('99487'), ('2005013'), ('99023'), ('99486'), ('99085'), ('99289'), ('3005046'), ('3005014'), ('99940'), ('3005010'), ('1570003'), ('5005019'), ('7005004'), ('7005005'), ('99599'), ('1005023'), ('2005023'), ('99304'), ('99302'), ('2005035'), ('3005041'), ('3005048'), ('7005011'), ('99043'), ('4005007'), ('4005006'), ('99939'), ('2005036'), ('99968'), ('2005034'), ('99082'), ('2005041'), ('4005016'), ('1570001'), ('330053'), ('4005015'), ('7005008'), ('99305'), ('99969'), ('1570024'), ('7005007'), ('3005026'), ('3005050'), ('99303'), ('99919'), ('2005042'), ('3005047'), ('99065'), ('703725'), ('3005024'), ('703553'), ('100207'), ('1570007')) as s(codigo)
where not exists (select 1 from public.produtos p where p.tabela_id = 1 and p.codigo = s.codigo);
