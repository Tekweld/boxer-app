-- Ja aplicado em producao em 16/12/2026: Hub mostra itens somente_2027 com preco_futuro e a_partir = 1.
do $$
declare d text; f text; n int := 0;
  cond text := 'AND (pp.somente_2027 = false OR comercial.hub_fn_hoje_br() >= date ''2027-01-01'')';
  novo text := 'case when pp.somente_2027 then coalesce((select pf.pv_sp_novo from public.preco_futuro pf where pf.tabela_id = 1 and btrim(pf.codigo) = btrim(pp.codigo) limit 1), pp.pv_sp) else pp.pv_sp end';
begin
  foreach f in array array['hub_fn_precos_cliente','hub_fn_precos_parametro','hub_fn_precos_tabela'] loop
    select pg_get_functiondef(p.oid) into d from pg_proc p join pg_namespace s on s.oid=p.pronamespace where s.nspname='comercial' and p.proname=f;
    if position(cond in d) = 0 then raise exception 'filtro nao encontrado em %', f; end if;
    d := replace(d, cond, '');
    if f = 'hub_fn_precos_tabela' then
      if position('round(pp.pv_sp *' in d) = 0 then raise exception 'preco nao encontrado em %', f; end if;
      d := replace(d, 'round(pp.pv_sp *', 'round((' || novo || ') *');
    else
      if position('pp.pv_sp,' || chr(10) || '           pp.porte' in d) = 0 then raise exception 'preco nao encontrado em %', f; end if;
      d := replace(d, 'pp.pv_sp,' || chr(10) || '           pp.porte', novo || ' AS pv_sp,' || chr(10) || '           pp.porte');
    end if;
    execute d; n := n + 1;
  end loop;
  select pg_get_functiondef(p.oid) into d from pg_proc p join pg_namespace s on s.oid=p.pronamespace where s.nspname='comercial' and p.proname='hub_fn_precos_2027_base';
  if position('when pp.somente_2027 then null' in d) = 0 then raise exception 'a_partir nao encontrado'; end if;
  d := replace(d, 'when pp.somente_2027 then null', 'when pp.somente_2027 then 1');
  execute d; n := n + 1;
  if n <> 4 then raise exception 'esperava 4 funcoes'; end if;
  insert into public.log_alteracoes (usuario_email, tabela_ref, campo, valor_novo)
    values ('claude (pedido do Andre)', 'hub funcoes de preco', 'itens somente_2027', 'Hub mostra itens ocultos com preco 2027 (preco_futuro) desde ja, a_partir = 1, sem depender de estoque');
end $$;

