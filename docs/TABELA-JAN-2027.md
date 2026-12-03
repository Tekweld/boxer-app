# Tabela de Preços JAN/2027 — guia de continuidade

Atualizado em 02/12/2026. Fonte da verdade do que foi decidido, construído e do que falta. Leia antes de mexer na tabela de 2027, nos multiplicadores, no plano de aumentos ou no acesso/orçamento da tabela.

## 1. Links
| O quê | Link |
|---|---|
| Revendas (final) | https://app.boxersoldas.com.br/tabela-de-precos-2027-v2.html?t=1 |
| BMAX (final) | https://app.boxersoldas.com.br/tabela-de-precos-2027-v2.html?t=2 |
| Página simples de 2027 (reserva) | https://app.boxersoldas.com.br/tabela-de-precos-2027.html?t=1 |
| Tabela oficial de 2026 (não tocar sem "pode" + vigência) | https://app.boxersoldas.com.br/tabela-de-precos.html?t=1 |
| Tabela de teste (política nova, interna) | https://app.boxersoldas.com.br/tabela-teste.html?t=1 |

`tabela-de-precos-2027-v2.html` nasceu de `tabela-teste.html` (disponibilidade, orçamento, regras, log de uso) + preços de `preco_futuro` + multiplicadores da tabela 4. O Admin (aba Aumentos → "Publicar tabela JAN/2027") mostra o link final.

## 2. De onde vem cada dado (banco `bmepxcnrsofofoswubuu`)
| Dado | Fonte | Observação |
|---|---|---|
| Preço base 2026 (`pv_sp`) | `produtos` tabela 1 | Já inclui as 43 reduções aplicadas em 01/12/2026 (ex.: Arame 1570001 −5%, 1570024 −15%) |
| Preço 2027 | `preco_futuro` (tabela 1) | 45 itens publicados; item sem linha mantém o preço atual |
| Multiplicadores Revendas 2027 | `multiplicadores` tabela 4 | A tabela 1 guarda os de 2026 |
| Multiplicadores BMAX 2027 | `multiplicadores` tabela 5 | A tabela 2 guarda os de 2026 |
| Estados (`mult_4_icms`, `mult_total`, `bmax_ativo`) | `estados` | **Compartilhado** com todas as telas; BMax ligado em DF, GO, MG, PR, SC, SP |
| Máquinas da BMAX (tabela 2) | trigger `sync_bmax_pv_sp_from_revenda` | `pv_sp` = Revendas × 1,308; a v2 aplica o preço futuro da Revendas × 1,308 nas máquinas da BMAX (12 itens) |
| Laser e Robô (tabela 2) | preço próprio | Só mudam com regras da tabela 2 no plano |
| Texto das Regras | `tabela_regras` tabela 4 (id 7) | Gerado automaticamente (ver §6) |
| Tetos PMA / lista PMA | `tabela_pma_itens` | 36 itens; `pma_brl` ainda NÃO foi reajustado |

Fórmula: `tabela = pv_sp × estados.mult_4_icms ÷ (1 − estados.mult_total/100)`; final = tabela × multiplicador (segmento · classe · porte).

## 3. Multiplicadores 2027 (tabela 4) — decisão do gerente comercial
| Segmento · classe | Pequenas | Médias | Grandes |
|---|---|---|---|
| Física 1 / 2 / 3 | 0,92 / 0,96 / 1,00 | 0,92 / 0,96 / 1,00 | 0,97 / 1,00 / 1,05 |
| Híbrido 1 / 2 | 1,00 / 1,08 | 1,00 / 1,08 | 1,00 / 1,08 |
| Ecommerce 1 / 2 | 1,10 / 1,18 | 1,10 / 1,18 | não vende |
| BMax 1 / 2 / 3 | 0,92 / 0,96 / 1,00 | idem | idem |

**O que é o botão BMax:** é a nova forma de formar o preço das revendas do **projeto BMax**. Essas revendas passam a usar essa condição no lugar da tabela anterior (Física/varejo); os representantes sabem quais revendas usar. Sinalizar isso sempre que a tabela for explicada (a tela mostra um aviso ao selecionar BMax e o texto das Regras traz a mesma frase).

Classe Física = valor do pedido (acima de R$ 20 mil / acima de R$ 7 mil / até R$ 6.999). Híbrido e Ecommerce: 1 = sem ocorrência, 2 = com ocorrência; sem classe 3; Ecommerce só itens PMA e sem máquinas Grandes.

Consequência aceita: no **Híbrido classe 2**, 522 dos 549 itens ficam mais baratos que em 2026 (1,10 para 1,08; Grandes 1,18 para 1,08). Não voltar aos multiplicadores de 2026.

**BMAX (tabela 2 para 5):** só o grupo Máquinas mudou (Boxer classes 1 a 6: 0,821…0,929 para 0,964…1,149; Revenda classes 1 a 6: 0,857…1,000 para 1,001…1,224). Nasceu o grupo "Máquinas (estado com BMax)" (Boxer 0,914…1,090; Revenda 0,950…1,161) e a classe 7 (Boxer, Máquinas, estado sem revenda BMax). Laser, Robô e Outros ficaram iguais. Efeito: Máquinas BMAX sobem de +7% a +24% só pelos multiplicadores, antes do reajuste de lista. **Sinalizar à equipe junto com os ajustes da tabela 1.**

