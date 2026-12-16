# Regras de formação de preço da tabela

Valem para `tabela-de-precos.html` (produção), `tabela-de-precos-2027-v2.html` (tabela futura) e para `propostas/` (BMAX). Contexto específico da tabela JAN/2027: [TABELA-JAN-2027.md](TABELA-JAN-2027.md).

## Fórmula

```
Preço de tabela = PV SP × fator ICMS ÷ (1 − Mult Total % ÷ 100)
Preço final     = Preço de tabela × Multiplicador (segmento · classe · porte ou categoria)
```

- O **Mult Total %** é guardado como percentual (6,1164 = 6,1164%). A divisão por 100 acontece **uma vez só**, dentro dos parênteses: `1 − 6,1164 ÷ 100 = 0,938836`.
- O resultado é sempre dividido por esse valor, então quanto maior o Mult Total %, maior o preço.
- Mult Total % de 100 ou mais quebra a conta (divisão por zero ou negativa); o admin só aceita valores entre 0 e 100.

## Onde ficam os números (aba **Estados** do admin)

Tabela `estados`, uma linha por UF. É **compartilhada por todas as telas** (Revendas, BMAX, teste, 2027, propostas): editar um estado muda o preço em todas.

| Campo | Significado |
|---|---|
| `mult_total` (**Mult Total %**) | Acréscimo por conta do **frete do estado**. Cada UF tem uma dificuldade de frete diferente; este percentual equaliza os preços de tabela entre os estados, **antes** de aplicar o multiplicador de segmento/classe. SP = 1,5. |
| `mult_4_icms` (**Mult 4% ICMS**) | Redução de ICMS para vendas fora de SP, para itens com ICMS de **8,8%** em SP. 0,925 em todas as UFs exceto SP, que é 1,000. |
| `mult_icms18` (**Mult ICMS 18% → 4%**) | O mesmo conceito, para itens com ICMS de **18%** em SP e 4% fora de SP. Substitui `mult_4_icms` nesses itens (SP = 1,000). Valor definido em 01/12/2026: 0,75 em todas as UFs exceto SP. |

Como o fator de ICMS é escolhido: item com ICMS ≥ 17% em SP e UF diferente de SP usa `mult_icms18`; todos os outros usam `mult_4_icms`. Essa regra está em `fatorUF()` na `tabela-de-precos-2027-v2.html`.

**Situação atual (dez/2026):** a regra do ICMS 18% está **ligada** (desde 08/12/2026; não há chave no código: vale o que estiver em `estados.mult_icms18`, para desligar iguala-se ao `mult_4_icms`) **na tabela 2027 v2 e no preço 2027 do Hub** (a mesma coluna, lida ao vivo). A tabela de produção (`tabela-de-precos.html`) e as propostas ainda aplicam `mult_4_icms` (0,925) a todos os itens, inclusive os de 18%. Com o 0,75, itens de 18% fora de SP ficam cerca de 19% mais baratos (0,75 ÷ 0,925 = 0,811). Preço de referência validado: Arame Mig E70S-6 5Kg (cód. 1570001, PV SP R$ 88,49) = R$ 89,84 em SP, R$ 70,69 em MG e R$ 73,90 em AM. Para mudar o valor, edite a coluna na aba Estados do admin.

## Onde a fórmula está no código

| Arquivo | Pontos |
|---|---|
| `tabela-de-precos.html` | cálculo da linha de cada produto |
| `tabela-de-precos-2027-v2.html` | `fatorUF()` e 3 cálculos (tabela, linha selecionada, exportação de disponibilidade) |
| `propostas/gerenciar.html` | `calcularPrecoItem()` e `salvarPolitica()` (recálculo ao trocar a política) |

Se a fórmula mudar, os pontos acima precisam mudar juntos. Os arredondamentos diferem hoje (a proposta arredonda a 2 casas depois do multiplicador; a tabela só formata na exibição).

## Cadastro de itens novos e regra do Supply

O botão **Sincronizar PDM** do `admin_supabase.html` roda dois passos: a atualização de descrição/foto pelo PDM (API do Hub, como sempre) e a **regra do Supply**. A regra lê o espelho `supply_itens_espelho` (sincronizado todo dia 06:30, legível só por administrador) e classifica cada código:

| Situação no Supply | Significado |
|---|---|
| ativo | alguma linha com `ativo = true` e `em_desenvolvimento = false` |
| em desenvolvimento | só linhas ativas em desenvolvimento |
| inativo | nenhuma linha ativa |
| manual | o código não existe no Supply |

