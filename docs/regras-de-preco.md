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

**Situação atual (dez/2026):** a regra do ICMS 18% está **ligada** (`ICMS18_ATIVO = true`, desde 08/12/2026) **só na tabela 2027 v2**. A tabela de produção (`tabela-de-precos.html`) e as propostas ainda aplicam `mult_4_icms` (0,925) a todos os itens, inclusive os de 18%. Com o 0,75, itens de 18% fora de SP ficam cerca de 19% mais baratos (0,75 ÷ 0,925 = 0,811). Preço de referência validado: Arame Mig E70S-6 5Kg (cód. 1570001, PV SP R$ 88,49) = R$ 89,84 em SP, R$ 70,69 em MG e R$ 73,90 em AM. Para mudar o valor, edite a coluna na aba Estados do admin.

## Onde a fórmula está no código

| Arquivo | Pontos |
|---|---|
| `tabela-de-precos.html` | cálculo da linha de cada produto |
| `tabela-de-precos-2027-v2.html` | `fatorUF()` e 3 cálculos (tabela, linha selecionada, exportação de disponibilidade) |
| `propostas/gerenciar.html` | `calcularPrecoItem()` e `salvarPolitica()` (recálculo ao trocar a política) |

Se a fórmula mudar, os pontos acima precisam mudar juntos. Os arredondamentos diferem hoje (a proposta arredonda a 2 casas depois do multiplicador; a tabela só formata na exibição).

## Pontos em aberto

- Composição do `mult_total` a confirmar: a coluna `estados.frete` não é igual ao Mult Total % em vários estados (MG 3,00 × 6,1164; DF 3,5 × 6,1164; AM 8 × 10,194). Nos demais, o Mult Total % é um percentual redondo multiplicado por 1,0194.
- Levar a regra do ICMS 18% para a tabela de produção (`tabela-de-precos.html`) e para as propostas, quando a tabela futura virar a oficial.
