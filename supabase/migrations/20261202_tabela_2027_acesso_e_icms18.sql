-- Tabela JAN/2027 (pagina tabela-de-precos-2027-v2.html)
-- ADITIVA: nao altera public.tabela_acesso() nem nenhuma tabela existente alem de acrescentar uma coluna em estados.
-- NAO APLICADA em producao: aplicar so com o OK do gerente comercial.

-- 1) Acesso da 2027: qualquer e-mail que confirmou o codigo ve preco e disponibilidade;
--    gerar orcamento (grava no ZEN) so para quem ja era liberado OU e vendedor ativo do ZEN (comercial.hub_representantes).
create or replace function public.tabela_acesso_2027()
returns jsonb
language plpgsql stable security definer set search_path = ''
as $$
declare
  v_base jsonb; v_uid uuid := auth.uid(); v_email text; v_sid uuid; v_criada timestamptz; v_rep record;
  v_dias constant int := 15;
begin
  v_base := public.tabela_acesso();
  if coalesce((v_base->>'permitido')::boolean, false) then
    return v_base || jsonb_build_object('pode_orcar', true);
  end if;
  -- sem login, sem codigo, sessao expirada ou e-mail desativado continuam barrados (mesma regra da tabela atual)
  if v_uid is null or coalesce(v_base->>'motivo','') <> 'nao_liberado' then
    return v_base;
  end if;
  select email into v_email from auth.users where id = v_uid;
  begin v_sid := (auth.jwt() ->> 'session_id')::uuid; exception when others then v_sid := null; end;
  select coalesce(refreshed_at at time zone 'utc', created_at) into v_criada from auth.sessions where id = v_sid;
  select * into v_rep from comercial.hub_representantes where lower(email) = lower(v_email) and ativo limit 1;
  if found then
    return jsonb_build_object('permitido', true, 'teste', false, 'nome', coalesce(v_rep.nome, v_email),
      'origem', 'zen_representante', 'role', 'representante', 'pode_orcar', true,
      'sessao_expira_em', v_criada + make_interval(days => v_dias));
  end if;
  return jsonb_build_object('permitido', true, 'teste', false, 'nome', v_email,
    'origem', 'leitor', 'role', 'leitor', 'pode_orcar', false,
    'sessao_expira_em', v_criada + make_interval(days => v_dias));
end $$;
revoke all on function public.tabela_acesso_2027() from public, anon;
grant execute on function public.tabela_acesso_2027() to authenticated, service_role;

-- 2) Fator ICMS 18% (SP) -> 4% (fora de SP): coluna propria em estados. SP = 1,000. A pagina so usa quando ICMS18_ATIVO=true.
alter table public.estados add column if not exists mult_icms18 numeric(8,4);
update public.estados set mult_icms18 = case when uf = 'SP' then 1.000 else 0.750 end where mult_icms18 is null;
comment on column public.estados.mult_icms18 is 'Multiplicador para itens com ICMS 18% em SP e 4% fora de SP (substitui mult_4_icms nesses itens). Definido em 01/12/2026: 0,75; SP 1,000.';
