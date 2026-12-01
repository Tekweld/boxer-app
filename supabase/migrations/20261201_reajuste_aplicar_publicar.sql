-- Reajuste JAN/2027: (1) aplicar AGORA as reducoes do plano, (2) publicar precos futuros para a tabela JAN/2027.
-- Rodar no SQL Editor do Supabase (projeto boxer-sistemas). Depende de 20261126_reajuste_planejamento.sql.

-- (2) Tabela publica de precos futuros (so existe linha quando o admin publica)
create table if not exists public.preco_futuro (
  id bigint generated always as identity primary key,
  plano_id uuid not null references public.reajuste_planos(id),
  tabela_id integer not null references public.tabelas(id),
  codigo text not null,
  pv_sp_atual numeric not null,
  pv_sp_novo numeric not null,
  percentual numeric(7,3) not null,
  vigencia date,
  publicado_em timestamptz not null default now(),
  publicado_por text,
  unique (tabela_id, codigo)
);
alter table public.preco_futuro enable row level security;
create policy preco_futuro_leitura on public.preco_futuro for select using (true);
create policy preco_futuro_admin_ins on public.preco_futuro for insert with check (public.eh_perfil_admin());
create policy preco_futuro_admin_del on public.preco_futuro for delete using (public.eh_perfil_admin());

-- (1) Aplica, de forma atomica, as regras com percentual NEGATIVO do plano em produtos.pv_sp.
-- Grava log por produto, atualiza tabelas.atualizado_em e DESATIVA essas regras (para nao reduzir duas vezes
-- nem entrarem na tabela JAN/2027). Retorna o que mudou (para backup e comunicado).
create or replace function public.reajuste_aplicar_reducoes(p_plano uuid)
returns table(produto_id int, tabela_id int, codigo text, modelo text, pv_anterior numeric, pv_novo numeric, percentual numeric)
language plpgsql security invoker set search_path = public as $$
#variable_conflict use_column
declare v_email text := auth.jwt()->>'email';
begin
  if not public.eh_perfil_admin() then raise exception 'acesso restrito a administradores'; end if;
  create temp table _red on commit drop as
    select s.* from public.reajuste_simular(p_plano) s where s.percentual < 0 and s.pv_novo <> s.pv_atual;
  update public.produtos p set pv_sp = r.pv_novo, atualizado_em = now()
    from _red r where p.id = r.produto_id and p.pv_sp = r.pv_atual;
  insert into public.log_alteracoes (usuario_id, usuario_email, tabela_ref, registro_id, campo, valor_anterior, valor_novo)
    select auth.uid(), v_email, 'produtos', r.produto_id, 'pv_sp (reducao plano JAN/2027)', r.pv_atual::text, r.pv_novo::text from _red r;
  update public.tabelas t set atualizado_em = now() where t.id in (select distinct r.tabela_id from _red r);
  update public.reajuste_regras set ativo = false where plano_id = p_plano and ativo and percentual < 0;
  insert into public.log_alteracoes (usuario_id, usuario_email, tabela_ref, campo, valor_novo)
    values (auth.uid(), v_email, 'reajuste_planos', 'aplicar_reducoes', (select count(*) from _red)::text || ' produtos reduzidos');
  return query select r.produto_id, r.tabela_id, r.codigo, r.modelo, r.pv_atual, r.pv_novo, r.percentual from _red r order by r.codigo;
end $$;

-- Publica os precos futuros do plano (substitui a publicacao anterior). Recusa se ainda houver reducao nao aplicada.
create or replace function public.reajuste_publicar(p_plano uuid)
returns integer language plpgsql security invoker set search_path = public as $$
declare v_n integer; v_vig date;
begin
  if not public.eh_perfil_admin() then raise exception 'acesso restrito a administradores'; end if;
  if exists (select 1 from public.reajuste_regras where plano_id = p_plano and ativo and percentual < 0) then
    raise exception 'Ainda ha reducoes nao aplicadas neste plano. Aplique as reducoes antes de publicar.';
  end if;
  select vigencia into v_vig from public.reajuste_planos where id = p_plano;
  delete from public.preco_futuro where true;
  insert into public.preco_futuro (plano_id, tabela_id, codigo, pv_sp_atual, pv_sp_novo, percentual, vigencia, publicado_por)
    select p_plano, s.tabela_id, s.codigo, s.pv_atual, s.pv_novo, s.percentual, v_vig, auth.jwt()->>'email'
    from public.reajuste_simular(p_plano) s where s.percentual > 0 and s.pv_novo <> s.pv_atual;
  get diagnostics v_n = row_count;
  insert into public.log_alteracoes (usuario_id, usuario_email, tabela_ref, campo, valor_novo)
    values (auth.uid(), auth.jwt()->>'email', 'preco_futuro', 'publicar', v_n || ' precos futuros publicados');
  return v_n;
end $$;

create or replace function public.reajuste_despublicar()
returns integer language plpgsql security invoker set search_path = public as $$
declare v_n integer;
begin
  if not public.eh_perfil_admin() then raise exception 'acesso restrito a administradores'; end if;
  delete from public.preco_futuro where true;
  get diagnostics v_n = row_count;
  insert into public.log_alteracoes (usuario_id, usuario_email, tabela_ref, campo, valor_novo)
    values (auth.uid(), auth.jwt()->>'email', 'preco_futuro', 'despublicar', 'tabela JAN/2027 despublicada');
  return v_n;
end $$;