## 4. Plano de aumentos (Admin → Aumentos)
Plano `Reajuste JAN/2027`, vigência 01/01/2027, status **aprovado**. Regras por SKU na tabela 1:
- 35 originais (2% a 10%) + 10 de 02/12/2026: máquinas 99086, 3005046, 3005010, 99043, 4005001, 99065 em +4%; 1570007, 7005013, 703553, 99059 em +8%.
- Sem aumento por decisão: 99085 (MIG 0), arames (1570001, 1570003, 1570024), OPTIARC 90 (7005005), SPECTRA 360 (7005008) e 360B (99062), MIGFLEX280 (5005019).
- Os demais itens sem regra o gerente comercial sobe direto no Admin.

**Inserir regra não publica.** Para entrar na tabela: Admin → Aumentos → "Publicar tabela JAN/2027" (substitui o conjunto publicado; recusa se houver redução pendente). Edição em Produtos ou "% Reajuste em Massa" altera a tabela de 2026 na hora, não a de 2027. Multiplicadores e Regras mudam na hora, sem publicar. O arquivo `supabase/scripts/importar_aumentos_sku_jan2027.sql` é só histórico: vale o que está no Admin.

## 5. Acesso e orçamento
- Qualquer e-mail recebe código e vê preço e disponibilidade (sessão de 15 dias, log em `tabela_acessos_log`).
- Gerar orçamento (grava no ZEN) só para vendedor ativo do ZEN (`comercial.hub_representantes`, 79 cadastrados) ou pessoa já liberada (`tabela_usuarios`, `comercial_perfis`, perfis do Hub). Os demais veem o formulário "Solicitar liberação", que grava em `tabela_solicitacoes`, avisa os admins por e-mail e é aprovado na aba **Acessos** do Admin.
- Função `tabela_acesso_2027()` (aditiva; a `tabela_acesso()` original não foi alterada) devolve `pode_orcar`. O Hub recalcula o preço do orçamento no servidor com `tabela_origem: '2027'` (preço futuro + multiplicadores da tabela 4). Ver docs do Hub.
- Orçamento funciona antes da vigência (decisão do gerente comercial). A BMAX não gera orçamento nesta tela.

## 6. Texto das Regras automático
`tabela_regras.modelo` guarda o texto com marcadores `{{m:SEGMENTO:CLASSE:PORTE}}` e `{{bmax_ufs}}`; triggers em `multiplicadores` e `estados.bmax_ativo` regeram `conteudo`. O Admin edita o modelo. **Regra: nunca escrever multiplicador ou estado BMax à mão no texto.**

## 7. Backups e reversão
- Pasta local `Tabela de Preços/backup-2027/`: CSV dos 35 preços originais e cópia da página simples; tag local `backup-2027-pre-v2`.
- Despublicar: Admin → "Despublicar" (a página passa a mostrar o preço atual). A v2 sai do ar apagando o arquivo.

## 8. Desligado e pendente
1. **ICMS 18% (SP) para 4% (fora de SP):** fator 0,75 em `estados.mult_icms18` (existe, editável na aba Estados). Na página `ICMS18_ATIVO=false`; o Hub não usa. Ligar só após validar um preço de referência (ex.: Arame em MG/AM) e confirmar a composição do `mult_total`. 458 itens têm ICMS 18% em SP; ligado, o preço fora de SP cai cerca de 19% neles.
2. **PMA 2027 e política V3:** em andamento (rascunho de planilha e PDF; ver §9b e §9c; vigência do PMA × aviso de 30 dias em aberto). Falta fechar MINI MONSTRO, HARDCUT 52 e HARDCUT 52 BV, gerar o PDF final para o link da política de revendas e recalcular `tabela_pma_itens.pma_brl` se o André quiser o banco alinhado (o valor em R$ do PMA vive só no documento).
3. **Virada:** falta a função de aplicar os aumentos na tabela oficial (só existe a de reduções); só com "pode" e data de vigência. A BMAX acompanha pelo trigger.
4. **Comunicar à equipe:** Híbrido 2 mais barato, Ecommerce +7% a +21%, Física Grandes +8% a +17%, BMAX Máquinas, e as reduções de 43 itens.

## 9. Referências de análise (SP, vendas BAV 2026 até 16/11, R$ 91,5 mi)
Reajuste de lista ponderado por receita: +4,15% (média simples dos 549: +0,46%). Preço final ponderado: Física +5,2% a +6,4%, Híbrido 1 +4,8%, Híbrido 2 +1,5%, Ecommerce +12% a +14,9%. Três canais (Física 2, Híbrido 1, Ecommerce 1): +6,7%. Média de 8% não é alcançável com teto de 8% por item (o teto fica perto de 6%).

