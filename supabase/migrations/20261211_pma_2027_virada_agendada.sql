-- PMA 01/27: troca agendada da lista e dos valores para 01/01/2027 00:00 (Brasília).
--
-- Decisão do André em 11/12/2026: lista nova do PMA, valores do PMA e tabela de
-- preços mudam todos no mesmo dia, 01/01/2027 (substitui a data 04/01 decidida em 04/12).
-- A tabela de preços já vira sozinha nessa hora (Hub: hub_fn_hoje_br() >= 2027-01-01;
-- página v2 já mostra 2027). Só o PMA precisava de agendamento.
--
-- Fonte dos valores: Tabela de Preços\PMA 2027\Tabela PMA raiz_2027.xlsx, aba "01-27"
-- (versão final de 04/12/2026, 38 itens).
--
-- O que muda em public.tabela_pma_itens na virada:
--   * pma_brl dos 38 itens passa para o PMA 01/27;
--   * entram (ativo = true): 100207 DURAMAX 250, 99940 MIGFLEX 180 BV (já existiam inativos)
--     e 99939 HARDCUT 52 BV (novo, grupo media, teto do grupo 15/5);
--   * sai (ativo = false): 99086 COMBO MIG 0 + OPTIARC 70. A linha fica gravada.
--   * tetos (teto_hibrido / teto_ecommerce) e grupos dos itens existentes não mudam.
--
-- Idempotente: pode rodar de novo sem efeito. Antes de 01/01 (horário de Brasília) não faz nada.
-- Depois de rodar, o job se desagenda.

create or replace function public.fn_virada_pma_2027()
returns text
language plpgsql
set search_path = ''
as $$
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
    from (values
      ('99304', 499), ('99023', 659), ('99302', 659), ('99486', 979), ('99487', 1499),
      ('99488', 1499), ('100207', 2199), ('1005023', 3409),
      ('99085', 1079), ('99489', 2899), ('99940', 3499), ('2005026', 5419), ('2005036', 6099),
      ('5005019', 6789), ('2005013', 8179), ('2005023', 8179),
      ('3005041', 1739), ('3005014', 3469), ('3005050', 4499), ('3005048', 4819),
      ('3005010', 6649), ('3005046', 7999), ('3005047', 7999),
      ('99939', 4269), ('4005001', 4729),
      ('2005030', 10199),
      ('7005012', 39), ('7005004', 129), ('7005005', 199), ('7005013', 209), ('7005014', 209),
      ('7005006', 369), ('7005011', 419), ('99919', 439), ('7005007', 519), ('99061', 519),
      ('7005008', 799), ('99062', 799)
    ) as v(codigo, pma)
   where t.codigo = v.codigo;
  get diagnostics v_n = row_count;

  update public.tabela_pma_itens set ativo = false where codigo = '99086';

  if v_n <> 38 then
    raise exception 'virada PMA 2027: esperava 38 itens atualizados, atualizou %', v_n;
  end if;

  perform cron.unschedule(jobid) from cron.job where jobname = 'virada-pma-2027';
  return 'PMA 01/27 aplicado: 38 itens ativos';
end;
$$;

-- Só o agendador (postgres) roda; ninguém chama pela API.
revoke all on function public.fn_virada_pma_2027() from public, anon, authenticated;

-- 03:00 UTC de 01/01 = 00:00 de Brasília.
select cron.schedule('virada-pma-2027', '0 3 1 1 *', 'select public.fn_virada_pma_2027()');
