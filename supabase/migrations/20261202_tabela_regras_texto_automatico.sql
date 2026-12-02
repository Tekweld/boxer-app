-- Texto das Regras gerado a partir dos multiplicadores e dos estados BMax (qualquer ajuste replica sozinho no texto)
-- Placeholders no campo "modelo": {{m:SEGMENTO:CLASSE:PORTE}} -> multiplicador da propria tabela (2 casas, virgula) | {{bmax_ufs}} -> UFs com BMax ativo
alter table public.tabela_regras add column if not exists modelo text;
comment on column public.tabela_regras.modelo is 'Texto com placeholders {{m:SEG:CL:PORTE}} e {{bmax_ufs}}; quando preenchido, conteudo e gerado automaticamente (trigger).';

create or replace function public.render_regras_modelo(p_modelo text, p_tabela int)
returns text language plpgsql stable set search_path = public as $$
declare r text := p_modelo; m record; v numeric; ufs text;
begin
  if p_modelo is null then return null; end if;
  for m in select distinct (g)[1] seg, (g)[2] cl, (g)[3] porte
           from (select regexp_matches(p_modelo, '\{\{m:([^:}]+):([0-9]+):([^}]+)\}\}', 'g') g) x loop
    select valor into v from multiplicadores where tabela_id = p_tabela and segmento = m.seg and classe = m.cl::int and porte = m.porte and categoria_grupo is null limit 1;
    r := replace(r, '{{m:' || m.seg || ':' || m.cl || ':' || m.porte || '}}', case when v is null then '—' else replace(to_char(v, 'FM990.00'), '.', ',') end);
  end loop;
  if position('{{bmax_ufs}}' in r) > 0 then
    select case when count(*) = 0 then 'nenhum estado'
                when count(*) = 1 then max(uf)
                else string_agg(uf, ', ' order by uf) filter (where rn < n) || ' e ' || max(uf) filter (where rn = n) end
      into ufs from (select uf, row_number() over (order by uf) rn, count(*) over () n from estados where bmax_ativo) q;
    r := replace(r, '{{bmax_ufs}}', ufs);
  end if;
  return r;
end $$;

create or replace function public.trg_regras_render() returns trigger language plpgsql as $$
begin
  if new.modelo is not null then new.conteudo := public.render_regras_modelo(new.modelo, new.tabela_id); end if;
  return new;
end $$;
drop trigger if exists trg_regras_render on public.tabela_regras;
create trigger trg_regras_render before insert or update on public.tabela_regras for each row execute function public.trg_regras_render();

create or replace function public.trg_regras_rerender() returns trigger language plpgsql security definer set search_path = public as $$
begin
  update public.tabela_regras set modelo = modelo where modelo is not null;
  return null;
end $$;
drop trigger if exists trg_regras_rerender_mult on public.multiplicadores;
create trigger trg_regras_rerender_mult after insert or update or delete on public.multiplicadores for each statement execute function public.trg_regras_rerender();
drop trigger if exists trg_regras_rerender_uf on public.estados;
create trigger trg_regras_rerender_uf after update of bmax_ativo on public.estados for each statement execute function public.trg_regras_rerender();
