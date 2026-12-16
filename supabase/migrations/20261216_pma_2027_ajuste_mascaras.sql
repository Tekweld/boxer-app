-- PMA 01/2027 (final, 16/12/2026): regra PMA = Hibrido 1 SP / 0,70 arredondado para cima a final 9; OPTIARC 120 (fora de linha) sai da lista.
-- Substitui a funcao do job 'virada-pma-2027' (01/01/2027 00:00 Brasilia). 37 itens ativos depois da virada.
create or replace function public.fn_virada_pma_2027()
 returns text
 language plpgsql
 set search_path to ''
as $function$
declare
  v_hoje date := (now() at time zone 'America/Sao_Paulo')::date;
  v_n int;
begin
  if v_hoje < date '2027-01-01' then
    return 'antes de 01/01/2027: nada feito';
  end if;

  insert into public.tabela_pma_itens (codigo, grupo, teto_hibrido, teto_ecommerce, pma_brl, ativo)
  values ('99939', 'media', 15, 5, 4269, true)
  on conflict (codigo) do nothing;

  update public.tabela_pma_itens t
     set pma_brl = v.pma, ativo = true
    from (values ('99304', 499), ('99023', 659), ('99302', 659), ('99486', 979), ('99487', 1499), ('99488', 1499), ('100207', 2199), ('1005023', 3409), ('99085', 1079), ('99489', 2899), ('99940', 3499), ('2005026', 5419), ('2005036', 6099), ('5005019', 6789), ('2005013', 8179), ('2005023', 8179), ('3005041', 1739), ('3005014', 3469), ('3005050', 4499), ('3005048', 4819), ('3005010', 6649), ('3005046', 7999), ('3005047', 7999), ('99939', 4269), ('4005001', 4729), ('2005030', 10199), ('7005012', 39), ('7005004', 129), ('7005005', 209), ('7005013', 209), ('7005014', 229), ('7005011', 459), ('99919', 459), ('7005007', 519), ('99061', 519), ('7005008', 829), ('99062', 829)) as v(codigo, pma)
   where t.codigo = v.codigo;
  get diagnostics v_n = row_count;

  update public.tabela_pma_itens set ativo = false where codigo in ('99086', '7005006');

  if v_n <> 37 then
    raise exception 'virada PMA 2027: esperava 37 itens atualizados, atualizou %', v_n;
  end if;

  perform cron.unschedule(jobid) from cron.job where jobname = 'virada-pma-2027';
  return 'PMA 01/27 aplicado: 37 itens ativos';
end;
$function$;
