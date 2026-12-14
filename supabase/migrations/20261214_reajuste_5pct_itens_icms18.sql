-- JAN/2027: +5% de lista nos itens com ICMS >= 17% em SP (decisao do Andre, 14/12/2026).
-- Motivo: o fator ICMS 18% (estados.mult_icms18 = 0,75, fora de SP) reduz esses itens fora de SP; o aumento de lista
-- compensa parte disso. O fator 0,75 e mantido.
-- Entram: todos os itens ativos da tabela 1 com icms >= 17.
-- NAO entram: itens do PMA 01/27 (38 itens, inclui as maquinas e as 12 mascaras), arames (1570001, 1570003, 1570024)
-- e reguladores (1570007, 1570008, 1570019, 1570020, 1570021). Itens que ja tem reajuste publicado (Luva MIG MAG +5%,
-- Luva MMA LIGHT +8%, Regua de inox +8%) ficam como estao.
-- Efeito: grava (a) uma regra sku de +5% no plano "Reajuste JAN/2027", para que um novo "Publicar" no Admin mantenha o
-- aumento, e (b) as linhas em preco_futuro, que a tabela 2027 e o Hub leem. BMAX (tabela 2) nao e alterada.
-- Idempotente: so cria o que ainda nao existe.

do $$
declare
  v_plano uuid := '2f2772c0-f1bd-4346-9481-baeeb4d4492c';
  v_vig date;
  v_regras int; v_futuros int;
begin
  select vigencia into v_vig from public.reajuste_planos where id = v_plano;
  if v_vig is null then raise exception 'plano JAN/2027 nao encontrado'; end if;

  create temp table _sel on commit drop as
    select p.codigo, p.pv_sp
      from public.produtos p
     where p.tabela_id = 1 and p.ativo and p.pv_sp > 0 and p.icms >= 17
       and btrim(p.codigo) not in (
         '99304','99023','99302','99486','99487','99488','100207','1005023','99085','99489','99940','2005026','2005036',
         '5005019','2005013','2005023','3005041','3005014','3005050','3005048','3005010','3005046','3005047','99939',
         '4005001','2005030','7005012','7005004','7005005','7005013','7005014','7005006','7005011','99919','7005007',
         '99061','7005008','99062',
         '1570001','1570003','1570024',
         '1570007','1570008','1570019','1570020','1570021')
       and not exists (select 1 from public.preco_futuro f where f.tabela_id = 1 and btrim(f.codigo) = btrim(p.codigo));

  insert into public.reajuste_regras (plano_id, tabela_id, escopo, codigo, percentual, observacao, criado_por, ativo)
    select v_plano, 1, 'sku', s.codigo, 5, 'Decisao 14/12/2026: +5% nos itens ICMS 18% fora do PMA (exceto arames e reguladores)', 'claude (decisao do Andre)', true
      from _sel s
     where not exists (select 1 from public.reajuste_regras r
                        where r.plano_id = v_plano and r.tabela_id = 1 and r.escopo = 'sku' and r.codigo = s.codigo and r.ativo);
  get diagnostics v_regras = row_count;

  insert into public.preco_futuro (plano_id, tabela_id, codigo, pv_sp_atual, pv_sp_novo, percentual, vigencia, publicado_por)
    select v_plano, 1, s.codigo, s.pv_sp, round(s.pv_sp * 1.05, 2), 5, v_vig, 'claude (decisao do Andre 14/12/2026)'
      from _sel s
    on conflict (tabela_id, codigo) do nothing;
  get diagnostics v_futuros = row_count;

  insert into public.log_alteracoes (usuario_email, tabela_ref, campo, valor_novo)
    values ('claude (decisao do Andre)', 'preco_futuro', '+5% itens ICMS18 fora do PMA', v_regras || ' regras, ' || v_futuros || ' precos futuros');
end $$;