## 9b. PMA JAN/2027 (preço mínimo anunciado)
Vigência **somente 01/01/2027**. Arquivos de trabalho (fora do repositório): `Tabela de Preços\PMA 2027\` (`Tabela PMA raiz_2027_RASCUNHO.xlsx`, `PMA 01-27_RASCUNHO.pdf`, `STATUS-PMA-2027.md`). Planilha e PDF vigentes: `Comercial\Geral\PMA\` (`Tabela PMA raiz_2026.xlsx`, `PMA 04-26.pdf`).
- **Regra:** PMA = preço do Híbrido classe 1 (SP, 2027) ÷ 0,70, arredondado ao final 9 (30% de margem do Híbrido 1 no PMA). Grandes: Híbrido 1 × 1,30. Salvaguardas: nunca sobe menos que o reajuste do item, nunca reduz o PMA anterior, itens irmãos com o mesmo PMA.
- **Lista:** 38 itens ordenados pelo valor do PMA (máscaras do mais barato ao mais caro). Entram DURAMAX 250, MIGFLEX 180 BV e HARDCUT 52 BV; saem TOUCH145 e todos os combos.
- **Decididos pelo gerente comercial:** FLAMA 161 BV 979 (× 1,40), MINI FLAMA 659 (= TOUCH 150 BV), FLAMA 201/221 1.499, MIGFLEX 160 BV 2.899, MIGFLEX 180 BV 3.499, DURAMAX 250 2.199, ALUTIG 280 7.999, HARDMIG 325 FLEX 8.179.
- **Pendentes:** MINI MONSTRO (549, 579 ou 589) e HARDCUT 52 / 52 BV (se o preço correto do 52 for o do BV, PMA 4.269).
- **Teto mensal por item:** não aparece no PDF do PMA; fica somente na Política Comercial das Revendas (redação com critérios objetivos, revisão do advogado).
- Margens de quem compra no PMA (SP, antes de frete): Física 1/2/3 cerca de 36/33/30%; Híbrido 1 e 2 cerca de 30% e 25%; Ecommerce 1 e 2 cerca de 24% e 18% (9% e 3% após taxa de marketplace de 15%).

## 9c. Política Comercial das Revendas V3 JAN/2027 (minuta de 03/12/2026)
Documento: `Tabela de Preços\Politica_Comercial_Revendas_Boxer_V3_JAN2027_MINUTA.docx` (fora do repositório; base: minuta de 16/11; a V1 vigente é de 29/07/2026). Quadro do que mudou e pendências: `Politica_V3_JAN2027_O_que_mudou_e_pendencias.md`. Passagem para o chat de políticas: `HANDOFF-Politica-Comercial-Revendas-V3.md`.
- **Reflete a tabela 4 (§3):** Híbrido 0% / +8% em todos os portes; Física classe 2 Grandes 0%; Ecommerce +10% / +18%; BMAX −8% / −4% / 0%. A regra antiga "Grandes = PEQ/MED + 5 pontos" foi removida.
- **BMAX:** estados DF, GO, MG, PR, SC e SP (vem de `estados.bmax_ativo`). Seção 4.2 explica FÍSICA, HÍBRIDO, ECOMMERCE e BMAX BPartner; o botão BMax é a nova forma de formar o preço das revendas do projeto.
- **Tabela e Hub:** o Cap. 3 aponta para `tabela-de-precos-2027-v2.html?t=1` (só vira o link oficial na virada, com "pode" e data) e descreve o acesso por e-mail e código; a seção 3.1 descreve o Boxer Hub (hub.boxersoldas.com.br).
- **PMA:** o aviso prévio de **30 dias corridos** para alterar lista ou valores virou regra explícita (Cap. 9.2). Pela regra, um PMA comunicado em 03/12 vale em 02/01/2027, não em 01/01: decisão aberta do gerente comercial. Itens novos de porte Médio mantêm o teto do grupo (Híbrido 15/8, Ecommerce 5/3). Sigla alinhada à Política PMA v2.0: "Preço Mínimo Anunciado".
- **Abertos:** limite entre FÍSICA e HÍBRIDO (só o Híbrido tem 50%), alinhar caso a caso e tabela técnica, revisão jurídica, data de início e aviso à rede.

## 10. Regras de trabalho
- Não tocar `tabela-de-precos.html?t=1` nem `tabela_id=1` oficial sem "pode" explícito e vigência.
- `git pull` antes de editar; várias sessões mexem no repositório. Mudanças por PR; merge pelo gerente comercial (ou com autorização explícita).
- Ao decidir algo de política, atualizar o texto das Regras pelo modelo (§6) e este documento.

## 11. Marcos (PRs e migrations)
boxer-app: #4 (página v2, Estados/ICMS18), #5 (formulário de liberação), #6 (BMAX herda reajuste), #7 (link final no Admin), #8 (editor do texto automático), #9 e #11 (guia e seção do PMA), #10 (sinalização do botão BMax). boxer-hub: #8 e #9 (acesso aberto, disponibilidade, orçamento 2027), #10 (documentação do acesso e orçamento 2027). Migrations: `20261202_tabela_2027_acesso_e_icms18.sql`, `20261202_tabela_regras_texto_automatico.sql`.
