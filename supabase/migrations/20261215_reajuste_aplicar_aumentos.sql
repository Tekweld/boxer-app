-- Troca "aplicar reducoes agora" por "aplicar aumentos do plano" (liberado so a partir da vigencia).
-- Plano = todas as regras ativas (aumentos e eventuais reducoes pontuais). Aplicacao atomica, com log e trava.

drop function if exists public.reajuste_aplicar_reducoes(uuid);

-- Publicar: passa a incluir todas as regras ativas; nao publica plano ja aplicado/cancelado.
create or replace function public.reajuste_publicar(p_plano uuid)
returns integer language plpgsql security invoker set search_path = public as $$
declare v_n integer; v_vig date; v_st text;
begin
  if not public.eh_perfil_admin() then raise exception 'acesso restrito a administradores'; end if;
  select vigencia, status into v_vig, v_st from public.reajuste_planos where id = p_plano and ativo;
  if not found then raise exception 'Plano nao encontrado'; end if;
  if v_st in ('aplicado','cancelado') then raise exception 'Plano % nao pode ser publicado', v_st; end if;
  delete from public.preco_futuro where true;
  insert into public.preco_futuro (plano_id, tabela_id, codigo, pv_sp_atual, pv_sp_novo, percentual, vigencia, publicado_por)
    select p_plano, s.tabela_id, s.codigo, s.pv_atual, s.pv_novo, s.percentual, v_vig, auth.jwt()->>'email'
    from public.reajuste_simular(p_plano) s where s.percentual <> 0 and s.pv_novo <> s.pv_atual;
  get diagnostics v_n = row_count;
  insert into public.log_alteracoes (usuario_id, usuario_email, tabela_ref, campo, valor_novo)
    values (auth.uid(), auth.jwt()->>'email', 'preco_futuro', 'publicar', v_n || ' precos futuros publicados');
  return v_n;
end $$;

-- Aplica o plano em produtos.pv_sp. So a partir da vigencia (horario de Brasilia), uma unica vez.
create or replace function public.reajuste_aplicar_aumentos(p_plano uuid)
returns table(produto_id int, tabela_id int, codigo text, modelo text, pv_anterior numeric, pv_novo numeric, percentual numeric)
language plpgsql security invoker set search_path = public as $$
#variable_conflict use_column
declare v_email text := auth.jwt()->>'email'; v_plano public.reajuste_planos%rowtype; v_n integer;
begin
  if not public.eh_perfil_admin() then raise exception 'acesso restrito a administradores'; end if;
  select * into v_plano from public.reajuste_planos where id = p_plano and ativo;
  if not found then raise exception 'Plano nao encontrado'; end if;
  if v_plano.status in ('aplicado','cancelado') then raise exception 'Plano ja esta %', v_plano.status; end if;
  if v_plano.vigencia is null then raise exception 'Defina a vigencia do plano antes de aplicar'; end if;
  if (now() at time zone 'America/Sao_Paulo')::date < v_plano.vigencia then
    raise exception 'Aplicacao liberada somente a partir de %', to_char(v_plano.vigencia, 'DD/MM/YYYY');
  end if;
  create temp table _aum on commit drop as
    select s.* from public.reajuste_simular(p_plano) s where s.percentual <> 0 and s.pv_novo <> s.pv_atual;
  update public.produtos p set pv_sp = a.pv_novo, atualizado_em = now()
    from _aum a where p.id = a.produto_id and p.pv_sp = a.pv_atual;
  get diagnostics v_n = row_count;
  if v_n <> (select count(*) from _aum) then
    raise exception 'Preco mudou durante a aplicacao; nada foi gravado. Tente novamente';
  end if;
  insert into public.log_alteracoes (usuario_id, usuario_email, tabela_ref, registro_id, campo, valor_anterior, valor_novo)
    select auth.uid(), v_email, 'produtos', a.produto_id, 'pv_sp (aumento plano ' || v_plano.nome || ')', a.pv_atual::text, a.pv_novo::text from _aum a;
  update public.tabelas t set atualizado_em = now() where t.id in (select distinct a.tabela_id from _aum a);
  update public.reajuste_planos set status = 'aplicado', aplicado_em = now(), aplicado_por = v_email, atualizado_em = now() where id = p_plano;
  delete from public.preco_futuro where true;
  insert into public.log_alteracoes (usuario_id, usuario_email, tabela_ref, campo, valor_novo)
    values (auth.uid(), v_email, 'reajuste_planos', 'aplicar_aumentos', v_plano.nome || ': ' || v_n || ' produtos reajustados');
  return query select a.produto_id, a.tabela_id, a.codigo, a.modelo, a.pv_atual, a.pv_novo, a.percentual from _aum a order by a.codigo;
end $$;
