-- Itens "somente 2027": cadastrados no admin de producao, ocultos da tabela atual e do Hub,
-- visiveis apenas para usuario logado (tabela-de-precos-2027-v2.html).
-- ADITIVA: uma coluna com default false (nenhum item existente muda) e a politica de leitura publica
-- passa a excluir somente_2027. A politica de leitura autenticada (leitura_autenticada_produtos) nao muda.

alter table public.produtos add column if not exists somente_2027 boolean not null default false;
comment on column public.produtos.somente_2027 is 'true = item oculto da tabela atual, do Hub e da leitura publica (anon); so usuario logado ve (tabela 2027 v2). Cadastrado pela regra do Supply no admin.';

drop policy if exists leitura_publica_produtos on public.produtos;
create policy leitura_publica_produtos on public.produtos
  for select
  using ((ativo = true) and (pv_sp > (0)::numeric) and (somente_2027 = false));
