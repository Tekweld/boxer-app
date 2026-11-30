# Progresso e plano: admin com regra do Supply

## Estado atual
- `admin_supabase_novo.html` e uma **versao temporaria e descartavel** do admin. Le o espelho do Supply (`public.supply_itens_espelho`) e mostra a situacao de cada item. **Nao grava nada** em `produtos` nem em outra tabela.
- `admin_supabase.html` (admin em producao) **nao foi alterado** por esta frente.
- A tabela do Supply e somente leitura e pertence ao sistema do Supply; nao ha migration nem alteracao de banco nesta frente.

## Regra simulada (a validar)
- Ativos = ativo no Supply e sem `em_desenvolvimento`; preco, categoria e porte vem do cadastro atual.
- Fora de linha e excluidos continuam inativos, mesmo ativos no Supply.
- Itens do Supply sem cadastro aparecem so na tela: categoria "Teste", porte Pequenas, sem preco.
- Itens do admin que nao existem no Supply ficam como manuais (criacao manual: etapa futura).
- Botao "De-para Supply (CSV)" exporta os alertas para decisao.

## Se a versao teste for descartada
1. `git rm admin_supabase_novo.html` (nenhum outro arquivo o referencia).
2. Nao ha nada a desfazer no banco: nenhuma migration, coluna ou dado foi criado para esta frente.
3. Este arquivo pode ser apagado junto.

## Se a versao teste for aprovada (proximos passos, nada feito ainda)
1. Validar o CSV de de-para com o negocio (coluna "decisao").
2. Decidir como marcar item manual (ex.: coluna `origem` em `produtos`) e criar migration versionada em `supabase/migrations`.
3. Aplicar a regra no `admin_supabase.html` (copiar a logica do `novo`), em PR separado, e so entao remover `admin_supabase_novo.html`.
4. Antes de aplicar no banco, exportar backup de `produtos` (status) para permitir reversao.
