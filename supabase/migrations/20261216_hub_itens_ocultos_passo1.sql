-- Ja aplicado em producao em 16/12/2026. Passo 1 (filtro por data) foi superado pelo passo 2: aplicar em ordem so em banco novo.
do $$
declare d text; f text; n int := 0;
begin
  foreach f in array array['hub_fn_precos_cliente','hub_fn_precos_parametro','hub_fn_precos_tabela'] loop
    select pg_get_functiondef(p.oid) into d from pg_proc p join pg_namespace s on s.oid=p.pronamespace where s.nspname='comercial' and p.proname=f;
    if d !~ 'pp\.somente_2027 = false' then raise exception 'filtro nao encontrado em %', f; end if;
    d := replace(d, 'pp.somente_2027 = false', '(pp.somente_2027 = false OR comercial.hub_fn_hoje_br() >= date ''2027-01-01'')');
    execute d; n := n + 1;
  end loop;
  select pg_get_functiondef(p.oid) into d from pg_proc p join pg_namespace s on s.oid=p.pronamespace where s.nspname='comercial' and p.proname='hub_fn_precos_2027_base';
  if d ~ 'when pp\.somente_2027' then raise exception '2027_base ja ajustada'; end if;
  if position('then 1' || chr(10) || '                when coalesce(hp.chegada_fev_qtd' in d) = 0 then raise exception 'trecho a_partir nao encontrado'; end if;
  d := replace(d, 'then 1' || chr(10) || '                when coalesce(hp.chegada_fev_qtd', 'then 1' || chr(10) || '                when pp.somente_2027 then null' || chr(10) || '                when coalesce(hp.chegada_fev_qtd');
  execute d; n := n + 1;
  if n <> 4 then raise exception 'esperava 4 funcoes'; end if;
  insert into public.log_alteracoes (usuario_email, tabela_ref, campo, valor_novo)
    values ('claude (pedido do Andre)', 'hub funcoes de preco', 'itens somente_2027', 'a partir de 01/01/2027 o Hub mostra preco dos itens ocultos; antes disso continuam sem preco, sem a_partir por estoque');
end $$;