- **Itens que já existem nunca são alterados** pela regra (preço, porte, ICMS, IPI, NCM, modelo, categoria, status). A única gravação é `INSERT` de códigos que não existem em **nenhuma** tabela (Revendas, BMAX ou Teste), em qualquer status.
- Itens ativos no Supply **sem cadastro** viram linhas na **Revendas** com `somente_2027 = true`, `pv_sp = 0`, categoria provisória **"Peças de produto"**, porte Pequenas, ICMS/IPI 0 e NCM formatado. Antes de gravar, o admin mostra uma prévia e pede confirmação.
- Itens ativos no admin que o Supply marca como inativos/em desenvolvimento só geram **alerta** (com botão "Fora de linha" item a item); a decisão é do Bruno.
- Diferença de NCM entre Supply e cadastro é só informativa.

**`produtos.somente_2027`:** `true` esconde o item da tabela atual (`tabela-de-precos.html`), do Hub e da leitura pública (a política `leitura_publica_produtos` exige `somente_2027 = false`). Usuário logado continua lendo (`leitura_autenticada_produtos`), mas desde 16/12/2026 a `tabela-de-precos-2027-v2.html` filtra `somente_2027=false` e **não lista** itens ocultos, mesmo com preço. No Hub o oculto aparece com preço (ver cuidados abaixo). No admin, o filtro **Origem** separa "Tabela atual", "Novos 2027" e "Todos", e a caixa "Somente 2027" do modal (só administrador altera) libera o item para a tabela atual. Ao dar preço a um item novo, escolha a categoria e confira o ICMS (a regra do ICMS 18% depende dele).

Na virada da tabela 2027, os itens liberados precisam ter `somente_2027 = false`.

### BOM e classificação no Supply

O **Supply é a base**: o que se cria aqui a partir dele é o que o Hub deve seguir depois (e não o contrário). Os dados do Supply estão no mesmo Supabase, schema `supply_boxer`:

- `bom_estrutura`: vínculos mãe → peça (`produto_pai_id`, `produto_filho_id`, `quantidade`, `chave`, `pdm_bom_item_id`). Em 08/12/2026: 7.095 vínculos, 177 mães, 3.286 peças; 1.506 peças aparecem em mais de uma mãe (até 30); quase só um nível. A view `bom_produtos_pai` lista as mães e alimenta o filtro "por BOM" da tela Necessidades de compra.
- `produtos_cache`: `categoria` / `subcategoria` do Supply (3.739 códigos). Entre os itens novos, ~98% são "Componente (BOM)" sem subcategoria; a família real vem da BOM.
- `chave` (por vínculo mãe × peça): a peça cuja falta trava o conserto da máquina. Uma peça pode ser chave numa mãe e não em outra; o sync do Supply zera e remarca.

**Classificação provisória:** todo item novo entra como "Peças de produto" (categoria da Revendas, oculta no Hub em `hub_categoria_config`). **Próximo passo:** classificar pela BOM do Supply (família da mãe → categoria da tabela; peça compartilhada por várias mães precisa de regra).

**Cuidados com o Hub** (lê as mesmas tabelas):

- `comercial.hub_v_catalogo` lê `produtos` com o token do usuário logado, que enxerga os itens ocultos; por isso a view ignora `somente_2027 = true` ao buscar a categoria de preço. Sem isso, dar categoria aos itens novos tiraria as peças do Hub de "sem preço na tabela".
- A sync de peças do Hub (`api/sync-pdm.js`, leitura de `produtos` com chave de serviço) precisa de `&somente_2027=eq.false`; as leituras com `pv_sp>0` (`sync-pdm.js`, `sync-estoque.js`) também.
- **Decisão de 16/12/2026 (substitui a regra anterior de esconder as peças no Hub):** o Hub mostra os itens ocultos com preço desde já. Funções `comercial.hub_fn_precos_cliente`, `_parametro` e `_tabela` sem o filtro `somente_2027`; para item oculto a base é `preco_futuro.pv_sp_novo` (senão `pv_sp`). `comercial.hub_fn_precos_2027_base` dá `a_partir = 1` ao oculto, sem depender de estoque. `comercial.hub_v_catalogo`: a categoria do item oculto continua o fallback "PEÇAS", mas `sem_preco_tabela` é falso quando existe `pv_sp > 0` (sem isso o card pedia preço digitado). Para liberar de vez na tabela: desmarcar `somente_2027` no Admin.

Antes da carga inicial (08/12/2026) foi criada a cópia `produtos_bkp_20261208` (sem acesso pela API) para reversão.

## Pontos em aberto

- Composição do `mult_total` a confirmar: a coluna `estados.frete` não é igual ao Mult Total % em vários estados (MG 3,00 × 6,1164; DF 3,5 × 6,1164; AM 8 × 10,194). Nos demais, o Mult Total % é um percentual redondo multiplicado por 1,0194.
- Levar a regra do ICMS 18% para a tabela de produção (`tabela-de-precos.html`) e para as propostas, quando a tabela futura virar a oficial.
