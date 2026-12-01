-- =====================================================================
-- JURIS ESTUDOS — 5 novas matérias e 10 assuntos
-- Direito Administrativo, Processo Penal I, Direito Empresarial,
-- Direito Tributário e Ética Profissional e Estatuto da OAB.
-- Rode no SQL Editor do Supabase depois do schema.sql. Pode ser executado mais de uma vez.
-- =====================================================================

insert into public.materias (id, nome, eixo, periodo_sugerido, descricao) values
($md$a1000000-0000-4000-8000-000000000012$md$, $md$Direito Penal II — Teoria da Pena$md$, $md$Direito Público$md$, 5, $md$Finalidades e espécies de pena, dosimetria trifásica, regimes, penas alternativas, sursis, concurso de crimes, livramento condicional, extinção da punibilidade e prescrição penal.$md$),
($md$a1000000-0000-4000-8000-000000000007$md$, $md$Direito Administrativo$md$, $md$Direito Público$md$, 6, $md$Regime jurídico-administrativo, princípios, poderes e atos da Administração Pública, com foco na jurisprudência do STF e do STJ e no Exame de Ordem.$md$),
($md$a1000000-0000-4000-8000-000000000008$md$, $md$Processo Penal I$md$, $md$Direito Processual$md$, 6, $md$Sistema acusatório, investigação preliminar, juiz das garantias, acordo de não persecução penal, prisões e medidas cautelares no CPP após o Pacote Anticrime.$md$),
($md$a1000000-0000-4000-8000-000000000009$md$, $md$Direito Empresarial$md$, $md$Direito Privado$md$, 8, $md$Teoria da empresa, empresário, sociedades, estabelecimento empresarial, desconsideração da personalidade jurídica e títulos de crédito.$md$),
($md$a1000000-0000-4000-8000-000000000010$md$, $md$Direito Tributário$md$, $md$Direito Público$md$, 9, $md$Sistema tributário nacional, limitações constitucionais ao poder de tributar, imunidades, obrigação e crédito tributário, decadência e prescrição, com as mudanças da reforma tributária.$md$),
($md$a1000000-0000-4000-8000-000000000011$md$, $md$Ética Profissional e Estatuto da OAB$md$, $md$Formação Profissional$md$, 10, $md$Estatuto da Advocacia (Lei 8.906/1994), Regulamento Geral e Código de Ética e Disciplina: atividade privativa, inscrição, prerrogativas, honorários, infrações e sanções. Matéria de maior peso na 1ª fase do Exame de Ordem.$md$)
on conflict (id) do update set nome = excluded.nome, eixo = excluded.eixo, periodo_sugerido = excluded.periodo_sugerido, descricao = excluded.descricao;

insert into public.assuntos (id, materia_id, titulo, subtitulo, explicacao_completa, base_legal, duvidas_frequentes, dica_prova) values
($md$b1000000-0000-4000-8000-000000000023$md$, $md$a1000000-0000-4000-8000-000000000012$md$, $md$Teoria da Pena, Dosimetria e Penas Alternativas$md$, $md$Finalidades da pena, princípios, espécies, regimes de cumprimento, dosimetria trifásica (art. 68), substituição por restritivas de direitos, sursis e multa$md$,
$md$## Conceito e finalidades da pena

Pena é a **sanção penal** imposta pelo Estado, por meio do devido processo legal, ao autor de uma infração penal, como **retribuição** ao ilícito e para **prevenir** novos crimes. Ao lado dela existe a **medida de segurança**, aplicada aos inimputáveis e semi-imputáveis perigosos.

### Teorias sobre a finalidade
1. **Absolutas (retributivas — Kant e Hegel):** a pena é um fim em si mesma; pune-se porque se pecou (*punitur quia peccatum est*). Ela retribui o mal do crime com o mal da pena.
2. **Relativas (preventivas):** pune-se para que não se peque (*punitur ne peccetur*).
   - **Prevenção geral negativa:** intimida a coletividade (Feuerbach, coação psicológica).
   - **Prevenção geral positiva:** reafirma a vigência da norma e a confiança da sociedade no Direito.
   - **Prevenção especial negativa:** neutraliza o condenado, impedindo-o de delinquir enquanto cumpre a pena.
   - **Prevenção especial positiva:** busca a **ressocialização** do condenado.
3. **Mistas ou unificadoras (ecléticas):** combinam retribuição e prevenção. É a teoria adotada pelo **CP**, que manda fixar a pena "conforme seja **necessário e suficiente para reprovação e prevenção** do crime" (art. 59). A **LEP** acrescenta a finalidade de proporcionar condições para a **harmônica integração social** do condenado (art. 1º).

## Princípios constitucionais da pena

- **Legalidade e anterioridade:** não há pena sem prévia cominação legal (art. 5º, XXXIX, da CF; art. 1º do CP).
- **Individualização:** a lei regulará a individualização da pena (art. 5º, XLVI), que ocorre em três momentos: **legislativo** (cominação), **judicial** (dosimetria) e **executório** (cumprimento).
- **Intranscendência (pessoalidade):** nenhuma pena passará da pessoa do condenado; a obrigação de reparar o dano e a decretação do perdimento de bens podem ser estendidas aos sucessores, até o limite do patrimônio transferido (art. 5º, XLV).
- **Humanidade:** não haverá penas **de morte** (salvo em caso de guerra declarada), **de caráter perpétuo**, **de trabalhos forçados**, **de banimento** ou **cruéis** (art. 5º, XLVII). Essas vedações são cláusulas pétreas.
- **Proporcionalidade:** a pena deve ser proporcional à gravidade do fato e à culpabilidade do agente.

## Espécies de pena (art. 32)

1. **Privativas de liberdade:** **reclusão** e **detenção** (crimes); **prisão simples** (contravenções).
2. **Restritivas de direitos.**
3. **Multa.**

## Regimes de cumprimento (art. 33)

- **Fechado:** estabelecimento de segurança máxima ou média.
- **Semiaberto:** colônia agrícola, industrial ou estabelecimento similar.
- **Aberto:** casa de albergado ou estabelecimento adequado.

A **reclusão** admite os três regimes iniciais. A **detenção** só admite **semiaberto ou aberto** como regime inicial, salvo necessidade de transferência ao fechado (regressão).

### Regime inicial (art. 33, §2º)
- pena **superior a 8 anos:** **fechado**;
- **não reincidente**, pena **superior a 4 e até 8 anos:** **semiaberto** (pode ser fechado, se as circunstâncias judiciais forem desfavoráveis);
- **não reincidente**, pena **até 4 anos:** **aberto**.

O juiz deve observar também os critérios do art. 59 (§3º). Súmulas importantes:
- **Súmula 440 do STJ:** fixada a pena-base no mínimo legal, é **vedado** o estabelecimento de regime prisional mais gravoso do que o cabível em razão da sanção imposta, com base **apenas na gravidade abstrata** do delito.
- **Súmulas 718 e 719 do STF:** a opinião do julgador sobre a gravidade em abstrato do crime não constitui motivação idônea para regime mais severo; a imposição de regime mais severo exige **motivação idônea**.
- **Súmula 269 do STJ:** é admissível o regime **semiaberto** aos **reincidentes** condenados a pena **igual ou inferior a 4 anos**, se favoráveis as circunstâncias judiciais.
- **Crimes hediondos:** o STF declarou **inconstitucional** a obrigatoriedade do regime inicial **fechado** (HC 111.840). Aplica-se o art. 33 normalmente.

### Detração (art. 42)
Computam-se na pena privativa de liberdade e na medida de segurança o tempo de **prisão provisória**, no Brasil ou no estrangeiro, o de prisão administrativa e o de internação. O juiz da sentença deve considerar a detração para fixar o regime inicial (art. 387, §2º, do CPP).

### Limite de cumprimento (art. 75)
O tempo de cumprimento das penas privativas de liberdade não pode ser superior a **40 anos** (redação da Lei 13.964/2019; antes eram 30). Os benefícios da execução, porém, são calculados sobre a **pena total** aplicada, e não sobre o limite (**Súmula 715 do STF**).

## Dosimetria: o critério trifásico (art. 68)

O CP adotou o **critério trifásico de Nélson Hungria**: a pena-base será fixada atendendo-se ao art. 59; em seguida, serão consideradas as circunstâncias atenuantes e agravantes; por último, as causas de diminuição e de aumento.

Antes das três fases, o juiz identifica o **tipo penal** aplicável. As **qualificadoras** não entram em nenhuma fase: elas **alteram os próprios limites** da pena (ex.: homicídio simples, 6 a 20 anos; qualificado, 12 a 30 anos).

### 1ª fase: pena-base (circunstâncias judiciais do art. 59)
O juiz analisa oito circunstâncias:
1. **culpabilidade** (grau de reprovabilidade da conduta);
2. **antecedentes**;
3. **conduta social**;
4. **personalidade** do agente;
5. **motivos**;
6. **circunstâncias** do crime;
7. **consequências** do crime;
8. **comportamento da vítima**.

Regras:
- A pena-base fica **entre o mínimo e o máximo** cominados.
- **Súmula 444 do STJ:** é vedada a utilização de **inquéritos policiais e ações penais em curso** para agravar a pena-base.
- Condenações transitadas em julgado que não geram reincidência (por exemplo, após o período depurador) podem configurar **maus antecedentes**.
- O **comportamento da vítima** só pode ser neutro ou favorável ao réu; não serve para aumentar a pena (STJ).

### 2ª fase: agravantes e atenuantes
- **Agravantes genéricas:** arts. 61 e 62 (reincidência; motivo fútil ou torpe; traição, emboscada, dissimulação; emprego de veneno, fogo, explosivo, tortura; contra ascendente, descendente, irmão ou cônjuge; com abuso de autoridade; contra criança, maior de 60 anos, enfermo ou mulher grávida; em ocasião de calamidade; em estado de embriaguez preordenada; entre outras).
- **Atenuantes:** art. 65 (agente **menor de 21 anos** na data do fato ou **maior de 70** na data da sentença; desconhecimento da lei; motivo de relevante valor social ou moral; reparação do dano; coação resistível; **confissão espontânea**; influência de multidão em tumulto) e art. 66 (**atenuante inominada**: circunstância relevante, anterior ou posterior ao crime, não prevista em lei).
- **Súmula 231 do STJ:** a incidência de circunstância atenuante **não pode conduzir à redução da pena abaixo do mínimo legal**. Do mesmo modo, a agravante não leva a pena acima do máximo.
- **Súmula 545 do STJ:** quando a **confissão** for utilizada para a formação do convencimento do julgador, o réu fará jus à atenuante.
- **Concurso de agravantes e atenuantes (art. 67):** a pena deve aproximar-se do limite indicado pelas circunstâncias **preponderantes**: os **motivos** determinantes do crime, a **personalidade** do agente e a **reincidência**. O STJ admite a **compensação** entre a reincidência e a confissão espontânea.

**Reincidência (arts. 63 e 64):** verifica-se quando o agente comete novo crime depois de transitar em julgado a sentença que o tenha condenado por crime anterior. Não prevalece a condenação anterior se, entre a data do cumprimento ou extinção da pena e a infração posterior, tiver decorrido período superior a **5 anos** (**período depurador**). Não geram reincidência os crimes **militares próprios** e **políticos**. A mesma condenação não pode ser usada como reincidência e como maus antecedentes ao mesmo tempo (**Súmula 241 do STJ**).

### 3ª fase: causas de diminuição e de aumento
- São expressas em **frações** (1/3, metade, 2/3) e podem estar na Parte Geral (ex.: tentativa, art. 14, parágrafo único; arrependimento posterior, art. 16) ou na Parte Especial (ex.: furto noturno, art. 155, §1º).
- Nesta fase, a pena **pode ficar abaixo do mínimo ou acima do máximo** cominados.
- **Concurso de causas da Parte Especial (art. 68, parágrafo único):** no concurso de causas de aumento ou de diminuição previstas na **Parte Especial**, o juiz pode limitar-se a **um só aumento ou a uma só diminuição**, prevalecendo a causa que **mais aumente ou diminua**.
- A **tentativa** reduz a pena de 1/3 a 2/3, conforme a proximidade da consumação (*iter criminis* percorrido).

## Penas restritivas de direitos (arts. 43 a 48)

São **autônomas** e **substituem** a pena privativa de liberdade. Espécies (art. 43):
1. **prestação pecuniária** (pagamento à vítima, a seus dependentes ou a entidade, de 1 a 360 salários mínimos);
2. **perda de bens e valores**;
3. **prestação de serviço à comunidade** ou a entidades públicas (aplicável às condenações **superiores a 6 meses**; uma hora de tarefa por dia de condenação);
4. **interdição temporária de direitos**;
5. **limitação de fim de semana**.

### Requisitos da substituição (art. 44)
1. pena privativa de liberdade **não superior a 4 anos** e crime cometido **sem violência ou grave ameaça** à pessoa, **ou**, qualquer que seja a pena, se o crime for **culposo**;
2. réu **não reincidente em crime doloso** (o §3º admite a substituição para o reincidente se a medida for socialmente recomendável e a reincidência **não** for **específica**);
3. **culpabilidade, antecedentes, conduta social, personalidade, motivos e circunstâncias** indicarem que a substituição é suficiente.

**Quantidade (art. 44, §2º):** condenação **igual ou inferior a 1 ano**: uma pena restritiva **ou** multa. **Superior a 1 ano:** uma restritiva **e** multa, ou **duas** restritivas.

**Conversão (§4º):** a restritiva converte-se em privativa de liberdade quando ocorrer o **descumprimento injustificado**. No cálculo, deduz-se o tempo cumprido, respeitado o saldo mínimo de **30 dias** de detenção ou reclusão.

**Violência doméstica:** é inaplicável a substituição da pena privativa de liberdade por restritiva de direitos nos crimes ou contravenções penais contra a **mulher** com violência ou grave ameaça no ambiente doméstico (**Súmula 588 do STJ**).

## Suspensão condicional da pena — sursis (arts. 77 a 82)

A execução da pena privativa de liberdade **não superior a 2 anos** pode ser suspensa por **2 a 4 anos** (período de prova), desde que:
1. o condenado **não seja reincidente em crime doloso** (a condenação anterior apenas a multa não impede);
2. as circunstâncias judiciais autorizem o benefício;
3. **não seja indicada ou cabível a substituição** por restritiva de direitos (o sursis é **subsidiário**).

- **Sursis etário ou humanitário (art. 77, §2º):** pena **não superior a 4 anos**, condenado **maior de 70 anos** ou por **razões de saúde**; período de prova de **4 a 6 anos**.
- **Sursis especial (art. 78, §2º):** se o condenado reparou o dano e as circunstâncias forem inteiramente favoráveis, as condições do primeiro ano podem ser substituídas por proibições mais brandas.
- **Revogação obrigatória (art. 81):** condenação irrecorrível por crime doloso; frustração da execução da multa ou não reparação do dano, sem motivo justificado; descumprimento das condições do primeiro ano.

Não confunda com a **suspensão condicional do processo** (art. 89 da Lei 9.099/1995), que ocorre **antes** da sentença, para crimes com pena **mínima** igual ou inferior a **1 ano**.

## Pena de multa (arts. 49 a 52)

- Sistema de **dias-multa**: mínimo de **10** e máximo de **360** dias-multa.
- Valor de cada dia-multa: de **1/30 do maior salário mínimo** a **5 vezes** esse salário, podendo ser aumentado **até o triplo** se ineficaz em razão da situação econômica do réu (art. 60, §1º).
- Transitada em julgado, a multa é considerada **dívida de valor**, executada perante o **juiz da execução penal** (art. 51, redação da Lei 13.964/2019). A legitimidade prioritária é do **Ministério Público** (STF, ADI 3150).
- A multa **não pode ser convertida** em prisão.

## Esquema de revisão

- Finalidade no CP: teoria **mista** (reprovação e prevenção, art. 59).
- Regime inicial: mais de 8 anos fechado; mais de 4 até 8 semiaberto; até 4 aberto (não reincidente).
- Detenção não começa no fechado. Limite de cumprimento: 40 anos.
- Dosimetria: pena-base (art. 59) → agravantes e atenuantes → causas de aumento e diminuição.
- Súmula 231: atenuante não leva abaixo do mínimo. Súmula 444: inquéritos não agravam a pena-base.
- Substituição: até 4 anos sem violência ou grave ameaça (ou culposo), não reincidente doloso.
- Sursis: até 2 anos, prova de 2 a 4 anos; etário/humanitário até 4 anos, prova de 4 a 6.
- Multa: 10 a 360 dias-multa; dívida de valor, executada no juízo da execução.$md$,
$md$CF/88: art. 5º, XXXIX, XLV, XLVI e XLVII.
Código Penal:
art. 1º; arts. 32 a 52 (espécies de pena, regimes, detração, restritivas de direitos e multa);
arts. 59 a 68 (aplicação da pena; art. 68: critério trifásico);
arts. 61 a 67 (agravantes, reincidência e atenuantes);
art. 75 (limite de 40 anos — Lei 13.964/2019);
arts. 77 a 82 (sursis).
CPP, art. 387, §2º (detração e regime). LEP (Lei 7.210/1984), art. 1º.
Lei 9.099/1995, art. 89 (suspensão condicional do processo).
Súmulas 715, 718 e 719 do STF.
Súmulas 231, 241, 269, 440, 444, 545 e 588 do STJ.
STF: HC 111.840 (regime inicial dos hediondos); ADI 3150 (execução da multa).$md$,
$md$[
 {
  "pergunta": "A atenuante da confissão pode reduzir a pena abaixo do mínimo?",
  "resposta": "Não. Pela Súmula 231 do STJ, a incidência de circunstância atenuante não pode conduzir à redução da pena abaixo do mínimo legal. Se a pena-base já foi fixada no mínimo, a confissão é reconhecida, mas não produz efeito na segunda fase. Só as causas de diminuição da terceira fase, como a tentativa, podem levar a pena abaixo do mínimo."
 },
 {
  "pergunta": "Qualificadora e causa de aumento são a mesma coisa?",
  "resposta": "Não. A qualificadora cria novos limites mínimo e máximo para a pena (por exemplo, o homicídio qualificado tem pena de 12 a 30 anos, e não de 6 a 20) e é considerada antes da dosimetria, para definir a pena em abstrato. A causa de aumento é expressa em fração (1/3, metade) e incide na terceira fase da dosimetria, podendo ultrapassar o máximo cominado."
 },
 {
  "pergunta": "Quem é condenado a 3 anos por furto pode cumprir pena alternativa?",
  "resposta": "Em regra, sim. O furto é crime sem violência ou grave ameaça e a pena não supera 4 anos. Se o réu não for reincidente em crime doloso e as circunstâncias judiciais forem favoráveis, a pena privativa de liberdade deve ser substituída por duas restritivas de direitos ou por uma restritiva e multa, já que a condenação é superior a 1 ano (art. 44, §2º, do CP)."
 },
 {
  "pergunta": "Inquérito policial em andamento pode aumentar a pena-base?",
  "resposta": "Não. A Súmula 444 do STJ veda a utilização de inquéritos policiais e ações penais em curso para agravar a pena-base, em respeito à presunção de inocência. Só condenações definitivas podem ser valoradas, como reincidência (na segunda fase) ou como maus antecedentes (na primeira fase), nunca as duas pela mesma condenação (Súmula 241 do STJ)."
 },
 {
  "pergunta": "Qual a diferença entre sursis e suspensão condicional do processo?",
  "resposta": "O sursis (art. 77 do CP) ocorre depois da condenação: o réu é condenado a pena de até 2 anos e a execução fica suspensa durante o período de prova. A suspensão condicional do processo (art. 89 da Lei 9.099/1995) ocorre antes da sentença, para crimes com pena mínima de até 1 ano: o processo fica suspenso e, cumpridas as condições, extingue-se a punibilidade sem condenação."
 }
]$md$::jsonb,
$md$**Pegadinha 1:** "As qualificadoras são analisadas na terceira fase da dosimetria." **Errado!** Qualificadoras alteram os **limites** da pena; o que entra na 3ª fase são as **causas de aumento e diminuição**.

**Pegadinha 2:** "A pena de detenção pode ser cumprida inicialmente em regime fechado." **Falso:** a detenção começa no **semiaberto ou aberto**; o fechado só por **regressão**.

**Pegadinha 3:** "Atenuante pode levar a pena abaixo do mínimo legal." **Errado:** **Súmula 231 do STJ**.

**Macetes:** circunstâncias judiciais do art. 59 = "**CU-AN-CO-PE-MO-CI-CO-CO**" (culpabilidade, antecedentes, conduta social, personalidade, motivos, circunstâncias, consequências e comportamento da vítima). Regimes = **8 / 4**: mais de 8 fechado, mais de 4 semiaberto, até 4 aberto.$md$),

($md$b1000000-0000-4000-8000-000000000024$md$, $md$a1000000-0000-4000-8000-000000000012$md$, $md$Concurso de Crimes, Livramento Condicional e Prescrição Penal$md$, $md$Concurso material, formal e crime continuado, livramento condicional, causas de extinção da punibilidade, prescrição da pretensão punitiva e executória, termos iniciais, suspensão e interrupção$md$,
$md$## Concurso de crimes

Ocorre quando o agente, mediante uma ou mais condutas, pratica **dois ou mais crimes**. O CP adota três sistemas de aplicação da pena:
- **Cúmulo material:** somam-se as penas.
- **Exasperação:** aplica-se a pena mais grave, aumentada de uma fração.
- **Absorção:** a pena mais grave absorve as demais (não adotado expressamente no CP para o concurso de crimes).

### 1. Concurso material (art. 69)
O agente, mediante **mais de uma ação ou omissão**, pratica **dois ou mais crimes**, idênticos ou não. As penas são **somadas** (cúmulo material). Executa-se primeiro a reclusão e depois a detenção.

### 2. Concurso formal (art. 70)
O agente, mediante **uma só ação ou omissão**, pratica **dois ou mais crimes**, idênticos ou não.
- **Próprio (perfeito):** sem desígnios autônomos (ex.: um motorista imprudente atropela e mata duas pessoas). Aplica-se a mais grave das penas, ou uma delas, se iguais, aumentada de **1/6 até a metade** (exasperação). O aumento é graduado conforme o **número de crimes** (STJ: 2 crimes, 1/6; 3, 1/5; 4, 1/4; 5, 1/3; 6 ou mais, 1/2).
- **Impróprio (imperfeito):** a ação é dolosa e os crimes resultam de **desígnios autônomos** (ex.: o agente detona uma bomba querendo matar todos os passageiros). As penas são **somadas**.
- **Concurso material benéfico (parágrafo único):** a pena resultante do concurso formal **não pode exceder** a que seria cabível pela regra do concurso material.

### 3. Crime continuado (art. 71)
O agente, mediante **mais de uma ação ou omissão**, pratica dois ou mais crimes da **mesma espécie** e, pelas condições de **tempo, lugar, maneira de execução** e outras semelhantes, os subsequentes devem ser havidos como **continuação do primeiro**. Aplica-se a pena de um só dos crimes, se idênticas, ou a mais grave, se diversas, aumentada de **1/6 a 2/3**.

- É uma **ficção jurídica** de política criminal (teoria da ficção).
- O STJ adota a **teoria objetivo-subjetiva**: além dos requisitos objetivos, exige **unidade de desígnios** entre os crimes. A **habitualidade criminosa** afasta a continuidade.
- **Parâmetro de tempo:** a jurisprudência costuma admitir intervalo de até **30 dias** entre os crimes.
- **Fração:** graduada pelo número de infrações (STJ: 2 crimes, 1/6; 3, 1/5; 4, 1/4; 5, 1/3; 6, 1/2; 7 ou mais, 2/3).
- **Crime continuado específico (parágrafo único):** nos crimes **dolosos**, contra **vítimas diferentes**, cometidos com **violência ou grave ameaça** à pessoa, o juiz pode aumentar a pena de um só dos crimes **até o triplo**, observadas as regras do concurso material benéfico e do art. 75.
- **Súmula 711 do STF:** a lei penal mais grave aplica-se ao crime continuado ou ao crime permanente, se a sua vigência é anterior à cessação da continuidade ou da permanência.

### Concurso de crimes e prescrição
No caso de concurso de crimes, a extinção da punibilidade incidirá sobre a pena de **cada um, isoladamente** (art. 119). No crime continuado, a prescrição regula-se pela pena imposta na sentença, **não se computando o acréscimo** decorrente da continuação (**Súmula 497 do STF**).

## Livramento condicional (arts. 83 a 90)

É a **antecipação da liberdade** do condenado, mediante condições, durante o restante da pena. Requisitos (art. 83):
1. pena privativa de liberdade **igual ou superior a 2 anos**;
2. cumprimento de parte da pena:
   - **mais de 1/3**, se o condenado **não for reincidente em crime doloso** e tiver **bons antecedentes**;
   - **mais da metade**, se for **reincidente em crime doloso**;
   - **mais de 2/3**, nos crimes **hediondos** e equiparados (tortura, tráfico, terrorismo) e no tráfico de pessoas, se o apenado **não for reincidente específico** em crimes dessa natureza;
3. **bom comportamento** durante a execução e **não cometimento de falta grave nos últimos 12 meses** (requisito incluído pela Lei 13.964/2019);
4. bom desempenho no trabalho que lhe foi atribuído e aptidão para prover a própria subsistência mediante trabalho honesto;
5. **reparação do dano**, salvo efetiva impossibilidade.

Nos crimes dolosos cometidos com violência ou grave ameaça, a concessão fica subordinada à constatação de condições pessoais que façam presumir que o liberado não voltará a delinquir (parágrafo único).

**Vedações:** não cabe livramento ao **reincidente específico** em crimes hediondos e equiparados. A Lei 13.964/2019 também vedou o livramento condicional ao condenado por crime hediondo ou equiparado **com resultado morte** (art. 112, VI, a, e VIII, da LEP).

**Revogação (arts. 86 e 87):** obrigatória se o liberado for condenado a pena privativa de liberdade, por sentença irrecorrível, por crime cometido durante o benefício ou antes dele (somando-se as penas). Facultativa se deixar de cumprir as obrigações ou for condenado por crime ou contravenção a pena não privativa de liberdade.

Não confunda com a **progressão de regime** (art. 112 da LEP), que, desde o Pacote Anticrime, segue **percentuais** de cumprimento conforme a primariedade, a violência e a hediondez do crime (de **16%** a **70%**).

## Extinção da punibilidade (art. 107)

Extingue-se a punibilidade:
1. pela **morte do agente** (provada por certidão de óbito; o STF admite rever a decisão se a certidão for falsa);
2. pela **anistia, graça ou indulto**;
3. pela **retroatividade de lei** que não mais considera o fato como criminoso (***abolitio criminis***);
4. pela **prescrição, decadência ou perempção**;
5. pela **renúncia** do direito de queixa ou pelo **perdão aceito**, nos crimes de ação privada;
6. pela **retratação** do agente, nos casos em que a lei a admite (calúnia, difamação, falso testemunho);
7. pelo **perdão judicial**, nos casos previstos em lei (ex.: homicídio culposo em que as consequências atingem o próprio agente de forma tão grave que a pena se torna desnecessária, art. 121, §5º).

O rol é **exemplificativo**: há outras causas, como o cumprimento do **ANPP**, da **transação penal** e da **suspensão condicional do processo**, e o término do período de prova do sursis e do livramento sem revogação.

- **Anistia:** concedida por **lei** do Congresso; atinge **fatos**; apaga os efeitos penais (inclusive a reincidência).
- **Graça e indulto:** concedidos por **decreto** do Presidente da República (art. 84, XII, da CF); atingem **pessoas**; extinguem apenas a pena, mantendo os efeitos secundários (**Súmula 631 do STJ**). A graça é individual; o indulto, coletivo.
- **Perdão judicial:** a sentença que o concede é **declaratória** da extinção da punibilidade, não subsistindo qualquer efeito condenatório (**Súmula 18 do STJ**).
- Crimes hediondos, tortura, tráfico e terrorismo são **insuscetíveis de graça e anistia** (art. 5º, XLIII, da CF); a Lei 8.072/1990 estende a vedação ao **indulto**.

## Prescrição penal

É a perda do direito de punir (ou de executar a pena) pelo **decurso do tempo**.

### Imprescritibilidade
A CF declara imprescritíveis apenas o **racismo** (art. 5º, XLII) e a **ação de grupos armados**, civis ou militares, contra a ordem constitucional e o Estado Democrático (XLIV). O STF equiparou a **injúria racial** ao racismo (HC 154.248), e a Lei 14.532/2023 passou a tipificá-la na Lei 7.716/1989.

### Tabela do art. 109 (pela pena máxima ou pela pena aplicada)
- pena **inferior a 1 ano**: **3 anos**;
- de **1 a 2 anos**: **4 anos**;
- mais de **2 até 4 anos**: **8 anos**;
- mais de **4 até 8 anos**: **12 anos**;
- mais de **8 até 12 anos**: **16 anos**;
- mais de **12 anos**: **20 anos**.

A **pena de multa** prescreve em **2 anos**, quando for a única cominada ou aplicada; quando alternativa ou cumulativa, no mesmo prazo da privativa de liberdade (art. 114).

### Redução pela metade (art. 115)
Os prazos são reduzidos de **metade** quando o agente era, ao tempo do crime, **menor de 21 anos**, ou, na data da sentença, **maior de 70 anos**.

### Espécies
1. **Prescrição da pretensão punitiva (PPP) em abstrato:** antes do trânsito em julgado, calculada pela **pena máxima** cominada ao crime (art. 109).
2. **PPP retroativa:** depois do trânsito em julgado **para a acusação** (ou improvido seu recurso), calculada pela **pena aplicada na sentença**, contada **para trás**, entre os marcos interruptivos. Desde a Lei 12.234/2010, **não** pode ter por termo inicial data **anterior à denúncia ou queixa** (art. 110, §1º).
3. **PPP intercorrente (superveniente):** também pela pena aplicada, contada **da sentença condenatória para frente**, até o trânsito em julgado definitivo.
4. **Prescrição da pretensão executória (PPE):** depois do trânsito em julgado, regula-se pela **pena aplicada**, **aumentada de 1/3 se o condenado for reincidente** (art. 110, caput).

**Súmula 220 do STJ:** a reincidência **não influi** no prazo da prescrição da pretensão **punitiva** (o aumento de 1/3 vale só para a executória).

### Termo inicial da PPP (art. 111)
- do dia em que o crime se **consumou**;
- na **tentativa**, do dia em que cessou a atividade criminosa;
- nos crimes **permanentes**, do dia em que cessou a **permanência**;
- na **bigamia** e na falsificação ou alteração de assentamento do registro civil, da data em que o fato se tornou **conhecido**;
- nos crimes contra a **dignidade sexual** ou que envolvam **violência contra a criança e o adolescente**, da data em que a vítima completar **18 anos**, salvo se a ação penal já tiver sido proposta.

### Termo inicial da PPE (art. 112)
O texto legal fala em trânsito em julgado **para a acusação**. O STF (**Tema 788**) fixou que o prazo da prescrição executória só começa a correr com o trânsito em julgado **para ambas as partes**, entendimento aplicado aos casos em que o trânsito para a acusação não havia ocorrido até 12 de novembro de 2020.

### Causas impeditivas e suspensivas (art. 116)
Antes de passar em julgado a sentença final, a prescrição **não corre**: enquanto não resolvida questão prejudicial de que dependa o reconhecimento do crime; enquanto o agente cumpre pena no exterior; na pendência de embargos de declaração ou de recursos aos Tribunais Superiores, quando **inadmissíveis**; e enquanto não cumprido ou não rescindido o **acordo de não persecução penal**. Também suspende a prescrição a suspensão do processo do réu citado por edital que não comparece nem constitui advogado (art. 366 do CPP).

### Causas interruptivas (art. 117)
O curso da prescrição **interrompe-se** (o prazo **recomeça do zero**):
1. pelo **recebimento** da denúncia ou da queixa;
2. pela **pronúncia**;
3. pela **decisão confirmatória** da pronúncia;
4. pela **publicação da sentença ou acórdão condenatórios** recorríveis (o STF entende que o acórdão que **confirma** a condenação também interrompe);
5. pelo **início ou continuação do cumprimento** da pena;
6. pela **reincidência**.

As interrupções dos incisos I a IV, relativas a um dos autores, **estendem-se aos demais** coautores do mesmo crime (art. 117, §1º).

## Esquema de revisão

- Concurso material: várias condutas, soma das penas.
- Formal próprio: uma conduta, 1/6 a 1/2; impróprio (desígnios autônomos): soma.
- Continuado: 1/6 a 2/3; específico (violência, vítimas diferentes): até o triplo.
- Prescrição no concurso: crime a crime; acréscimo da continuidade não conta (Súmula 497).
- Livramento: pena mínima de 2 anos; mais de 1/3, mais de 1/2 ou mais de 2/3; sem falta grave em 12 meses.
- Art. 107: morte, anistia/graça/indulto, abolitio, prescrição/decadência/perempção, renúncia/perdão, retratação, perdão judicial.
- Tabela do art. 109: 3, 4, 8, 12, 16, 20 anos; multa isolada em 2 anos; metade para menor de 21 ou maior de 70.
- Reincidência aumenta 1/3 só a executória (Súmula 220).$md$,
$md$CF/88: art. 5º, XLII, XLIII e XLIV; art. 84, XII.
Código Penal:
arts. 69 a 72 e 75 (concurso de crimes e limite de cumprimento);
arts. 83 a 90 (livramento condicional — art. 83 alterado pela Lei 13.964/2019);
arts. 107 a 120 (extinção da punibilidade e prescrição: arts. 109 a 112, 114, 115, 116, 117 e 119).
LEP (Lei 7.210/1984), art. 112 (progressão de regime e vedações ao livramento).
Lei 8.072/1990 (crimes hediondos). Lei 12.234/2010 (prescrição retroativa). Lei 14.532/2023 (injúria racial).
CPP, art. 366.
Súmulas 497, 711 e 715 do STF. Súmulas 18, 220 e 631 do STJ.
STF: HC 154.248 (injúria racial imprescritível); Tema 788 (termo inicial da prescrição executória).$md$,
$md$[
 {
  "pergunta": "Qual a diferença entre concurso formal e crime continuado?",
  "resposta": "No concurso formal há uma única conduta (uma ação ou omissão) que produz dois ou mais crimes, e a pena mais grave é aumentada de 1/6 a 1/2, salvo desígnios autônomos, quando as penas se somam. No crime continuado há várias condutas, que produzem crimes da mesma espécie em condições semelhantes de tempo, lugar e modo de execução, e a pena de um deles é aumentada de 1/6 a 2/3 (ou até o triplo, no continuado específico)."
 },
 {
  "pergunta": "A reincidência aumenta o prazo de prescrição?",
  "resposta": "Só o da prescrição da pretensão executória, que é aumentado de 1/3 (art. 110 do CP). Na prescrição da pretensão punitiva, a reincidência não influi (Súmula 220 do STJ). Além disso, a reincidência é causa de interrupção da prescrição executória (art. 117, VI)."
 },
 {
  "pergunta": "O que é prescrição retroativa e por que não pode ir antes da denúncia?",
  "resposta": "É a prescrição da pretensão punitiva calculada com base na pena efetivamente aplicada na sentença, depois do trânsito em julgado para a acusação, e contada para trás, entre os marcos interruptivos. Desde a Lei 12.234/2010, ela não pode ter como termo inicial data anterior ao recebimento da denúncia ou queixa (art. 110, §1º). Assim, o período entre o fato e o recebimento da denúncia só conta para a prescrição pela pena em abstrato."
 },
 {
  "pergunta": "Quem cometeu um crime aos 19 anos tem algum benefício na prescrição?",
  "resposta": "Sim. Os prazos prescricionais são reduzidos pela metade quando o agente era menor de 21 anos ao tempo do crime ou maior de 70 anos na data da sentença (art. 115 do CP). Para quem tinha 19 anos na data do fato, um crime que prescreveria em 8 anos prescreve em 4, por exemplo. A redução vale para a prescrição punitiva e para a executória."
 },
 {
  "pergunta": "Indulto apaga a condenação?",
  "resposta": "Não. Graça e indulto extinguem apenas a pena (efeitos executórios), mantendo os demais efeitos penais da condenação, como a reincidência e os maus antecedentes (Súmula 631 do STJ). Já a anistia, concedida por lei, atinge o próprio fato e apaga todos os efeitos penais, permanecendo apenas os efeitos civis, como o dever de indenizar."
 }
]$md$::jsonb,
$md$**Pegadinha 1:** "No crime continuado, a prescrição é calculada sobre a pena total, já com o acréscimo." **Errado!** O acréscimo da continuação **não se computa** (Súmula 497 do STF), e cada crime prescreve isoladamente (art. 119).

**Pegadinha 2:** "A reincidência aumenta em 1/3 o prazo da prescrição da pretensão punitiva." **Falso:** só da **executória** (Súmula 220 do STJ).

**Pegadinha 3:** "O indulto extingue todos os efeitos da condenação." **Errado:** só os **executórios** (Súmula 631 do STJ). Quem apaga os efeitos penais é a **anistia**.

**Macete da tabela do art. 109:** "**3-4-8-12-16-20**" para penas "**<1, 1-2, 2-4, 4-8, 8-12, >12**". Para a idade: "**menor de 21 no fato, maior de 70 na sentença**", prazo **pela metade**.$md$),

($md$b1000000-0000-4000-8000-000000000013$md$, $md$a1000000-0000-4000-8000-000000000007$md$, $md$Princípios e Poderes da Administração Pública$md$, $md$Regime jurídico-administrativo: supremacia e indisponibilidade do interesse público, LIMPE, princípios implícitos, nepotismo, poderes administrativos e abuso de poder$md$,
$md$## Regime jurídico-administrativo

O Direito Administrativo é o ramo do Direito Público que disciplina a **função administrativa** e os órgãos e entidades que a exercem. Seu núcleo é o **regime jurídico-administrativo**, formado por dois pilares (Celso Antônio Bandeira de Mello):

- **Supremacia do interesse público sobre o privado:** dá à Administração **prerrogativas** que o particular não tem (desapropriar, requisitar bens, alterar unilateralmente contratos, aplicar sanções, presunção de legitimidade dos atos).
- **Indisponibilidade do interesse público:** impõe **sujeições** e limites. O administrador não é dono da coisa pública; por isso precisa licitar, fazer concurso, motivar atos e prestar contas.

Prerrogativas e sujeições caminham juntas: o poder existe apenas como instrumento para cumprir o dever de atender ao interesse público (ideia de **poder-dever**).

## Princípios expressos (art. 37, caput, da CF): LIMPE

### 1. Legalidade
Para o particular, vale a **autonomia da vontade**: pode fazer tudo o que a lei não proíbe (art. 5º, II). Para a Administração vale a **legalidade estrita**: só pode fazer o que a lei **autoriza ou determina**. A doutrina moderna fala também em **juridicidade**: a Administração se submete não só à lei, mas ao Direito como um todo, incluindo os princípios constitucionais.

### 2. Impessoalidade
Tem dois sentidos:
- **Finalidade:** o ato deve atender ao interesse público, nunca a interesses pessoais (favorecer amigos ou perseguir inimigos).
- **Vedação à promoção pessoal:** a publicidade dos atos, programas e obras deve ter caráter educativo, informativo ou de orientação social, sem nomes, símbolos ou imagens que caracterizem promoção pessoal de autoridades (art. 37, §1º). Os atos são imputados ao **órgão**, não ao agente (teoria do órgão).

### 3. Moralidade
Exige atuação ética, leal e de boa-fé, não bastando a legalidade formal. É o fundamento da **Súmula Vinculante 13**, que proíbe o **nepotismo**: a nomeação de cônjuge, companheiro ou parente em linha reta, colateral ou por afinidade, **até o 3º grau**, da autoridade nomeante ou de servidor investido em cargo de direção, chefia ou assessoramento, para cargo em comissão ou função de confiança, **inclusive mediante designações recíprocas** (nepotismo cruzado). O STF admite exceção para **cargos de natureza política** (secretários e ministros), salvo fraude ou falta de qualificação técnica evidente.

### 4. Publicidade
Os atos devem ser divulgados para produzir efeitos externos e permitir o controle social. A **Lei de Acesso à Informação** (Lei 12.527/2011) consagra a publicidade como regra e o sigilo como exceção. Limites: segurança da sociedade e do Estado, intimidade, honra e imagem. O STF reconheceu ser legítima a divulgação nominal da remuneração dos servidores em sítios oficiais.

### 5. Eficiência
Inserido pela **EC 19/1998** (reforma administrativa gerencial). Exige rapidez, perfeição técnica, economicidade e resultados. Instrumentos: avaliação periódica de desempenho, contrato de gestão, perda do cargo por insuficiência de desempenho (art. 41, §1º, III).

## Princípios implícitos ou reconhecidos

- **Razoabilidade e proporcionalidade:** os meios devem ser adequados, necessários e proporcionais aos fins (art. 2º da Lei 9.784/1999). Permitem o controle judicial de atos desproporcionais, mesmo discricionários.
- **Autotutela:** a Administração pode **anular** seus atos ilegais e **revogar** os inconvenientes ou inoportunos, sem precisar ir ao Judiciário (**Súmula 473 do STF**; art. 53 da Lei 9.784/1999).
- **Segurança jurídica e proteção da confiança:** o direito de anular atos que geraram efeitos favoráveis aos destinatários **decai em 5 anos**, salvo comprovada má-fé (art. 54 da Lei 9.784/1999). Também veda a aplicação retroativa de nova interpretação (art. 2º, parágrafo único, XIII).
- **Motivação:** os atos devem indicar os fatos e os fundamentos jurídicos (art. 50 da Lei 9.784/1999).
- **Continuidade do serviço público:** os serviços essenciais não podem ser interrompidos, o que limita a greve de servidores e a invocação da exceção do contrato não cumprido contra a Administração (que só cabe após **2 meses** de atraso nos pagamentos, art. 137, §2º, IV, da Lei 14.133/2021).
- **Especialidade:** as entidades da Administração indireta ficam vinculadas às finalidades previstas na lei que as criou ou autorizou.
- **Tutela (ou controle finalístico):** a Administração direta controla as entidades da indireta, sem hierarquia, para verificar o cumprimento de suas finalidades.

## Poderes administrativos

São **instrumentos** para a satisfação do interesse público. Por isso são **poderes-deveres**: irrenunciáveis e de exercício obrigatório.

### Vinculação e discricionariedade
A doutrina moderna trata como **formas de atuação**, não como poderes autônomos:
- **Vinculada:** a lei fixa todos os elementos do ato; não há margem de escolha (ex.: concessão de aposentadoria compulsória).
- **Discricionária:** a lei deixa margem de **conveniência e oportunidade** (mérito administrativo) quanto ao motivo e ao objeto (ex.: autorização de uso de bem público). A discricionariedade é sempre **limitada pela lei** e pelos princípios.

### Poder hierárquico
Organiza, distribui e escalona as funções dentro da **mesma pessoa jurídica**. Permite dar ordens, fiscalizar, rever atos dos subordinados, **delegar** e **avocar** competências. Não há hierarquia entre a Administração direta e as entidades da indireta (há **tutela**).

**Delegação (arts. 11 a 15 da Lei 9.784/1999):** é a regra, salvo impedimento legal, podendo ocorrer inclusive para órgão não subordinado. **Não podem ser delegados** (art. 13): a edição de atos de caráter **normativo**, a decisão de **recursos administrativos** e as matérias de competência **exclusiva** do órgão ou autoridade (macete **"NoRE CE"**). A **avocação** é excepcional e temporária, por motivos relevantes devidamente justificados.

### Poder disciplinar
Apura infrações e aplica penalidades aos **servidores** e às pessoas sujeitas à disciplina administrativa por **vínculo especial** (ex.: empresa contratada). Não alcança particulares sem vínculo (para eles atua o poder de polícia). Exige **processo administrativo** com contraditório e ampla defesa (art. 5º, LV). A falta de defesa técnica por advogado no PAD **não ofende** a Constituição (**Súmula Vinculante 5**).

### Poder regulamentar (normativo)
Permite ao Chefe do Executivo expedir **decretos e regulamentos para a fiel execução das leis** (art. 84, IV), sem inovar na ordem jurídica. Exceção: o **decreto autônomo** (art. 84, VI), admitido apenas para dispor sobre organização e funcionamento da administração federal, sem aumento de despesa nem criação ou extinção de órgãos, e para extinguir funções ou cargos públicos **vagos**. O Congresso pode **sustar** os atos normativos que exorbitem do poder regulamentar (art. 49, V).

### Poder de polícia
É a atividade do Estado que **limita e condiciona** o exercício de direitos individuais em benefício do interesse público. Definição legal no **art. 78 do CTN**, que é também **fato gerador de taxa** (art. 145, II, da CF).

- **Polícia administrativa** (incide sobre bens, direitos e atividades; preventiva; ilícitos administrativos) x **polícia judiciária** (incide sobre pessoas; repressiva; ilícitos penais, preparando a atuação da Justiça).
- **Atributos:** **discricionariedade** (em regra), **autoexecutoriedade** (a Administração executa sem ordem judicial, salvo na cobrança de multas) e **coercibilidade** (imposição pela força).
- **Ciclo de polícia:** **ordem** de polícia (a lei), **consentimento** (licenças e autorizações), **fiscalização** e **sanção**.
- **Delegação:** o STF (Tema 532) admite a delegação do poder de polícia, **inclusive a sanção**, a **pessoas jurídicas de direito privado da Administração indireta** de capital social majoritariamente público que prestem exclusivamente serviço público próprio do Estado e em regime **não concorrencial**. A fase de **ordem de polícia** (legislação) é indelegável. A particulares, admite-se apenas o apoio em atos materiais (ex.: instalação de radares).
- **Prescrição:** a ação punitiva da Administração federal no exercício do poder de polícia prescreve em **5 anos** (Lei 9.873/1999).

## Abuso de poder

Ocorre quando o agente atua fora dos limites legais. Tem duas espécies:
1. **Excesso de poder:** o agente **ultrapassa os limites da sua competência** (vício de competência).
2. **Desvio de poder (ou de finalidade):** o agente atua dentro da competência, mas visando **fim diverso** do previsto em lei (vício de finalidade). Ex.: remover servidor como punição disfarçada.

A **omissão** ilegal também é forma de abuso de poder, e ambas as hipóteses podem ser combatidas por **mandado de segurança**.

## Esquema de revisão

- Regime jurídico-administrativo = supremacia (prerrogativas) + indisponibilidade (sujeições).
- LIMPE: Legalidade, Impessoalidade, Moralidade, Publicidade, Eficiência (EC 19/1998).
- Legalidade administrativa: só pode o que a lei autoriza.
- SV 13: nepotismo até o 3º grau, inclusive cruzado; exceção para cargos políticos.
- Autotutela: Súmula 473; decadência de 5 anos para anular atos favoráveis (art. 54 da Lei 9.784).
- Não se delegam: atos normativos, recursos administrativos e competência exclusiva.
- Poder de polícia: art. 78 do CTN; atributos DAC (discricionariedade, autoexecutoriedade, coercibilidade); ordem é indelegável.
- Abuso de poder = excesso (competência) ou desvio (finalidade).$md$,
$md$CF/88: art. 37, caput e §1º (princípios e vedação à promoção pessoal); art. 41, §1º, III; art. 49, V; art. 84, IV e VI; art. 145, II.
Lei 9.784/1999 (processo administrativo federal): art. 2º; arts. 11 a 15 (delegação e avocação); art. 50 (motivação); art. 53 (autotutela); art. 54 (decadência de 5 anos).
Lei 12.527/2011 (Lei de Acesso à Informação).
Lei 14.133/2021 (licitações e contratos), art. 137, §2º, IV.
Lei 9.873/1999 (prescrição da ação punitiva).
CTN, art. 78 (conceito de poder de polícia).
Súmula 473 do STF. Súmulas Vinculantes 5 e 13.
STF, Tema 532 (delegação do poder de polícia).$md$,
$md$[
 {
  "pergunta": "A Administração pode anular um ato ilegal a qualquer tempo?",
  "resposta": "Não. Pela autotutela (Súmula 473 do STF), a Administração pode anular seus atos ilegais sem ir ao Judiciário, mas, quando o ato produziu efeitos favoráveis ao destinatário, o direito de anular decai em 5 anos contados da data em que foi praticado, salvo comprovada má-fé (art. 54 da Lei 9.784/1999). Nos atos com efeitos patrimoniais contínuos, o prazo conta da percepção do primeiro pagamento. Antes de anular, a Administração deve assegurar contraditório quando houver interesses de terceiros afetados."
 },
 {
  "pergunta": "Nomear o irmão do prefeito como secretário municipal é nepotismo?",
  "resposta": "Em regra, não. O STF entende que a Súmula Vinculante 13 não se aplica automaticamente aos cargos de natureza política, como secretário municipal ou estadual e ministro de Estado. A nomeação pode ser invalidada, porém, se houver fraude, troca de favores ou ausência evidente de qualificação técnica ou idoneidade moral para o cargo. Para cargos em comissão comuns e funções de confiança, a vedação vale até o 3º grau."
 },
 {
  "pergunta": "Qual a diferença entre poder disciplinar e poder de polícia?",
  "resposta": "O poder disciplinar alcança quem tem vínculo especial com a Administração: servidores e particulares contratados ou sujeitos à sua disciplina interna. O poder de polícia alcança a coletividade em geral, limitando direitos individuais (propriedade, liberdade) em favor do interesse público, como a interdição de um restaurante pela vigilância sanitária. Multar um servidor faltoso é poder disciplinar; multar um motorista é poder de polícia."
 },
 {
  "pergunta": "Uma empresa privada pode aplicar multas de trânsito?",
  "resposta": "Uma empresa puramente privada, não. O STF (Tema 532) admite a delegação do poder de polícia, inclusive a fase de sanção, apenas a pessoas jurídicas de direito privado integrantes da Administração indireta (empresas públicas e sociedades de economia mista), com capital majoritariamente público, que prestem exclusivamente serviço público próprio do Estado e em regime não concorrencial. A particulares contratados cabe apenas o apoio material, como operar radares, sem decidir sobre a sanção."
 },
 {
  "pergunta": "O que pode ser objeto de delegação de competência?",
  "resposta": "A delegação é a regra e pode ser feita parcialmente, inclusive a órgão não subordinado hierarquicamente, quando conveniente por razões técnicas, sociais, econômicas, jurídicas ou territoriais (art. 12 da Lei 9.784/1999). Não podem ser delegados: a edição de atos normativos, a decisão de recursos administrativos e as matérias de competência exclusiva (art. 13). O ato de delegação é revogável a qualquer tempo, e as decisões tomadas por delegação consideram-se editadas pelo delegado."
 }
]$md$::jsonb,
$md$**Pegadinha 1:** "Pelo princípio da legalidade, a Administração pode fazer tudo o que a lei não proíbe." **Errado!** Essa é a legalidade do **particular**. A Administração só pode fazer o que a lei **autoriza**.

**Pegadinha 2:** "A eficiência está no texto original da CF/88." **Falso:** foi incluída pela **EC 19/1998**.

**Pegadinha 3:** "O decreto regulamentar pode criar obrigações não previstas em lei." **Errado:** ele apenas dá **fiel execução** à lei. O decreto autônomo (art. 84, VI) tem objeto restrito.

**Macete da delegação:** não se delegam **No**rmativos, **R**ecursos e competência **E**xclusiva: "**NoRE**".$md$),

($md$b1000000-0000-4000-8000-000000000014$md$, $md$a1000000-0000-4000-8000-000000000007$md$, $md$Atos Administrativos$md$, $md$Conceito, elementos (competência, finalidade, forma, motivo e objeto), atributos, classificação, espécies, convalidação, anulação, revogação e controle judicial$md$,
$md$## Conceito

Ato administrativo é a **manifestação unilateral de vontade da Administração Pública** (ou de quem lhe faça as vezes, como concessionárias), que, agindo nessa qualidade, tem por fim imediato **adquirir, resguardar, transferir, modificar, extinguir e declarar direitos** ou impor obrigações aos administrados ou a si própria, sob **regime de direito público** e sujeita a controle judicial (Hely Lopes Meirelles).

### Ato x fato administrativo
- **Ato administrativo:** manifestação de vontade que produz efeitos jurídicos (ex.: uma licença para construir).
- **Fato administrativo:** atividade material da Administração, sem manifestação de vontade dirigida a efeitos jurídicos (ex.: pavimentar uma rua, a morte de um servidor).

Nem todo ato **da** Administração é ato **administrativo**: quando ela atua sob regime de direito privado (ex.: locação de imóvel como locatária), pratica **ato da Administração regido pelo direito privado**.

## Elementos ou requisitos (art. 2º da Lei 4.717/1965)

Macete **COFIFOMOB**: **Co**mpetência, **Fi**nalidade, **Fo**rma, **Mo**tivo e **Ob**jeto.

1. **Competência (sujeito):** o poder atribuído por **lei** ao agente para praticar o ato. É **irrenunciável**, **intransferível** (salvo delegação e avocação), **imprescritível** e **improrrogável**. Vícios: **excesso de poder** (fora da competência), **usurpação de função** (quem pratica nem é agente público; ato inexistente) e **função de fato** (agente irregularmente investido; atos válidos perante terceiros de boa-fé).
2. **Finalidade:** o resultado que a Administração quer alcançar. Em **sentido amplo**, é sempre o interesse público; em **sentido estrito**, é o fim específico previsto na lei para aquele ato. O vício é o **desvio de finalidade** (desvio de poder). É sempre **vinculada**.
3. **Forma:** o modo de exteriorização do ato. Em regra, **escrita**, mas há atos verbais (ordens a subordinados) e por sinais (semáforos, apitos de guarda de trânsito). O **silêncio** administrativo não é ato, é fato, salvo quando a lei lhe atribuir efeito.
4. **Motivo:** a **situação de fato e de direito** que autoriza ou exige a prática do ato. Ex.: a infração cometida é o motivo da multa.
5. **Objeto (conteúdo):** o efeito jurídico imediato que o ato produz. Ex.: na demissão, o objeto é o rompimento do vínculo. Deve ser lícito, possível, certo e moral.

### Elementos vinculados e discricionários
- Sempre **vinculados**: **competência, finalidade e forma**.
- Nos atos **discricionários**, o **motivo** e o **objeto** podem ser discricionários: é o **mérito administrativo** (conveniência e oportunidade).

### Motivo x motivação
- **Motivo:** o pressuposto de fato e de direito (o elemento do ato).
- **Motivação:** a **exposição escrita** dos motivos, que integra a forma. É obrigatória nas hipóteses do art. 50 da Lei 9.784/1999 (atos que neguem, limitem ou afetem direitos; imponham sanções; dispensem licitação; decidam recursos; anulem, revoguem ou convalidem atos, entre outras), devendo ser **explícita, clara e congruente**, admitindo-se a motivação *aliunde* (remissão a pareceres anteriores, art. 50, §1º).

### Teoria dos motivos determinantes
Os motivos **declarados** pela Administração **vinculam** a validade do ato, mesmo quando a motivação não era obrigatória. Se o motivo for **falso ou inexistente**, o ato é nulo. Exemplo clássico: a exoneração de servidor ocupante de cargo em comissão é *ad nutum* e dispensa motivação, mas, se a autoridade declarar que exonerou "por falta de verbas" e logo nomear outra pessoa para o mesmo cargo, o ato é inválido.

## Atributos

Macete **PATI**:
- **Presunção de legitimidade e de veracidade:** presume-se que o ato foi editado conforme a lei e que os fatos alegados são verdadeiros. É **relativa** (*juris tantum*): cabe ao interessado provar o contrário. Está presente em **todos** os atos.
- **Autoexecutoriedade:** a Administração executa o ato diretamente, sem precisar de ordem judicial, quando a lei autorizar ou em situação de urgência (ex.: demolição de prédio em ruína, apreensão de mercadorias estragadas). Não existe na cobrança de **multas**, que exige execução fiscal.
- **Tipicidade:** o ato deve corresponder a figuras previamente definidas em lei.
- **Imperatividade:** o ato se impõe a terceiros independentemente de sua concordância (poder extroverso). Não existe nos atos **negociais** (licença, autorização) e **enunciativos** (certidões, pareceres), que dependem de pedido ou apenas declaram situações.

## Classificação

- **Quanto à liberdade:** vinculados x discricionários.
- **Quanto à formação da vontade:**
  - **Simples:** manifestação de **um** órgão (singular ou colegiado).
  - **Complexo:** manifestação de **dois ou mais órgãos**, que se fundem para formar **um único ato** (ex.: nomeação de dirigente que depende da vontade de dois órgãos). Para o STF, a **aposentadoria** era tratada como ato complexo, aperfeiçoado com o registro no Tribunal de Contas. A partir do Tema 445, o Tribunal de Contas tem **5 anos**, contados da chegada do processo, para julgar a legalidade da concessão, sob pena de o ato se tornar definitivo.
  - **Composto:** vontade de **um órgão**, dependente da verificação de **outro** (aprovação, visto, homologação). Há um ato principal e um acessório.
- **Quanto aos destinatários:** gerais (abstratos) x individuais.
- **Quanto aos efeitos:** constitutivos, declaratórios e enunciativos.

## Espécies

1. **Normativos:** contêm comando geral e abstrato (decretos regulamentares, regimentos, resoluções, deliberações).
2. **Ordinatórios:** disciplinam o funcionamento interno da Administração e a conduta dos agentes (instruções, circulares, avisos, portarias, ordens de serviço, ofícios, despachos).
3. **Negociais:** a Administração consente com uma pretensão do particular.
   - **Licença:** ato **vinculado** e **definitivo**; preenchidos os requisitos, o particular tem direito a ela (licença para construir, para dirigir).
   - **Autorização:** ato **discricionário** e **precário** (porte de arma, uso de bem público para evento).
   - **Permissão:** ato **discricionário** e **precário**, em regra no interesse coletivo (permissão de uso de bem público para banca de jornal).
   - **Admissão, aprovação, homologação, visto.**
4. **Enunciativos:** atestam ou declaram situações, sem manifestar vontade (certidões, atestados, pareceres, apostilas).
5. **Punitivos:** aplicam sanções (multas, interdições, demissões).

## Extinção do ato administrativo

### Anulação (invalidação)
- **Fundamento:** **ilegalidade** (vício em qualquer elemento).
- **Quem pode:** a **própria Administração** (autotutela) ou o **Poder Judiciário** (provocado).
- **Efeitos:** **ex tunc** (retroagem), ressalvados os direitos de terceiros de boa-fé.
- **Prazo:** 5 anos para atos favoráveis ao destinatário, salvo má-fé (art. 54 da Lei 9.784/1999).
- É, em regra, **dever** da Administração (Súmula 473: "pode"; art. 53 da Lei 9.784: "deve").

### Revogação
- **Fundamento:** **conveniência e oportunidade** (o ato é válido, mas deixou de atender ao interesse público).
- **Quem pode:** **somente a Administração** que praticou o ato. O Judiciário só revoga os **seus próprios** atos administrativos, nunca os do Executivo.
- **Efeitos:** **ex nunc** (não retroagem), respeitados os direitos adquiridos.
- **Atos irrevogáveis:** os **vinculados**; os que **exauriram** seus efeitos (consumados); os que geraram **direitos adquiridos** (Súmula 473); os **enunciativos**; os atos que integram um **procedimento** (pela preclusão); e quando já **exaurida a competência** da autoridade.

### Outras formas
- **Cassação:** o **beneficiário descumpre** as condições que deveria manter (ex.: cassação da licença de funcionamento de hotel que vira casa de jogos).
- **Caducidade:** **lei superveniente** torna o ato incompatível (ex.: permissão de uso de área que passa a ser proibida pelo novo plano diretor).
- **Contraposição (derrubada):** um ato posterior, de competência diversa, produz efeitos opostos (ex.: a exoneração extingue os efeitos da nomeação).
- **Extinção natural, subjetiva e objetiva:** cumprimento dos efeitos, desaparecimento do sujeito ou do objeto.

## Convalidação

É a **correção de um ato com vício sanável**, com efeitos **ex tunc**. Pelo **art. 55 da Lei 9.784/1999**, os atos com defeitos sanáveis podem ser convalidados pela própria Administração quando **não acarretarem lesão ao interesse público nem prejuízo a terceiros**.

Vícios **sanáveis** (macete **"FOCO"**: FOrma e COmpetência):
- **Competência**, salvo a competência **exclusiva** e em razão da **matéria**;
- **Forma**, salvo se a forma for **essencial** à validade do ato.

Vícios **insanáveis:** finalidade, motivo e objeto.

## Controle judicial

O Judiciário controla a **legalidade** (legitimidade) dos atos administrativos, vinculados ou discricionários, mas **não** o **mérito** (conveniência e oportunidade), sob pena de violar a separação de Poderes. Isso não impede o controle dos atos discricionários quanto aos aspectos de legalidade, incluindo **razoabilidade, proporcionalidade**, existência e veracidade dos motivos (teoria dos motivos determinantes) e desvio de finalidade.

## Esquema de revisão

- Elementos: COFIFOMOB; competência, finalidade e forma sempre vinculados.
- Mérito = motivo e objeto nos atos discricionários.
- Atributos: PATI; presunção em todos; imperatividade não existe em atos negociais e enunciativos.
- Licença = vinculada e definitiva; autorização e permissão = discricionárias e precárias.
- Anulação: ilegalidade, ex tunc, Administração ou Judiciário, 5 anos.
- Revogação: conveniência, ex nunc, só a Administração.
- Convalidação: vícios de FOrma e COmpetência (não exclusiva).$md$,
$md$Lei 4.717/1965 (Ação Popular), art. 2º (elementos do ato e vícios).
Lei 9.784/1999: arts. 11 a 17 (competência); art. 50 (motivação); arts. 53 a 55 (anulação, revogação, decadência e convalidação).
CF/88: art. 5º, XXXV (inafastabilidade do controle judicial); art. 2º (separação de Poderes); art. 71, III (registro de aposentadorias pelo TCU).
Súmulas 346 e 473 do STF.
STF, Tema 445 (prazo de 5 anos para o Tribunal de Contas julgar a legalidade de aposentadorias).$md$,
$md$[
 {
  "pergunta": "O Judiciário pode anular um ato discricionário?",
  "resposta": "Pode, desde que o fundamento seja a ilegalidade, e não a mera discordância quanto à conveniência e oportunidade. O juiz pode examinar a competência, a forma, a finalidade, a existência e a veracidade dos motivos (teoria dos motivos determinantes) e a razoabilidade e proporcionalidade da medida. O que ele não pode é substituir a escolha legítima do administrador pela sua própria, nem revogar o ato."
 },
 {
  "pergunta": "Qual a diferença entre licença e autorização?",
  "resposta": "A licença é ato vinculado e definitivo: se o particular preencher os requisitos legais, tem direito subjetivo à sua concessão, como na licença para construir. A autorização é ato discricionário e precário: a Administração avalia a conveniência e pode revogá-la a qualquer tempo, em regra sem indenização, como na autorização de porte de arma ou de uso de bem público para um evento."
 },
 {
  "pergunta": "Todo ato com vício pode ser convalidado?",
  "resposta": "Não. Só os vícios sanáveis, que, segundo a doutrina majoritária, estão na competência (desde que não seja exclusiva nem em razão da matéria) e na forma (desde que não seja essencial). Além disso, a convalidação não pode causar lesão ao interesse público nem prejuízo a terceiros (art. 55 da Lei 9.784/1999). Vícios de finalidade, motivo e objeto são insanáveis e levam à anulação."
 },
 {
  "pergunta": "A exoneração de cargo em comissão precisa ser motivada?",
  "resposta": "Não. O cargo em comissão é de livre nomeação e exoneração (art. 37, II, da CF), por isso a exoneração é ad nutum. Porém, se a autoridade decidir declarar o motivo, ficará vinculada a ele pela teoria dos motivos determinantes: se o motivo for falso ou inexistente, o ato será inválido."
 },
 {
  "pergunta": "A multa aplicada pela Administração é autoexecutória?",
  "resposta": "A aplicação da multa é ato imperativo, mas a cobrança forçada não é autoexecutória. Se o particular não pagar, a Administração precisa inscrever o valor em dívida ativa e ajuizar execução fiscal (Lei 6.830/1980). Atos como a apreensão de mercadorias impróprias, a interdição de estabelecimento ou a demolição de construção em risco, por outro lado, podem ser autoexecutórios."
 }
]$md$::jsonb,
$md$**Pegadinha 1:** "A revogação opera efeitos ex tunc." **Errado!** Revogação é **ex nunc**; anulação é **ex tunc**.

**Pegadinha 2:** "O Poder Judiciário pode revogar atos do Executivo por inconveniência." **Falso:** o Judiciário só **anula** atos de outros Poderes, por ilegalidade. Revogar, só os **próprios** atos administrativos.

**Pegadinha 3:** "A imperatividade está presente em todos os atos administrativos." **Errado:** o atributo presente em **todos** é a **presunção de legitimidade**. A imperatividade não existe nos atos negociais e enunciativos.

**Macetes:** elementos = **COFIFOMOB**; atributos = **PATI**; vícios convalidáveis = **FOCO** (FOrma e COmpetência).$md$),

($md$b1000000-0000-4000-8000-000000000015$md$, $md$a1000000-0000-4000-8000-000000000008$md$, $md$Inquérito Policial, Juiz das Garantias e ANPP$md$, $md$Sistema acusatório, características e instauração do inquérito, prazos, indiciamento, arquivamento, juiz das garantias e acordo de não persecução penal$md$,
$md$## Sistema acusatório

O art. 3º-A do CPP, incluído pela Lei 13.964/2019 (Pacote Anticrime), declara que o processo penal terá **estrutura acusatória**, vedadas a iniciativa do juiz na fase de investigação e a substituição da atuação probatória do órgão de acusação. No sistema acusatório, as funções de **acusar, defender e julgar** ficam com sujeitos diferentes, e o juiz deve se manter **imparcial e equidistante**.

## Inquérito policial: conceito e natureza

O inquérito policial é o **procedimento administrativo**, pré-processual, conduzido pela **polícia judiciária** (Polícia Civil e Polícia Federal), destinado a apurar a **materialidade** e a **autoria** de uma infração penal, para formar a convicção (*opinio delicti*) do titular da ação penal.

Por ser **procedimento** e não processo, **vícios no inquérito não contaminam a ação penal**, em regra. Mas provas ilícitas obtidas na investigação são inadmissíveis e devem ser desentranhadas (art. 157), assim como as delas derivadas.

## Características

1. **Escrito:** todas as peças são reduzidas a escrito ou datilografadas (art. 9º).
2. **Sigiloso:** a autoridade assegura o sigilo necessário à elucidação do fato (art. 20). O sigilo **não alcança o defensor**: é direito dele ter acesso amplo aos elementos de prova **já documentados** que digam respeito ao exercício do direito de defesa (**Súmula Vinculante 14**; art. 7º, XIV, do Estatuto da OAB). Diligências em andamento podem ficar fora do acesso.
3. **Inquisitivo (inquisitorial):** não há, em regra, contraditório e ampla defesa plenos. Ainda assim, o advogado pode assistir o investigado e apresentar razões e quesitos, sob pena de nulidade dos atos subsequentes (art. 7º, XXI, do Estatuto da OAB, Lei 13.245/2016).
4. **Oficioso:** nos crimes de ação penal pública incondicionada, a autoridade deve instaurá-lo **de ofício** ao tomar conhecimento do fato.
5. **Oficial:** conduzido por órgão oficial do Estado (delegado de polícia).
6. **Indisponível:** a autoridade policial **não pode mandar arquivar** os autos de inquérito (art. 17).
7. **Dispensável:** não é indispensável à ação penal; se o titular já tiver elementos suficientes, pode oferecer denúncia sem ele (arts. 12, 27, 39, §5º, e 46, §1º).
8. **Discricionário:** o delegado tem liberdade para conduzir as diligências (art. 14), mas deve realizar o exame de corpo de delito quando a infração deixar vestígios (art. 158).

### Valor probatório
O juiz **não pode fundamentar a condenação exclusivamente** nos elementos informativos colhidos na investigação, ressalvadas as provas **cautelares, não repetíveis e antecipadas** (art. 155).

## Instauração (art. 5º)

**Ação penal pública incondicionada:**
- **de ofício**, por **portaria** do delegado;
- por **requisição** do Ministério Público (a requisição do juiz é incompatível com o sistema acusatório, segundo a doutrina majoritária);
- a **requerimento** do ofendido ou de seu representante (se indeferido, cabe recurso ao chefe de Polícia, §2º);
- pelo **auto de prisão em flagrante**.

**Ação penal pública condicionada:** depende de **representação** do ofendido ou de **requisição do Ministro da Justiça** (§4º).

**Ação penal privada:** depende de **requerimento** de quem tenha qualidade para intentá-la (§5º).

**Notitia criminis inqualificada (denúncia anônima):** por si só não autoriza a instauração do inquérito nem medidas invasivas. A autoridade deve fazer **diligências preliminares** para verificar a verossimilhança dos fatos (STF e STJ).

## Indiciamento

É o ato pelo qual o delegado aponta formalmente alguém como **provável autor** da infração. É **privativo do delegado de polícia** e deve ser **fundamentado**, mediante análise técnico-jurídica do fato, indicando autoria, materialidade e circunstâncias (art. 2º, §6º, da Lei 12.830/2013). O juiz e o MP **não podem requisitar** o indiciamento (STF).

## Prazos para conclusão (art. 10)

- **Indiciado preso:** **10 dias**, contados da prisão.
- **Indiciado solto:** **30 dias**, prorrogável pelo juiz quando o fato for de difícil elucidação (§3º).

Prazos especiais:
- **Justiça Federal:** 15 dias (preso), prorrogável por mais 15 (Lei 5.010/1966, art. 66); 30 dias (solto).
- **Lei de Drogas:** 30 dias (preso) e 90 dias (solto), podendo ser duplicados (Lei 11.343/2006, art. 51).
- **Crimes contra a economia popular:** 10 dias, preso ou solto (Lei 1.521/1951).

## Relatório e arquivamento

Concluídas as investigações, o delegado elabora **relatório** e remete os autos ao juiz (ou ao MP, conforme a organização local). O MP pode:
1. **oferecer denúncia**;
2. **requisitar novas diligências** imprescindíveis (art. 16);
3. **propor acordo de não persecução penal**;
4. **promover o arquivamento**.

### Arquivamento após o Pacote Anticrime
O art. 28 passou a prever que o **MP ordena o arquivamento** e comunica a vítima, o investigado e a autoridade policial, submetendo a decisão à **instância de revisão ministerial**. No julgamento das ADIs sobre o Pacote Anticrime, o STF deu **interpretação conforme** ao dispositivo: o MP submete sua manifestação de arquivamento ao **juiz competente**, que, se verificar **patente ilegalidade ou teratologia**, pode submeter a matéria à revisão da instância competente do órgão ministerial. A vítima também pode provocar essa revisão.

### Desarquivamento
Arquivado o inquérito por falta de base para a denúncia, a autoridade policial pode proceder a novas pesquisas se tiver notícia de **outras provas** (art. 18). E, arquivado por decisão a requerimento do MP, **não pode a ação penal ser iniciada sem novas provas** (**Súmula 524 do STF**).

**Coisa julgada material:** o arquivamento por **atipicidade** do fato ou por **extinção da punibilidade** (ex.: prescrição) faz coisa julgada material e impede o desarquivamento. Exceção: certidão de óbito **falsa** (o STF admite retomar a persecução). Quanto ao arquivamento por **excludente de ilicitude**, há divergência: o **STF** entende que **não** faz coisa julgada material (admite desarquivamento com provas novas); o **STJ** entende que faz.

## Juiz das garantias (arts. 3º-B a 3º-F)

Criado pelo Pacote Anticrime, é o juiz responsável pelo **controle da legalidade da investigação** e pela **salvaguarda dos direitos individuais** cuja franquia tenha sido reservada à autorização judicial (decidir sobre prisões, interceptações, buscas, quebras de sigilo, prorrogação do inquérito etc.). O objetivo é preservar a imparcialidade do juiz que vai julgar o mérito, que não terá participado da investigação.

No julgamento das **ADIs 6298, 6299, 6300 e 6305**, o STF:
- declarou a **constitucionalidade** e a **obrigatoriedade** do juiz das garantias, fixando prazo de **12 meses, prorrogáveis por mais 12**, para sua implementação;
- deu interpretação conforme para assentar que a competência do juiz das garantias **cessa com o oferecimento da denúncia** (e não com o recebimento, como previa o texto legal);
- determinou que, após o oferecimento da denúncia, o **juiz da instrução** reexamine em até **10 dias** a necessidade das medidas cautelares em curso;
- afastou o juiz das garantias dos processos de competência **originária dos tribunais**, do **Tribunal do Júri** e dos casos de **violência doméstica e familiar**, mantendo-o na **Justiça Eleitoral**.

## Acordo de não persecução penal (ANPP) — art. 28-A

É um **negócio jurídico pré-processual** entre o MP e o investigado, assistido por defensor, que evita o oferecimento da denúncia.

### Requisitos (cumulativos)
- **não** ser caso de arquivamento;
- confissão **formal e circunstanciada** da prática da infração;
- infração **sem violência ou grave ameaça**;
- **pena mínima inferior a 4 anos**, consideradas as causas de aumento e diminuição aplicáveis ao caso (§1º);
- ser o acordo **necessário e suficiente** para a reprovação e prevenção do crime.

### Vedações (§2º)
- cabimento de **transação penal** (Juizados Especiais);
- investigado **reincidente** ou com elementos que indiquem conduta criminal **habitual, reiterada ou profissional**, salvo se insignificantes as infrações penais pretéritas;
- ter sido beneficiado, nos **5 anos** anteriores, por ANPP, transação penal ou suspensão condicional do processo;
- crimes praticados no âmbito de **violência doméstica ou familiar** ou contra a **mulher por razões da condição de sexo feminino**.

### Condições (ajustadas cumulativa ou alternativamente)
Reparar o dano ou restituir a coisa à vítima, salvo impossibilidade; renunciar a bens e direitos indicados pelo MP como instrumentos, produto ou proveito do crime; prestar serviços à comunidade; pagar prestação pecuniária; cumprir outra condição indicada pelo MP, proporcional e compatível com a infração.

### Procedimento e efeitos
- O acordo é **formalizado por escrito**, firmado pelo MP, pelo investigado e por seu defensor, e **homologado pelo juiz** em audiência, que verifica a **voluntariedade** ouvindo o investigado na presença do defensor (§§3º e 4º).
- Se o juiz considerar as condições inadequadas, devolve os autos ao MP para reformular a proposta (§5º); pode também recusar a homologação (§7º).
- Se o MP **recusar** propor o acordo, o investigado pode requerer a remessa dos autos ao **órgão superior** do MP (§14).
- **Cumprido** o acordo, o juiz decreta a **extinção da punibilidade** (§13). O ANPP **não gera reincidência nem maus antecedentes**, constando apenas para impedir novo benefício em 5 anos (§12).
- **Descumprido**, o MP comunica ao juízo para rescisão e posterior oferecimento de denúncia (§10).

**Retroatividade:** o STF entendeu que o ANPP pode ser aplicado a processos iniciados antes da Lei 13.964/2019, desde que ainda **não haja trânsito em julgado** e que o pedido seja feito na primeira oportunidade após a vigência da lei, conforme a tese fixada pelo Plenário. Confira a orientação mais recente antes da prova, pois o tema teve oscilações.

## Esquema de revisão

- Inquérito: procedimento administrativo, inquisitivo, sigiloso (exceto ao defensor, SV 14), escrito, oficioso, oficial, indisponível e dispensável.
- Delegado não arquiva inquérito (art. 17).
- Prazos: 10 dias preso, 30 dias solto (CPP); federais e drogas têm regras próprias.
- Súmula 524: arquivado o inquérito, só com provas novas.
- Atipicidade e extinção da punibilidade: coisa julgada material.
- Juiz das garantias: obrigatório; atua até o **oferecimento** da denúncia; não atua no júri, violência doméstica e processos originários.
- ANPP: sem violência ou grave ameaça, pena mínima inferior a 4 anos, confissão, não reincidente; não gera reincidência.$md$,
$md$CPP (Decreto-Lei 3.689/1941):
arts. 3º-A a 3º-F (sistema acusatório e juiz das garantias — Lei 13.964/2019);
arts. 4º a 23 (inquérito policial); art. 5º (instauração); art. 10 (prazos); art. 17 (vedação de arquivamento pelo delegado); art. 18 (novas provas); art. 20 (sigilo);
art. 28 (arquivamento) e art. 28-A (acordo de não persecução penal);
art. 155 (valor probatório dos elementos informativos); art. 157 (provas ilícitas).
Lei 12.830/2013, art. 2º, §6º (indiciamento).
Lei 8.906/1994, art. 7º, XIV e XXI (acesso aos autos e assistência ao investigado).
Lei 5.010/1966, art. 66. Lei 11.343/2006, art. 51.
Súmula Vinculante 14. Súmula 524 do STF.
STF, ADIs 6298, 6299, 6300 e 6305 (juiz das garantias e arquivamento).$md$,
$md$[
 {
  "pergunta": "O advogado pode ver o inquérito sigiloso?",
  "resposta": "Sim, quanto aos elementos de prova já documentados nos autos que digam respeito ao exercício do direito de defesa (Súmula Vinculante 14). O acesso pode ser restringido apenas em relação a diligências em andamento, cuja publicidade comprometeria sua eficácia, como uma interceptação telefônica em curso. A negativa injustificada autoriza reclamação ao STF e pode configurar crime de abuso de autoridade."
 },
 {
  "pergunta": "O delegado pode arquivar um inquérito se concluir que não houve crime?",
  "resposta": "Não. A autoridade policial não pode mandar arquivar autos de inquérito (art. 17 do CPP). Ela elabora o relatório e encaminha os autos. Quem promove o arquivamento é o Ministério Público, com controle judicial nos casos de patente ilegalidade ou teratologia, segundo a interpretação dada pelo STF ao art. 28."
 },
 {
  "pergunta": "Arquivado o inquérito, a investigação pode ser reaberta?",
  "resposta": "Depende do fundamento. Se o arquivamento foi por falta de provas, a investigação pode ser retomada diante de notícia de novas provas (art. 18 do CPP), e a denúncia só pode ser oferecida com provas novas (Súmula 524 do STF). Se foi por atipicidade ou por extinção da punibilidade, há coisa julgada material e não se pode reabrir, salvo no caso de certidão de óbito falsa."
 },
 {
  "pergunta": "Cabe ANPP em crime de furto qualificado?",
  "resposta": "Em tese, sim. O furto qualificado (art. 155, §4º, do CP) tem pena mínima de 2 anos e é praticado sem violência ou grave ameaça. Preenchidos os demais requisitos (confissão formal e circunstanciada, não reincidência, ausência de habitualidade criminosa e de benefício nos últimos 5 anos), o MP pode propor o acordo. Já o roubo, por envolver violência ou grave ameaça, não admite ANPP."
 },
 {
  "pergunta": "Até quando atua o juiz das garantias?",
  "resposta": "Segundo o STF (ADIs 6298, 6299, 6300 e 6305), a competência do juiz das garantias cessa com o oferecimento da denúncia ou queixa, e não com o seu recebimento, como dizia o texto do art. 3º-C. A partir daí, o juiz da instrução e julgamento decide sobre o recebimento da denúncia e reexamina, em até 10 dias, a necessidade das medidas cautelares em curso."
 }
]$md$::jsonb,
$md$**Pegadinha 1:** "O inquérito policial é indispensável ao oferecimento da denúncia." **Errado!** O inquérito é **dispensável**.

**Pegadinha 2:** "O delegado pode arquivar o inquérito quando constatar a atipicidade." **Falso:** o inquérito é **indisponível** para a autoridade policial (art. 17).

**Pegadinha 3:** "A competência do juiz das garantias termina com o recebimento da denúncia." Era o texto da lei, mas o **STF** fixou que termina com o **oferecimento**.

**Pegadinha 4:** "O ANPP exige pena **máxima** inferior a 4 anos." **Errado:** o critério é a pena **mínima** inferior a 4 anos. E o acordo **não gera reincidência**.$md$),

($md$b1000000-0000-4000-8000-000000000016$md$, $md$a1000000-0000-4000-8000-000000000008$md$, $md$Prisões e Medidas Cautelares$md$, $md$Prisão em flagrante e suas espécies, audiência de custódia, prisão preventiva, prisão temporária, prisão domiciliar, medidas cautelares diversas e fiança$md$,
$md$## Visão geral

No Brasil, ninguém será preso senão em **flagrante delito** ou por **ordem escrita e fundamentada** da autoridade judiciária competente, salvo transgressão militar ou crime propriamente militar (art. 5º, LXI, da CF). Existem duas grandes categorias de prisão:

- **Prisão-pena:** decorre de sentença penal condenatória **transitada em julgado**.
- **Prisão cautelar (processual):** decretada antes do trânsito em julgado, para proteger a investigação ou o processo. Espécies: **flagrante**, **preventiva** e **temporária**.

Pelo **princípio da presunção de inocência** (art. 5º, LVII), a prisão cautelar é **exceção** e deve ser a **última opção** (*ultima ratio*): só cabe quando não for possível substituí-la por outra medida cautelar (art. 282, §6º). Pelo **art. 283**, ninguém pode ser preso senão em flagrante ou por ordem judicial fundamentada, em decorrência de prisão cautelar ou de condenação transitada em julgado.

### Execução provisória da pena
No julgamento das **ADCs 43, 44 e 54** (2019), o STF declarou constitucional o art. 283 e vedou a **execução automática da pena após condenação em 2ª instância**: antes do trânsito em julgado, o réu só pode ficar preso se presentes os requisitos da preventiva. Exceção: no **Tribunal do Júri**, o STF (Tema 1068) admitiu a **execução imediata** da condenação imposta pelo Conselho de Sentença, em respeito à **soberania dos veredictos**, independentemente do total da pena.

## Princípios das medidas cautelares (art. 282)

- **Necessidade:** para aplicação da lei penal, para a investigação ou a instrução criminal e, nos casos expressos, para evitar a prática de infrações penais.
- **Adequação:** à gravidade do crime, às circunstâncias do fato e às condições pessoais do agente.
- **Vedação da atuação de ofício:** após o Pacote Anticrime, o juiz **não pode decretar medidas cautelares de ofício**, nem na investigação nem no processo; depende de requerimento das partes ou de representação da autoridade policial (art. 282, §2º, e art. 311).
- **Contraditório prévio:** em regra, o juiz intima a parte contrária antes de decidir, salvo urgência ou perigo de ineficácia da medida (art. 282, §3º).

## Prisão em flagrante

Flagrante vem do latim *flagrare* (queimar, arder): é o crime que ainda "queima". Qualquer do povo **pode** e as autoridades policiais e seus agentes **devem** prender quem esteja em flagrante delito (art. 301).

### Espécies (art. 302)
1. **Próprio (real, perfeito):** o agente **está cometendo** a infração (I) ou **acaba de cometê-la** (II).
2. **Impróprio (quase flagrante):** o agente é **perseguido, logo após**, pela autoridade, pelo ofendido ou por qualquer pessoa, em situação que faça presumir ser autor da infração (III). Não há prazo fixo; a perseguição deve ser contínua.
3. **Presumido (ficto):** o agente é **encontrado, logo depois**, com instrumentos, armas, objetos ou papéis que façam presumir ser ele o autor da infração (IV).

### Flagrantes especiais
- **Preparado (provocado):** um agente provocador **induz** alguém a praticar o crime e, ao mesmo tempo, toma providências para impedir a consumação. É **crime impossível**: "Não há crime, quando a preparação do flagrante pela polícia torna impossível a sua consumação" (**Súmula 145 do STF**).
- **Esperado:** a polícia, sabendo que o crime vai ocorrer, apenas **aguarda** o momento para agir, sem induzir ninguém. É **válido**.
- **Forjado:** criam-se provas de um crime que não existiu (ex.: plantar droga). É **ilegal**, e quem forjou responde por crime.
- **Diferido (retardado, ação controlada):** a polícia **retarda** a intervenção para colher mais provas ou identificar mais envolvidos, mantendo a observação. É previsto na Lei de Organizações Criminosas (Lei 12.850/2013, art. 8º), com comunicação prévia ao juiz, e na Lei de Drogas (art. 53, II), com autorização judicial.

### Crimes permanentes e habituais
- **Permanentes** (sequestro, tráfico na modalidade "ter em depósito"): o flagrante é possível **enquanto não cessar a permanência** (art. 303). O ingresso em domicílio sem mandado exige **fundadas razões**, justificadas posteriormente, que indiquem flagrante no interior da casa (STF, Tema 280).
- **Habituais** (exercício ilegal da medicina): a doutrina majoritária não admite flagrante pela prática de um ato isolado.

### Procedimento
Lavra-se o **auto de prisão em flagrante** (art. 304), com oitiva do condutor, das testemunhas e interrogatório do conduzido. Em até **24 horas** da prisão, o auto deve ser encaminhado ao juiz, e o preso recebe a **nota de culpa** (art. 306). Se o autuado não informar o nome de advogado, cópia integral vai para a **Defensoria Pública**.

### Audiência de custódia (art. 310)
O preso deve ser apresentado ao juiz em até **24 horas**, em audiência com a presença do acusado, de seu advogado ou defensor público e do MP. O juiz deve, fundamentadamente:
1. **relaxar a prisão ilegal**;
2. **converter** a prisão em flagrante em **preventiva**, quando presentes os requisitos do art. 312 e se revelarem inadequadas ou insuficientes as medidas cautelares diversas; ou
3. **conceder liberdade provisória**, com ou sem fiança.

O juiz **não pode converter o flagrante em preventiva de ofício**: é necessário pedido do MP ou representação da autoridade policial (STF e STJ). Se o agente praticou o fato amparado por **excludente de ilicitude**, o juiz pode conceder liberdade provisória mediante termo de comparecimento (art. 310, §1º).

## Prisão preventiva (arts. 311 a 316)

Pode ser decretada em **qualquer fase** da investigação ou do processo, a requerimento do MP, do querelante ou do assistente, ou por representação da autoridade policial, mas **nunca de ofício** (art. 311).

### Pressupostos (art. 312)
**Fumus comissi delicti:** prova da **existência do crime** e **indício suficiente de autoria**, somados ao **perigo gerado pelo estado de liberdade** do imputado.

**Periculum libertatis** (fundamentos):
1. garantia da **ordem pública**;
2. garantia da **ordem econômica**;
3. **conveniência da instrução criminal**;
4. assegurar a **aplicação da lei penal**.

Também cabe em caso de **descumprimento** de outras medidas cautelares (art. 312, §1º). A decisão deve ser **motivada** em receio de perigo e na existência concreta de **fatos novos ou contemporâneos** que a justifiquem (§2º).

### Hipóteses de cabimento (art. 313)
1. crimes **dolosos** punidos com pena privativa de liberdade **máxima superior a 4 anos**;
2. condenado por outro crime doloso, em sentença transitada em julgado, ressalvado o período depurador (**reincidente** em crime doloso);
3. crime envolvendo **violência doméstica e familiar** contra mulher, criança, adolescente, idoso, enfermo ou pessoa com deficiência, para garantir a execução das **medidas protetivas de urgência**;
4. **dúvida sobre a identidade civil** da pessoa, que deve ser posta em liberdade logo após a identificação (§1º).

**Vedações (art. 313, §2º):** a preventiva **não** pode ser decretada com a finalidade de **antecipação de cumprimento de pena** ou como decorrência imediata de investigação criminal ou da apresentação ou recebimento de denúncia. Também **não** cabe se o juiz verificar que o agente agiu amparado por **excludente de ilicitude** (art. 314).

### Fundamentação reforçada (art. 315)
Não se considera fundamentada a decisão que se limita a reproduzir o texto da lei, emprega conceitos jurídicos indeterminados sem explicar sua incidência ou invoca motivos que se prestariam a justificar qualquer outra decisão.

### Revisão periódica (art. 316, parágrafo único)
O órgão que decretou a preventiva deve **revisar a necessidade** de sua manutenção a cada **90 dias**, de ofício, sob pena de tornar a prisão ilegal. Para o STF, a inobservância do prazo **não gera revogação automática**: o juízo deve ser instado a reavaliar a legalidade e a atualidade dos fundamentos (ADI 6581).

## Prisão temporária (Lei 7.960/1989)

- Cabe **apenas na fase de investigação** (inquérito policial), nunca durante o processo.
- **Não pode ser decretada de ofício:** depende de representação da autoridade policial ou de requerimento do MP.
- **Prazo:** **5 dias**, prorrogável por igual período em caso de extrema e comprovada necessidade. Nos **crimes hediondos e equiparados** (tortura, tráfico e terrorismo): **30 dias**, prorrogável por mais 30 (Lei 8.072/1990, art. 2º, §4º).
- Ao fim do prazo, o preso deve ser **solto imediatamente**, independentemente de nova ordem, salvo se já decretada a preventiva.
- **Hipóteses (art. 1º):** imprescindível para as investigações (I); indiciado sem residência fixa ou que não fornece elementos de identidade (II); fundadas razões de autoria ou participação em crimes do rol (III: homicídio doloso, sequestro, roubo, extorsão, estupro, tráfico, organização criminosa, entre outros). O STF (ADIs 3360 e 4109) fixou que a temporária exige, **cumulativamente**: imprescindibilidade para a investigação; fundadas razões de autoria em crime do rol do inciso III; justificativa em fatos novos ou contemporâneos; adequação à gravidade concreta do crime; e insuficiência das medidas cautelares diversas.

## Prisão domiciliar (arts. 317 a 318-B)

É a **substituição** da preventiva pelo recolhimento na residência, quando o agente for:
- maior de **80 anos**;
- extremamente debilitado por motivo de **doença grave**;
- imprescindível aos cuidados especiais de pessoa menor de **6 anos** ou com deficiência;
- **gestante**;
- **mulher com filho de até 12 anos** de idade incompletos;
- **homem**, caso seja o **único responsável** pelos cuidados do filho de até 12 anos incompletos.

Para a gestante e a mãe ou responsável por criança ou pessoa com deficiência, a substituição é a regra, desde que o crime **não** tenha sido cometido com **violência ou grave ameaça** e **não** tenha sido praticado **contra o filho ou dependente** (art. 318-A), o que consolidou o entendimento do STF no **HC coletivo 143.641**.

## Medidas cautelares diversas da prisão (art. 319)

1. comparecimento periódico em juízo;
2. proibição de acesso ou frequência a determinados lugares;
3. proibição de manter contato com pessoa determinada;
4. proibição de ausentar-se da comarca;
5. recolhimento domiciliar no período noturno e nos dias de folga;
6. suspensão do exercício de função pública ou de atividade econômica ou financeira;
7. internação provisória do inimputável ou semi-imputável, nos crimes com violência ou grave ameaça;
8. **fiança**;
9. **monitoração eletrônica**.

Elas só se aplicam a infrações a que for **cominada pena privativa de liberdade**, isolada, cumulativa ou alternativamente (art. 283, §1º).

## Fiança

- A **autoridade policial** pode conceder fiança nas infrações cuja pena privativa de liberdade **máxima não seja superior a 4 anos** (art. 322). Nos demais casos, a fiança é requerida ao **juiz**, que decide em 48 horas.
- **Crimes inafiançáveis** (art. 5º, XLII a XLIV, da CF e art. 323 do CPP): **racismo**; **tortura**, **tráfico** de drogas, **terrorismo** e crimes **hediondos**; ação de **grupos armados**, civis ou militares, contra a ordem constitucional e o Estado Democrático. Macete: "**3TH + RAÇÃO**" (Tortura, Tráfico, Terrorismo, Hediondos, Racismo e AÇÃO de grupos armados).
- **Inafiançável não significa que o preso fica preso:** o STF admite **liberdade provisória sem fiança** nesses crimes, se ausentes os requisitos da preventiva. O que se veda é apenas a fiança.

## Esquema de revisão

- Flagrante: próprio (está cometendo ou acaba de cometer), impróprio (perseguido logo após), presumido (encontrado logo depois).
- Súmula 145: flagrante preparado = crime impossível; esperado é válido.
- Custódia: 24 horas; relaxar, converter (nunca de ofício) ou conceder liberdade provisória.
- Preventiva: nunca de ofício; art. 312 (ordem pública, econômica, instrução, aplicação da lei); art. 313 (dolosos com pena máxima superior a 4 anos e outros); revisão a cada 90 dias.
- Temporária: só no inquérito; 5 + 5 dias; hediondos 30 + 30.
- Fiança pelo delegado: pena máxima até 4 anos.
- 2ª instância: sem execução automática (ADCs 43, 44 e 54); júri admite execução imediata (Tema 1068).$md$,
$md$CF/88: art. 5º, XLII a XLIV (inafiançabilidade), LVII (presunção de inocência), LXI (hipóteses de prisão), LXII a LXVI (direitos do preso).
CPP: arts. 282 a 285 (disposições gerais e medidas cautelares); arts. 301 a 310 (prisão em flagrante e audiência de custódia);
arts. 311 a 316 (prisão preventiva); arts. 317 a 318-B (prisão domiciliar); art. 319 (cautelares diversas); arts. 321 a 350 (liberdade provisória e fiança).
Lei 7.960/1989 (prisão temporária). Lei 8.072/1990, art. 2º, §4º.
Lei 12.850/2013, art. 8º (ação controlada). Lei 11.343/2006, art. 53, II.
Súmula 145 do STF.
STF: ADCs 43, 44 e 54; Tema 1068 (execução imediata no júri); Tema 280 (ingresso em domicílio); ADIs 3360 e 4109 (temporária); ADI 6581 (revisão de 90 dias); HC 143.641.$md$,
$md$[
 {
  "pergunta": "O juiz pode converter a prisão em flagrante em preventiva sem pedido do MP?",
  "resposta": "Não. Após o Pacote Anticrime, o art. 311 do CPP proíbe a decretação da preventiva de ofício, e o STF e o STJ entendem que isso inclui a conversão do flagrante na audiência de custódia. É necessário requerimento do Ministério Público, do querelante ou do assistente, ou representação da autoridade policial."
 },
 {
  "pergunta": "Qual a diferença entre flagrante preparado e flagrante esperado?",
  "resposta": "No flagrante preparado, um agente provocador induz o sujeito a praticar o crime e, ao mesmo tempo, impede sua consumação. É crime impossível, e a prisão é ilegal (Súmula 145 do STF). No flagrante esperado, a polícia apenas aguarda o momento em que o crime vai ocorrer, sem induzir ninguém, e a prisão é válida."
 },
 {
  "pergunta": "Se o juiz não revisar a preventiva em 90 dias, o preso deve ser solto?",
  "resposta": "Não automaticamente. O art. 316, parágrafo único, exige a revisão a cada 90 dias, mas o STF (ADI 6581) entendeu que o descumprimento do prazo não implica revogação automática da prisão. O juízo competente deve ser provocado a reavaliar a legalidade e a atualidade dos fundamentos, e a prisão pode ser mantida se ainda necessária."
 },
 {
  "pergunta": "Quem é preso por crime hediondo pode responder em liberdade?",
  "resposta": "Pode. Crimes hediondos são inafiançáveis, mas isso apenas proíbe a concessão de fiança. O STF admite liberdade provisória sem fiança, com ou sem outras medidas cautelares, quando não estiverem presentes os requisitos da prisão preventiva. Vedações abstratas à liberdade provisória são consideradas inconstitucionais."
 },
 {
  "pergunta": "A prisão temporária pode ser decretada durante a ação penal?",
  "resposta": "Não. A prisão temporária serve apenas para a fase de investigação (inquérito policial), quando imprescindível para as investigações. Iniciado o processo, a única prisão cautelar possível é a preventiva. A temporária tem prazo de 5 dias, prorrogável por mais 5, ou de 30 dias, prorrogável por mais 30, nos crimes hediondos e equiparados."
 }
]$md$::jsonb,
$md$**Pegadinha 1:** "O juiz pode decretar a preventiva de ofício durante o processo." **Errado!** Desde a Lei 13.964/2019, **nunca de ofício** (art. 311).

**Pegadinha 2:** "No flagrante presumido, o agente é perseguido logo após o crime." **Errado:** isso é o flagrante **impróprio**. No **presumido**, ele é **encontrado** logo depois com objetos que façam presumir a autoria.

**Pegadinha 3:** "Crime inafiançável impede a liberdade provisória." **Falso:** impede só a **fiança**; cabe liberdade provisória **sem fiança**.

**Pegadinha 4:** confundir prazos. Temporária: **5 + 5** (comum) e **30 + 30** (hediondos). Custódia: **24 horas**. Revisão da preventiva: **90 dias**.$md$),

($md$b1000000-0000-4000-8000-000000000017$md$, $md$a1000000-0000-4000-8000-000000000009$md$, $md$Empresário, Sociedades e Desconsideração da Personalidade Jurídica$md$, $md$Teoria da empresa, conceito de empresário, capacidade e impedimentos, registro, sociedades simples e empresárias, sociedade limitada, estabelecimento e trespasse, desconsideração$md$,
$md$## Da teoria dos atos de comércio à teoria da empresa

O **Código Comercial de 1850** adotava a **teoria dos atos de comércio** (de origem francesa): era comerciante quem praticava, com habitualidade, os atos que a lei listava como mercantis. Atividades como a prestação de serviços e a atividade rural ficavam de fora.

O **Código Civil de 2002** revogou a primeira parte do Código Comercial e adotou a **teoria da empresa** (de origem italiana, Código Civil de 1942): o que importa não é o tipo de ato, mas a **forma como a atividade é organizada**. O Direito Comercial passou a ser chamado de **Direito Empresarial**. A parte do Código Comercial sobre **comércio marítimo** continua em vigor.

## Conceito de empresário (art. 966)

Considera-se empresário quem exerce **profissionalmente atividade econômica organizada** para a **produção ou a circulação de bens ou de serviços**.

Elementos:
1. **Profissionalismo:** habitualidade, pessoalidade (em nome próprio) e domínio das informações sobre a atividade.
2. **Atividade econômica:** com finalidade de **lucro**.
3. **Organização:** articulação dos **fatores de produção** (capital, mão de obra, insumos e tecnologia).
4. **Produção ou circulação de bens ou serviços.**

**Empresa** é a **atividade**; **empresário** é o **sujeito** (pessoa física, o empresário individual, ou jurídica, a sociedade empresária); **estabelecimento** é o **conjunto de bens** usados na atividade.

### Quem não é empresário (art. 966, parágrafo único)
Quem exerce **profissão intelectual**, de natureza **científica, literária ou artística**, ainda que com auxílio de colaboradores (médicos, advogados, engenheiros, escritores, músicos), **salvo se o exercício da profissão constituir elemento de empresa**. Exemplo: o médico que atende em seu consultório não é empresário; mas, se ele montar um hospital em que sua atuação pessoal se dilui em uma estrutura organizada, a atividade passa a ser empresarial.

### Atividade rural (art. 971)
O empresário rural pode **optar** por se inscrever na Junta Comercial. Se o fizer, fica equiparado ao empresário para todos os efeitos (inclusive para requerer recuperação judicial). A inscrição é **facultativa** e tem natureza **constitutiva**.

### Cooperativas e sociedades por ações (art. 982, parágrafo único)
Independentemente do objeto, a **sociedade anônima** é **sempre empresária** e a **cooperativa** é **sempre simples**.

## Capacidade e impedimentos

- Podem exercer a atividade de empresário os que estiverem em **pleno gozo da capacidade civil** e não forem **legalmente impedidos** (art. 972). O menor **emancipado** pode ser empresário.
- **Incapaz:** não pode **iniciar** a atividade, mas pode **continuar** a empresa antes exercida por ele enquanto capaz, por seus pais ou pelo autor de herança, mediante **autorização judicial**, por meio de representante ou devidamente assistido (art. 974). Os bens que o incapaz já possuía ao tempo da sucessão ou da interdição, estranhos ao acervo da empresa, **não ficam sujeitos** ao resultado dela.
- **Impedidos** (ex.: servidores públicos em certas situações, magistrados, membros do MP, militares da ativa, falidos não reabilitados): se exercerem a atividade, **respondem pelas obrigações contraídas** (art. 973). O ato não é nulo, para proteger terceiros de boa-fé.
- **Cônjuges:** podem contratar sociedade entre si ou com terceiros, desde que não sejam casados no regime da **comunhão universal** ou da **separação obrigatória** (art. 977).

## Registro (art. 967)

É **obrigatória** a inscrição do empresário no **Registro Público de Empresas Mercantis** da respectiva sede (**Junta Comercial**, Lei 8.934/1994), **antes do início** da atividade. O registro tem natureza **declaratória** (a condição de empresário decorre do exercício da atividade), salvo no caso do empresário rural.

Consequências da falta de registro (**empresário irregular**): não pode requerer **recuperação judicial** nem falência de outro empresário (mas pode ter sua falência decretada e pode pedir a autofalência); não pode participar de licitações; sofre restrições fiscais e, na sociedade em comum, os sócios respondem **ilimitadamente**.

As **sociedades simples** são registradas no **Registro Civil das Pessoas Jurídicas**; as **sociedades de advogados**, exclusivamente na **OAB**.

## Microempreendedor e pequenas empresas

A **LC 123/2006** dá tratamento diferenciado e favorecido às microempresas (ME) e empresas de pequeno porte (EPP), com base na receita bruta anual, e ao **Microempreendedor Individual (MEI)**, com regime simplificado de registro e tributação. O enquadramento não é tipo societário: é uma **qualificação** tributária e administrativa.

## Sociedades

### Não personificadas
- **Sociedade em comum (arts. 986 a 990):** a que não registrou seus atos constitutivos. Os sócios respondem **solidária e ilimitadamente** pelas obrigações sociais, com **benefício de ordem** (os bens sociais respondem primeiro), **exceto** o sócio que **contratou pela sociedade**, que não tem esse benefício (art. 990). Entre os sócios, a existência da sociedade só se prova por escrito; terceiros podem prová-la de qualquer modo (art. 987).
- **Sociedade em conta de participação (arts. 991 a 996):** sociedade **oculta**, sem personalidade jurídica. O **sócio ostensivo** exerce a atividade em seu nome e responde sozinho perante terceiros; o **sócio participante** (oculto) só se obriga perante o ostensivo. Seu registro **não confere** personalidade jurídica.

### Personificadas
- **Sociedade simples:** atividade não empresarial (ex.: sociedade de médicos sem elemento de empresa).
- **Sociedades empresárias:** **nome coletivo** (todos os sócios respondem ilimitadamente), **comandita simples** (comanditados ilimitadamente; comanditários limitados ao valor da quota), **limitada**, **anônima** e **comandita por ações**.

### Sociedade limitada (arts. 1.052 a 1.087)
É o tipo societário mais usado no Brasil.
- **Responsabilidade:** a de cada sócio é **restrita ao valor de suas quotas**, mas **todos respondem solidariamente pela integralização do capital social** (art. 1.052). Integralizado o capital, o patrimônio pessoal dos sócios fica protegido, salvo desconsideração.
- **Contribuição em serviços:** é **vedada** (art. 1.055, §2º).
- **Sociedade limitada unipessoal:** desde a Lei 13.874/2019 (Declaração de Direitos de Liberdade Econômica), a limitada pode ser constituída por **uma ou mais pessoas** (art. 1.052, §1º).
- **Fim da EIRELI:** a Lei 14.195/2021 transformou as EIRELIs existentes em **sociedades limitadas unipessoais**, e a Lei 14.382/2022 revogou o art. 980-A do CC.
- **Regência supletiva:** nas omissões, aplicam-se as normas da sociedade simples, salvo se o contrato social previr a regência supletiva pela Lei das S.A. (art. 1.053).
- **Administração:** por uma ou mais pessoas designadas no contrato social ou em ato separado, sócios ou não (art. 1.060).

## Nome empresarial (arts. 1.155 a 1.168)

- **Firma:** formada pelo **nome civil** do empresário ou de um ou mais sócios (ex.: "João Silva & Cia. Ltda."). Também serve como **assinatura**.
- **Denominação:** formada por **expressão de fantasia** ou indicação do objeto, podendo conter nome civil (ex.: "Alfa Tecnologia Ltda.").
- O empresário individual só usa **firma**; a **S.A.** só usa **denominação**; a **limitada** pode usar firma ou denominação, sempre seguida da palavra "limitada" ou "Ltda.". Omitida a palavra "limitada", os administradores que empregarem a firma ou denominação respondem **solidária e ilimitadamente** (art. 1.158, §3º).
- O nome empresarial **não pode ser objeto de alienação** (art. 1.164).

## Estabelecimento empresarial e trespasse

**Estabelecimento** é todo **complexo de bens organizado**, para exercício da empresa, por empresário ou sociedade empresária (art. 1.142). Inclui bens corpóreos (máquinas, mercadorias) e incorpóreos (marca, ponto, clientela como atributo). É uma **universalidade de fato** e pode ser objeto unitário de negócios jurídicos.

O **trespasse** é a alienação do estabelecimento. Regras:
- O contrato só produz efeitos perante terceiros depois de **averbado** na Junta Comercial e **publicado** (art. 1.144).
- Se ao alienante **não restarem bens suficientes** para solver o passivo, a eficácia da alienação depende do **pagamento de todos os credores** ou do **consentimento** destes, de modo expresso ou tácito, em **30 dias** a partir da notificação (art. 1.145). Sem isso, o trespasse pode ser ato de falência.
- O **adquirente** responde pelo pagamento dos débitos anteriores à transferência, **desde que regularmente contabilizados**, continuando o devedor primitivo **solidariamente obrigado** pelo prazo de **1 ano**, contado da publicação quanto aos créditos vencidos, e da data do vencimento quanto aos demais (art. 1.146).
- **Cláusula de não restabelecimento:** não havendo autorização expressa, o alienante **não pode fazer concorrência** ao adquirente nos **5 anos** subsequentes à transferência (art. 1.147).
- **Débitos trabalhistas e tributários** seguem regras próprias (arts. 10 e 448 da CLT; art. 133 do CTN).

## Desconsideração da personalidade jurídica

A pessoa jurídica tem **autonomia patrimonial**: seus bens não se confundem com os dos sócios (art. 49-A do CC). A desconsideração permite, **excepcionalmente**, que o juiz afaste essa autonomia em um caso concreto, para atingir o patrimônio dos sócios ou administradores. Não extingue nem anula a pessoa jurídica.

### Teoria maior (art. 50 do CC)
Exige **abuso da personalidade jurídica**, caracterizado por:
- **Desvio de finalidade:** utilização da pessoa jurídica com o propósito de **lesar credores** e para a prática de atos ilícitos de qualquer natureza (§1º).
- **Confusão patrimonial:** ausência de separação de fato entre os patrimônios, caracterizada por cumprimento repetitivo de obrigações do sócio pela sociedade (ou vice-versa), transferência de ativos sem contraprestação, salvo de valor proporcionalmente insignificante, e outros atos de descumprimento da autonomia patrimonial (§2º).

A Lei 13.874/2019 acrescentou que:
- a desconsideração atinge apenas os sócios ou administradores **beneficiados direta ou indiretamente** pelo abuso;
- a **mera existência de grupo econômico** não autoriza a desconsideração (§4º);
- a **mera expansão ou alteração da finalidade original** da atividade não constitui desvio de finalidade (§5º).

A simples **insolvência** ou o **encerramento irregular** das atividades, por si sós, **não** bastam para a desconsideração pelo CC (STJ).

### Teoria menor
Basta a **insolvência** da pessoa jurídica ou que sua personalidade seja **obstáculo ao ressarcimento** dos prejuízos. Aplica-se nas relações de **consumo** (art. 28, §5º, do CDC) e nos danos **ambientais** (art. 4º da Lei 9.605/1998). Na Justiça do Trabalho, também é amplamente aplicada.

### Desconsideração inversa (art. 50, §3º)
Atinge o patrimônio da **pessoa jurídica** para pagar dívidas do **sócio** que esvaziou seu patrimônio pessoal transferindo bens à sociedade (comum em divórcios e execuções de alimentos).

### Procedimento (arts. 133 a 137 do CPC)
O **incidente de desconsideração** pode ser instaurado a pedido da parte ou do MP, em **qualquer fase** do processo, inclusive no cumprimento de sentença e na execução. Suspende o processo (salvo se requerida na petição inicial), e o sócio é **citado** para se manifestar e requerer provas em **15 dias**. Acolhido o pedido, a alienação ou oneração de bens havida em fraude de execução é **ineficaz** em relação ao requerente (art. 137). O juiz **não pode** decretar a desconsideração de ofício nas relações regidas pelo CC.

## Esquema de revisão

- Empresário = profissionalismo + atividade econômica + organização + bens ou serviços (art. 966).
- Profissão intelectual não é empresa, salvo elemento de empresa.
- S.A. sempre empresária; cooperativa sempre simples; rural pode optar.
- Incapaz só continua empresa, com autorização judicial; impedido responde pelas obrigações.
- Limitada: responsabilidade até o valor das quotas, solidariedade pela integralização; pode ser unipessoal; EIRELI extinta.
- Trespasse: alienante solidário por 1 ano; não concorrência por 5 anos.
- Desconsideração: teoria maior (CC, abuso) x menor (CDC e ambiental, insolvência); inversa; incidente do CPC.$md$,
$md$Código Civil:
art. 49-A (autonomia patrimonial); art. 50 (desconsideração);
arts. 966 a 980 (empresário, capacidade, impedimentos, registro, rural e cônjuges);
arts. 981 a 996 (sociedades, sociedade em comum e em conta de participação);
arts. 1.052 a 1.087 (sociedade limitada);
arts. 1.142 a 1.149 (estabelecimento e trespasse);
arts. 1.155 a 1.168 (nome empresarial).
Lei 13.874/2019 (Liberdade Econômica). Lei 14.195/2021 e Lei 14.382/2022 (fim da EIRELI).
Lei 8.934/1994 (registro empresarial). LC 123/2006 (ME, EPP e MEI).
CDC, art. 28, §5º. Lei 9.605/1998, art. 4º.
CPC/2015, arts. 133 a 137 (incidente de desconsideração).
CTN, art. 133. CLT, arts. 10 e 448.$md$,
$md$[
 {
  "pergunta": "Médico ou advogado pode ser empresário?",
  "resposta": "Em regra, não. Quem exerce profissão intelectual de natureza científica, literária ou artística não é considerado empresário, ainda que conte com auxiliares (art. 966, parágrafo único, do CC). A exceção é quando o exercício da profissão constitui elemento de empresa, ou seja, quando a atuação pessoal se dilui numa estrutura organizada, como num grande hospital. O advogado, porém, nunca pode exercer a advocacia sob forma empresarial: a sociedade de advogados é sempre registrada na OAB."
 },
 {
  "pergunta": "Na sociedade limitada, o sócio nunca responde com seus bens?",
  "resposta": "A regra é que cada sócio responde até o valor de suas quotas, mas todos respondem solidariamente pela integralização do capital social (art. 1.052 do CC). Enquanto o capital não estiver totalmente integralizado, qualquer sócio pode ser chamado a completar o que falta. Além disso, o patrimônio pessoal pode ser atingido em casos de desconsideração da personalidade jurídica, de responsabilidade tributária (art. 135 do CTN) ou de uso do nome sem a palavra limitada."
 },
 {
  "pergunta": "Quem compra um estabelecimento responde pelas dívidas do vendedor?",
  "resposta": "Sim, pelos débitos anteriores à transferência que estejam regularmente contabilizados. O vendedor continua solidariamente obrigado pelo prazo de 1 ano, contado da publicação para os créditos já vencidos e do vencimento para os demais (art. 1.146 do CC). Débitos trabalhistas e tributários seguem regras próprias e mais rigorosas (CLT e art. 133 do CTN)."
 },
 {
  "pergunta": "A falta de bens da empresa permite cobrar diretamente do sócio?",
  "resposta": "Depende da relação jurídica. Nas relações civis e empresariais, aplica-se a teoria maior (art. 50 do CC), que exige abuso da personalidade jurídica, por desvio de finalidade ou confusão patrimonial; a mera insolvência ou o encerramento irregular não bastam. Nas relações de consumo e nos danos ambientais, aplica-se a teoria menor, em que basta a insolvência ou que a personalidade jurídica seja obstáculo ao ressarcimento."
 },
 {
  "pergunta": "Uma pessoa sozinha pode abrir uma limitada?",
  "resposta": "Sim. Desde a Lei 13.874/2019, a sociedade limitada pode ser constituída por uma ou mais pessoas (art. 1.052, §1º, do CC): é a sociedade limitada unipessoal. Ela substituiu na prática a antiga EIRELI, que exigia capital mínimo de 100 salários mínimos e foi extinta pelas Leis 14.195/2021 e 14.382/2022."
 }
]$md$::jsonb,
$md$**Pegadinha 1:** "O registro na Junta Comercial é constitutivo da condição de empresário." **Errado!** Em regra é **declaratório**. Só é **constitutivo** para o **empresário rural**.

**Pegadinha 2:** "O incapaz pode iniciar atividade empresarial com autorização judicial." **Falso:** ele só pode **continuar** a empresa (art. 974).

**Pegadinha 3:** "A existência de grupo econômico autoriza a desconsideração." **Errado:** a **mera** existência de grupo econômico não basta (art. 50, §4º).

**Pegadinha 4:** a cláusula de não concorrência no trespasse é de **5 anos**; a solidariedade do alienante é de **1 ano**.$md$),

($md$b1000000-0000-4000-8000-000000000018$md$, $md$a1000000-0000-4000-8000-000000000009$md$, $md$Títulos de Crédito$md$, $md$Conceito, princípios (cartularidade, literalidade, autonomia), classificação, endosso, aval, protesto, letra de câmbio, nota promissória, cheque, duplicata e prescrição$md$,
$md$## Conceito

O conceito clássico, de **Cesare Vivante**, foi incorporado pelo **art. 887 do CC**: título de crédito é o **documento necessário ao exercício do direito literal e autônomo nele contido**, e somente produz efeito quando preencha os requisitos da lei.

Os títulos facilitam a **circulação do crédito**: quem recebe um título pode transferi-lo a terceiros com segurança, sem precisar investigar a relação que lhe deu origem.

### Legislação aplicável
- **Letra de câmbio e nota promissória:** **Lei Uniforme de Genebra** (LUG, Decreto 57.663/1966).
- **Cheque:** Lei 7.357/1985.
- **Duplicata:** Lei 5.474/1968; duplicata escritural (eletrônica): Lei 13.775/2018.
- **Código Civil (arts. 887 a 926):** aplica-se **supletivamente**, salvo disposição diversa de lei especial (art. 903). Ou seja: para os títulos típicos com lei própria, **prevalece a lei especial**.

## Princípios

### 1. Cartularidade (incorporação)
O direito está **incorporado** ao documento (cártula). Para exigir o crédito, é preciso **apresentar o título original**, e quem paga deve exigir sua **entrega**. Consequência: em regra, a execução deve ser instruída com o **original**.

Está **mitigada** pelos **títulos eletrônicos**: o art. 889, §3º, do CC admite a emissão a partir de caracteres criados em computador, e a duplicata escritural dispensa a cártula. A duplicata pode ainda ser executada sem o título, com o **protesto por indicações** e o comprovante de entrega da mercadoria.

### 2. Literalidade
Só vale o que está **escrito no título**. Um aval dado em documento separado, por exemplo, não produz efeitos cambiais. A quitação deve constar do próprio título.

### 3. Autonomia
Cada obrigação assumida no título é **independente** das demais. Se uma obrigação for nula (ex.: assinatura de um incapaz), as outras continuam válidas (art. 7º da LUG; art. 13 da Lei do Cheque). Desdobra-se em dois **subprincípios**:
- **Abstração:** o título se **desvincula da relação que lhe deu origem** (causa) quando posto em circulação.
- **Inoponibilidade das exceções pessoais ao terceiro de boa-fé:** o devedor **não pode** opor ao portador de boa-fé as defesas que tinha contra o credor originário (art. 17 da LUG; art. 916 do CC). Exemplo: A emite nota promissória a B para pagar um carro com defeito. B endossa a C, de boa-fé. A não pode recusar o pagamento a C alegando o defeito do carro; deve pagar e cobrar de B.

## Classificação

- **Quanto ao modelo:** **livre** (letra de câmbio, nota promissória) x **vinculado**, com padrão obrigatório (cheque, duplicata).
- **Quanto à estrutura:**
  - **ordem de pagamento**, com três figuras (sacador, sacado e tomador): letra de câmbio, cheque e duplicata;
  - **promessa de pagamento**, com duas figuras (emitente e beneficiário): nota promissória.
- **Quanto à emissão:** **causal**, que só pode ser emitido em determinadas hipóteses (a **duplicata**, vinculada a compra e venda mercantil ou prestação de serviços) x **não causal** ou **abstrato** (letra de câmbio, nota promissória, cheque).
- **Quanto à circulação:** **ao portador** (transfere-se pela simples tradição; o cheque ao portador é limitado a pequenos valores pela Lei 8.021/1990), **nominativo à ordem** (transfere-se por **endosso**) e **nominativo não à ordem** (transfere-se por **cessão civil de crédito**).

## Atos cambiais

### Saque
É a **criação** (emissão) do título.

### Aceite
É o ato pelo qual o **sacado** concorda em pagar a ordem, tornando-se **devedor principal**. Existe na **letra de câmbio** (onde é **facultativo**) e na **duplicata** (onde é **obrigatório**, e só pode ser recusado pelos motivos dos arts. 7º e 8º da Lei 5.474/1968: avaria, vícios, divergências de prazo ou preço, não recebimento da mercadoria). **O cheque não admite aceite** (art. 6º da Lei do Cheque): o banco sacado não se obriga cambialmente.

### Endosso
É o ato pelo qual o credor (**endossante**) **transfere** o título a outra pessoa (**endossatário**). Basta a assinatura no **verso** do título.

- **Efeitos:** transfere a titularidade e, nos títulos regidos por **lei especial** (LUG, Lei do Cheque), o endossante **também se torna garantidor** do pagamento (art. 15 da LUG; art. 21 da Lei do Cheque). Nos títulos atípicos regidos pelo **CC**, o endossante **não responde** pelo cumprimento, salvo cláusula expressa em contrário (art. 914).
- **Em preto:** indica o endossatário. **Em branco:** só a assinatura, tornando o título ao portador.
- **Endosso parcial:** é **nulo** (art. 12 da LUG; art. 912, parágrafo único, do CC).
- **Endosso-mandato (procuração):** transfere apenas o **exercício** dos direitos (ex.: ao banco, para cobrança). O endossatário não pode endossar senão como procurador.
- **Endosso-caução (pignoratício):** transfere o título em **garantia** de uma obrigação.
- **Endosso póstumo (tardio):** feito **após o protesto** por falta de pagamento ou após o prazo para fazê-lo; produz efeitos de **cessão civil de crédito** (art. 20 da LUG).
- **Cláusula "não à ordem":** impede a transferência por endosso; o título só circula por cessão civil.

### Aval
É a **garantia** de pagamento dada por um terceiro (**avalista**) em favor de um devedor do título (**avalizado**). O avalista responde da **mesma forma** que o avalizado (art. 32 da LUG; art. 899 do CC), e sua obrigação é **autônoma**: subsiste ainda que a obrigação do avalizado seja nula por qualquer razão que não seja vício de forma.

- **Forma:** assinatura no **anverso** (frente) do título basta; no verso, é preciso a expressão "por aval".
- **Aval em branco:** não indica o avalizado; considera-se dado em favor do **sacador** (letra de câmbio) ou do **emitente**.
- **Aval parcial:** o CC **proíbe** (art. 897, parágrafo único), mas a **LUG** (art. 30) e a **Lei do Cheque** (art. 29) **admitem**. Para títulos típicos, prevalece a lei especial: **é válido**.
- **Outorga conjugal:** o art. 1.647, III, do CC exige autorização do cônjuge para prestar aval, salvo no regime de separação absoluta. O **STJ** entende que essa exigência se aplica apenas aos **títulos atípicos** regidos pelo CC, e **não** aos títulos típicos (letra de câmbio, nota promissória, cheque, duplicata), para não comprometer a circulação do crédito.

### Aval x fiança
- **Natureza:** o aval é obrigação **cambial**, lançada no título; a fiança é **contrato** acessório.
- **Autonomia:** o aval é **autônomo**; a fiança é **acessória** e segue a sorte da obrigação principal.
- **Benefício de ordem:** **não existe** no aval; **existe** na fiança, salvo renúncia.
- **Forma:** o aval é dado **no próprio título**; a fiança, em qualquer instrumento escrito.

## Protesto (Lei 9.492/1997)

É o ato formal e solene pelo qual se prova a **inadimplência** e o descumprimento de obrigação originada em títulos e outros documentos de dívida.

- Para cobrar o **devedor principal** (aceitante, emitente) e seu avalista, o protesto é **facultativo**.
- Para cobrar os **coobrigados** (endossantes e seus avalistas, e o sacador na letra de câmbio), o protesto é **necessário**, salvo cláusula "sem despesas" ou "sem protesto".
- O protesto **interrompe a prescrição** (art. 202, III, do CC).
- O **cancelamento** do protesto, após o pagamento, cabe ao **devedor**, salvo pactuação em contrário (STJ, recurso repetitivo).

## Títulos em espécie

### Letra de câmbio
Ordem de pagamento do **sacador** ao **sacado** para pagar ao **tomador**. Admite aceite facultativo. Vencimentos: à vista, a dia certo, a tempo certo da data e a tempo certo da vista.

### Nota promissória
**Promessa de pagamento** do **emitente** ao **beneficiário**. Não há aceite. O emitente é o devedor principal. É título **abstrato**, mas, quando vinculada a contrato (ex.: de abertura de crédito), perde a autonomia e a executividade se o contrato for ilíquido (**Súmula 258 do STJ**).

### Cheque (Lei 7.357/1985)
- **Ordem de pagamento à vista** dada ao **banco** (sacado), sobre fundos disponíveis. Qualquer menção em contrário considera-se **não escrita** (art. 32).
- **Cheque pré-datado (pós-datado):** a data futura não impede a apresentação, mas a **apresentação antecipada** gera **dano moral** (**Súmula 370 do STJ**).
- **Prazo de apresentação** (art. 33): **30 dias** se emitido na **mesma praça** do pagamento; **60 dias** se em **praça diferente**, contados da emissão. Perdido o prazo, o portador perde o direito de cobrar os **endossantes** e seus avalistas, mas não o emitente (salvo se havia fundos e eles deixaram de existir por fato não imputável ao emitente).
- **Cheque cruzado:** só pode ser pago a um banco ou a cliente do banco sacado, mediante crédito em conta.
- **Sustação:** **revogação (contraordem)**, pelo **emitente**, que só produz efeito depois de expirado o prazo de apresentação; **oposição**, pelo emitente ou portador legitimado, por **relevante razão de direito** (perda, furto, roubo), com efeito imediato.

### Duplicata (Lei 5.474/1968)
- Título **causal**: só pode ser emitida a partir de **fatura** de **compra e venda mercantil** a prazo ou de **prestação de serviços**. A emissão sem causa (duplicata simulada) é crime (art. 172 do CP).
- **Aceite obrigatório**: o sacado só pode recusá-lo pelos motivos legais.
- **Execução** (art. 15): da duplicata **aceita**, protestada ou não; da duplicata **sem aceite**, desde que **protestada**, acompanhada do **comprovante de entrega** e recebimento da mercadoria, e sem recusa formal do sacado.
- **Duplicata escritural** (Lei 13.775/2018): emitida por lançamento em sistema eletrônico de escrituração.

## Prescrição e ações de cobrança

- **Letra de câmbio e nota promissória (art. 70 da LUG):** **3 anos** do vencimento contra o devedor principal e seus avalistas; **1 ano** do protesto contra endossantes e seus avalistas; **6 meses** do pagamento para o regresso entre coobrigados.
- **Cheque (art. 59 da Lei 7.357/1985):** **6 meses** contados do fim do prazo de apresentação, contra emitente, endossantes e avalistas; **6 meses** para o regresso, contados do pagamento ou da demanda.
- **Duplicata (art. 18 da Lei 5.474/1968):** **3 anos** do vencimento contra o sacado e seus avalistas; **1 ano** do protesto contra endossantes e seus avalistas; **1 ano** do pagamento para o regresso.

Perdida a força executiva (prescrição da ação cambial):
- **Cheque:** cabe **ação de enriquecimento sem causa** em até **2 anos** após a prescrição da execução (art. 61 da Lei do Cheque) e **ação monitória** em **5 anos**, contados do dia seguinte à data de emissão (**Súmula 503 do STJ**), sem necessidade de mencionar o negócio que originou o cheque (**Súmula 531 do STJ**).
- **Nota promissória:** ação monitória em **5 anos**, contados do dia seguinte ao vencimento (**Súmula 504 do STJ**).

## Esquema de revisão

- Princípios: cartularidade, literalidade e autonomia (abstração + inoponibilidade das exceções pessoais).
- CC é supletivo; lei especial prevalece (art. 903).
- Cheque: não tem aceite; à vista; apresentação em 30 ou 60 dias; execução em 6 meses após o prazo de apresentação.
- Duplicata: causal; aceite obrigatório; sem aceite, executa com protesto + comprovante de entrega.
- Endosso transfere e garante (títulos típicos); endosso parcial é nulo.
- Aval: autônomo, sem benefício de ordem; parcial é válido nos títulos típicos.
- Protesto: necessário contra coobrigados, facultativo contra o devedor principal.$md$,
$md$Código Civil: arts. 887 a 926 (títulos de crédito); art. 903 (aplicação supletiva); art. 1.647, III (outorga conjugal); art. 202, III (protesto interrompe a prescrição).
Decreto 57.663/1966 (Lei Uniforme de Genebra — letra de câmbio e nota promissória): arts. 7º, 12, 15, 17, 20, 30, 32 e 70.
Lei 7.357/1985 (Cheque): arts. 6º, 13, 21, 29, 32, 33, 35, 36, 59 e 61.
Lei 5.474/1968 (Duplicata): arts. 7º, 8º, 15 e 18. Lei 13.775/2018 (duplicata escritural).
Lei 9.492/1997 (Protesto). Lei 8.021/1990.
Código Penal, art. 172 (duplicata simulada).
Súmulas 258, 370, 503, 504 e 531 do STJ.$md$,
$md$[
 {
  "pergunta": "Recebi uma nota promissória por endosso e o emitente diz que não vai pagar porque o produto que comprou veio com defeito. Ele pode fazer isso?",
  "resposta": "Não, se você é terceiro de boa-fé. Pelo princípio da autonomia e pela inoponibilidade das exceções pessoais (art. 17 da LUG), o emitente não pode opor a você as defesas que tinha contra o credor originário, como o defeito do produto. Ele deve pagar e, depois, buscar o ressarcimento contra quem lhe vendeu o produto. A situação seria diferente se você soubesse do problema ao receber o título (má-fé)."
 },
 {
  "pergunta": "O aval precisa da autorização do cônjuge?",
  "resposta": "O art. 1.647, III, do CC exige autorização do cônjuge para prestar aval, salvo no regime de separação absoluta. Mas o STJ entende que essa regra só se aplica aos títulos de crédito atípicos, regidos pelo Código Civil. Nos títulos típicos, regidos por lei especial (nota promissória, letra de câmbio, cheque, duplicata), o aval dado sem outorga conjugal é válido, para preservar a segurança na circulação do crédito."
 },
 {
  "pergunta": "Posso depositar um cheque pré-datado antes da data combinada?",
  "resposta": "O banco deve pagar, porque o cheque é ordem de pagamento à vista e a data futura é considerada não escrita perante o sacado (art. 32 da Lei 7.357/1985). Porém, a apresentação antes da data combinada é quebra do acordo com o emitente e gera dano moral (Súmula 370 do STJ). Ou seja, o cheque é pago, mas quem depositou antes pode ser condenado a indenizar."
 },
 {
  "pergunta": "Qual o prazo para cobrar um cheque sem fundos?",
  "resposta": "A execução prescreve em 6 meses contados do fim do prazo de apresentação, que é de 30 dias (mesma praça) ou 60 dias (praças diferentes) da emissão (arts. 33 e 59 da Lei do Cheque). Depois disso, cabe ação de enriquecimento sem causa em até 2 anos (art. 61) e ação monitória em até 5 anos, contados do dia seguinte à data de emissão (Súmula 503 do STJ)."
 },
 {
  "pergunta": "É possível executar uma duplicata que não foi aceita?",
  "resposta": "Sim, desde que a duplicata tenha sido protestada, esteja acompanhada de documento que comprove a entrega e o recebimento da mercadoria ou a prestação do serviço, e o sacado não tenha recusado o aceite com base nos motivos legais (art. 15, II, da Lei 5.474/1968). A duplicata aceita pode ser executada mesmo sem protesto contra o sacado."
 }
]$md$::jsonb,
$md$**Pegadinha 1:** "O aval parcial é vedado em qualquer título de crédito." **Errado!** O CC proíbe, mas a **LUG** e a **Lei do Cheque** permitem. Nos títulos típicos, **lei especial prevalece**.

**Pegadinha 2:** "O cheque admite aceite pelo banco sacado." **Falso:** o cheque **não admite aceite** (art. 6º da Lei 7.357/1985).

**Pegadinha 3:** "O endossante nunca responde pelo pagamento." Depende: nos títulos **típicos** (LUG, Lei do Cheque), o endossante é **garantidor**; só no regime do **CC** ele não responde, salvo cláusula.

**Macete das prescrições:** letra e promissória **3 anos / 1 ano / 6 meses**; cheque **6 meses** após a apresentação; monitória de cheque e promissória **5 anos**.$md$),

($md$b1000000-0000-4000-8000-000000000019$md$, $md$a1000000-0000-4000-8000-000000000010$md$, $md$Limitações Constitucionais ao Poder de Tributar$md$, $md$Legalidade, isonomia, irretroatividade, anterioridade anual e nonagesimal e suas exceções, vedação ao confisco, imunidades genéricas e a reforma tributária (EC 132/2023)$md$,
$md$## O que são as limitações ao poder de tributar

A Constituição não cria tributos: ela **atribui competência** aos entes federativos (União, Estados, DF e Municípios) para instituí-los. Ao mesmo tempo, impõe **limites** a essa competência, que protegem o contribuinte contra abusos. Essas limitações estão principalmente nos **arts. 150 a 152 da CF** e se dividem em:

- **Princípios tributários:** legalidade, isonomia, irretroatividade, anterioridade, vedação ao confisco, liberdade de tráfego, entre outros.
- **Imunidades:** normas constitucionais que **retiram a competência** para tributar determinadas pessoas, bens ou situações.

Para o STF, as limitações ao poder de tributar são **garantias individuais do contribuinte** e, por isso, **cláusulas pétreas** (art. 60, §4º, IV). Foi com esse fundamento que o STF declarou inconstitucional a cobrança do IPMF no mesmo exercício de sua criação (ADI 939).

## 1. Legalidade tributária (art. 150, I)

É vedado **exigir ou aumentar tributo sem lei que o estabeleça**. Em regra, basta **lei ordinária**; exige-se **lei complementar** para empréstimos compulsórios, impostos residuais, contribuições residuais da seguridade e imposto sobre grandes fortunas.

A **medida provisória** pode instituir ou majorar impostos, mas, salvo exceções, só produz efeitos no exercício seguinte se convertida em lei até o último dia do exercício em que foi editada (art. 62, §2º). MP **não** pode tratar de matéria reservada a lei complementar.

### Exceções e mitigações à legalidade
- **Alteração de alíquotas por ato do Executivo**, atendidas as condições e os limites da lei: **II, IE, IPI e IOF** (art. 153, §1º).
- **CIDE-combustíveis:** alíquotas podem ser **reduzidas e restabelecidas** por ato do Executivo (art. 177, §4º, I, b).
- **ICMS monofásico sobre combustíveis:** alíquotas definidas por **convênio** dos Estados (art. 155, §4º, IV).
- **Atualização monetária da base de cálculo** não é majoração e pode ser feita por decreto (art. 97, §2º, do CTN). Mas a atualização do IPTU acima do índice oficial de correção exige lei (**Súmula 160 do STJ**). A EC 132/2023 passou a permitir que o Poder Executivo municipal atualize a base de cálculo do IPTU conforme critérios fixados em lei municipal (art. 156, §1º).
- **Prazo de pagamento** pode ser fixado por norma infralegal, pois não é elemento essencial do tributo (o tema também aparece na **Súmula Vinculante 50**, quanto à anterioridade).

## 2. Isonomia (art. 150, II)

É vedado instituir tratamento desigual entre contribuintes que se encontrem em **situação equivalente**, proibida qualquer distinção em razão de **ocupação profissional ou função** exercida, independentemente da denominação dos rendimentos. Decorre daí o **princípio da capacidade contributiva** (art. 145, §1º): sempre que possível, os impostos terão caráter pessoal e serão graduados segundo a capacidade econômica do contribuinte.

**Pecunia non olet:** o tributo incide sobre o fato gerador independentemente da licitude da atividade que gerou a riqueza (art. 118 do CTN). Ex.: renda do tráfico também é tributável pelo IR.

## 3. Irretroatividade (art. 150, III, a)

É vedado cobrar tributos em relação a **fatos geradores ocorridos antes do início da vigência** da lei que os houver instituído ou aumentado.

O **CTN** admite retroatividade apenas em favor do contribuinte e em situações específicas (art. 106):
- lei **expressamente interpretativa**, excluída a aplicação de penalidade;
- ato não definitivamente julgado, quando a lei nova deixar de defini-lo como infração ou lhe cominar **penalidade menos severa** (*retroatividade benigna* das multas).

## 4. Anterioridade (art. 150, III, b e c)

Garante ao contribuinte **segurança e não surpresa**: ele precisa de tempo para se planejar antes de pagar um tributo novo ou majorado.

- **Anterioridade anual (do exercício):** é vedado cobrar tributos no **mesmo exercício financeiro** (ano civil) em que foi publicada a lei que os instituiu ou aumentou (alínea b).
- **Anterioridade nonagesimal (noventena):** é vedado cobrar antes de decorridos **90 dias** da publicação da lei (alínea c, incluída pela EC 42/2003).

As duas regras se aplicam **cumulativamente**: vale o prazo **mais longo**. Uma lei publicada em 15 de dezembro que aumenta o IPTU só produz efeitos 90 dias depois, em março do ano seguinte, e não em 1º de janeiro.

### Exceções à anterioridade anual (podem ser cobrados no mesmo exercício)
- **II, IE, IPI e IOF**;
- **Empréstimo compulsório** para despesas extraordinárias de **calamidade pública ou guerra** externa (art. 148, I);
- **Imposto extraordinário de guerra** (art. 154, II);
- **Restabelecimento** das alíquotas da **CIDE-combustíveis** e do **ICMS monofásico** sobre combustíveis;
- **Contribuições para a seguridade social** (art. 195, §6º), que se sujeitam apenas à noventena.

### Exceções à noventena (podem ser cobrados antes de 90 dias)
- **II, IE, IR e IOF**;
- **Empréstimo compulsório** de calamidade ou guerra;
- **Imposto extraordinário de guerra**;
- **Fixação da base de cálculo do IPTU e do IPVA**.

### Combinando as listas
- **Exceção às duas:** II, IE, IOF, empréstimo compulsório de guerra ou calamidade e imposto extraordinário de guerra (cobrança imediata).
- **IPI:** exceção só à **anual** (observa a noventena).
- **IR:** exceção só à **noventena** (observa a anual): lei publicada em 31 de dezembro pode valer em 1º de janeiro.
- **Base de cálculo de IPTU e IPVA:** exceção só à **noventena**.

### Jurisprudência
- Norma que **altera o prazo de recolhimento** do tributo **não** se sujeita à anterioridade (**SV 50**).
- A **revogação de benefício fiscal** que resulte em aumento indireto do tributo **deve observar** a anterioridade (STF).

## 5. Vedação ao confisco (art. 150, IV)

É vedado utilizar tributo **com efeito de confisco**, ou seja, de forma que absorva parcela desarrazoada do patrimônio ou da renda do contribuinte. O STF aplica a vedação também às **multas tributárias**, considerando confiscatórias, em regra, multas punitivas superiores a **100%** do valor do tributo. A análise considera a **carga tributária total** e é feita caso a caso.

## 6. Liberdade de tráfego (art. 150, V)

É vedado estabelecer limitações ao tráfego de pessoas ou bens por meio de tributos **interestaduais ou intermunicipais**, ressalvada a cobrança de **pedágio** pela utilização de vias conservadas pelo Poder Público. Não impede a cobrança do ICMS interestadual.

## Outras limitações (arts. 151 e 152)

- **Uniformidade geográfica:** a União não pode instituir tributo que não seja uniforme em todo o território nacional, admitidos incentivos fiscais para o desenvolvimento regional (art. 151, I).
- **Vedação às isenções heterônomas:** a União não pode conceder isenção de tributos estaduais e municipais (art. 151, III). O STF admite isenções previstas em **tratados internacionais**, pois a União atua como República Federativa do Brasil.
- **Não discriminação pela procedência ou destino** dos bens e serviços (art. 152).

## Imunidades tributárias (art. 150, VI)

**Imunidade** é uma limitação constitucional que **exclui a competência** tributária. Não confunda:
- **Imunidade:** prevista na **Constituição**; o ente nem sequer tem competência.
- **Isenção:** prevista em **lei**; o ente tem competência e o fato gerador ocorre, mas a lei **exclui o crédito tributário** (art. 175 do CTN).
- **Não incidência:** o fato simplesmente não se enquadra na hipótese de incidência.
- **Alíquota zero:** o tributo incide, mas o valor é nulo.

As imunidades do art. 150, VI, alcançam apenas **impostos**, não taxas nem contribuições de melhoria. Com a reforma tributária, o **IBS** e a **CBS** passaram a observar expressamente essas mesmas imunidades (art. 149-B, parágrafo único).

### a) Imunidade recíproca
União, Estados, DF e Municípios não podem instituir impostos sobre **patrimônio, renda ou serviços uns dos outros**. É extensiva às **autarquias** e **fundações** instituídas e mantidas pelo Poder Público e, desde a EC 132/2023, à **empresa pública prestadora de serviço postal**, quanto ao patrimônio, à renda e aos serviços vinculados às suas finalidades essenciais (§2º).
- O STF também a estende a **empresas estatais prestadoras de serviço público** em regime de **monopólio** ou sem intuito lucrativo e sem concorrência (Correios, Infraero, empresas de saneamento sem fins lucrativos).
- **Não** alcança a exploração de atividade econômica em que haja contraprestação ou pagamento de preços ou tarifas pelo usuário (§3º), nem exonera o **promitente comprador** da obrigação de pagar imposto relativo ao bem imóvel.

### b) Entidades religiosas e templos de qualquer culto
Desde a **EC 132/2023**, a alínea passou a abranger **"entidades religiosas e templos de qualquer culto, inclusive suas organizações assistenciais e beneficentes"**. A imunidade compreende o **patrimônio, a renda e os serviços** relacionados às **finalidades essenciais** (§4º). O STF já reconhecia que alcança imóveis da entidade alugados a terceiros, desde que a renda seja aplicada nas finalidades essenciais, e os cemitérios que funcionam como extensão de entidades religiosas.

### c) Partidos, sindicatos e entidades de educação e assistência
Patrimônio, renda ou serviços dos **partidos políticos**, inclusive suas fundações, das **entidades sindicais dos trabalhadores**, das **instituições de educação** e de **assistência social**, **sem fins lucrativos**, atendidos os requisitos da lei.
- **Sindicatos patronais** não estão abrangidos.
- Os requisitos são os do **art. 14 do CTN** (lei complementar): não distribuir patrimônio ou renda, aplicar integralmente no país os recursos na manutenção dos objetivos institucionais e manter escrituração regular. O STF fixou que os **requisitos** da imunidade devem estar em **lei complementar**, e os aspectos procedimentais podem ser definidos em lei ordinária.
- Imóvel alugado a terceiros permanece imune ao IPTU se os aluguéis forem aplicados nas finalidades da entidade (**SV 52**).

### d) Livros, jornais, periódicos e o papel destinado à sua impressão
É imunidade **objetiva**: alcança o **produto**, não a empresa (a editora paga IR normalmente).
- Alcança o **livro eletrônico** e os **suportes exclusivamente utilizados** para fixá-lo, como os leitores de livros digitais (**SV 57**).
- Alcança filmes e papéis fotográficos necessários à publicação de jornais e periódicos (Súmula 657 do STF).
- Álbuns de figurinhas também são imunes (STF).

### e) Fonogramas e videofonogramas musicais produzidos no Brasil
Contendo obras musicais ou literomusicais de autores brasileiros ou interpretadas por artistas brasileiros, bem como seus suportes materiais, **salvo na etapa de replicação industrial** de mídias ópticas de leitura a laser (EC 75/2013).

## Reforma tributária (EC 132/2023): visão geral

- Cria o **IBS** (Imposto sobre Bens e Serviços, de competência compartilhada entre Estados, DF e Municípios) e a **CBS** (Contribuição sobre Bens e Serviços, da União), que substituirão gradualmente ICMS, ISS, PIS e Cofins.
- Cria o **Imposto Seletivo**, de competência da União, sobre bens e serviços prejudiciais à saúde ou ao meio ambiente.
- Prevê uma longa **transição**, com convivência entre os sistemas antigo e novo. Para a prova, verifique o edital: a maioria das questões ainda cobra o sistema atual, com as alterações pontuais da EC 132.

## Esquema de revisão

- Limitações ao poder de tributar são cláusulas pétreas (ADI 939).
- Exceções à legalidade (alíquotas por ato do Executivo): II, IE, IPI, IOF, CIDE-combustíveis e ICMS-combustíveis.
- Anterioridade anual + noventena: vale o prazo mais longo.
- IPI: só noventena. IR: só anual. II, IE, IOF: nenhuma.
- SV 50: prazo de recolhimento não observa anterioridade.
- Imunidades do art. 150, VI: só impostos; recíproca, templos, partidos e entidades, livros e fonogramas.
- Imunidade = Constituição (sem competência); isenção = lei (exclusão do crédito).$md$,
$md$CF/88:
art. 60, §4º, IV; art. 62, §2º (medida provisória e impostos);
art. 145, §1º (capacidade contributiva);
art. 148 (empréstimo compulsório); art. 149-B, parágrafo único (IBS e CBS observam as imunidades);
art. 150, I a VI e §§1º a 4º (limitações e imunidades); arts. 151 e 152;
art. 153, §1º; art. 154, II; art. 155, §4º, IV; art. 156, §1º; art. 177, §4º, I, b; art. 195, §6º.
EC 42/2003 (noventena). EC 75/2013 (fonogramas). EC 132/2023 (reforma tributária).
CTN: arts. 9º e 14 (imunidades e requisitos); art. 97, §2º; art. 106 (retroatividade); art. 118 (pecunia non olet).
Súmulas Vinculantes 50, 52 e 57. Súmula 657 do STF. Súmula 160 do STJ.
STF: ADI 939 (limitações como cláusulas pétreas).$md$,
$md$[
 {
  "pergunta": "Uma lei que aumenta o IPTU publicada em 20 de dezembro vale a partir de quando?",
  "resposta": "A alíquota do IPTU observa a anterioridade anual e a noventena, aplicadas cumulativamente. Pela anual, só poderia valer em 1º de janeiro; pela noventena, só 90 dias após a publicação. Prevalece o prazo mais longo: a cobrança majorada só é possível a partir de março do ano seguinte. Atenção: se a lei alterar apenas a base de cálculo do IPTU, ela é exceção à noventena e vale em 1º de janeiro."
 },
 {
  "pergunta": "Imunidade e isenção são a mesma coisa?",
  "resposta": "Não. A imunidade está na Constituição e retira do ente a própria competência para tributar: o tributo nem pode ser criado sobre aquela situação. A isenção está em lei do próprio ente competente: a competência existe e o fato gerador ocorre, mas a lei dispensa o pagamento, excluindo o crédito tributário (art. 175 do CTN). A isenção pode ser revogada por lei; a imunidade, não."
 },
 {
  "pergunta": "A igreja paga IPTU sobre um imóvel que aluga para uma loja?",
  "resposta": "Em regra, não, desde que a renda dos aluguéis seja aplicada nas finalidades essenciais da entidade religiosa. A imunidade do art. 150, VI, b, abrange patrimônio, renda e serviços relacionados às finalidades essenciais (§4º), e o STF aplica o mesmo raciocínio que levou à Súmula Vinculante 52 para as entidades da alínea c. Desde a EC 132/2023, o texto menciona expressamente as entidades religiosas e suas organizações assistenciais e beneficentes."
 },
 {
  "pergunta": "A imunidade dos livros alcança o leitor de livros digitais?",
  "resposta": "Sim. Pela Súmula Vinculante 57, a imunidade do art. 150, VI, d, aplica-se à importação e comercialização do livro eletrônico e dos suportes exclusivamente utilizados para fixá-lo, como os leitores de livros eletrônicos, ainda que tenham funcionalidades acessórias. Já tablets e celulares, que têm múltiplas funções, não estão abrangidos."
 },
 {
  "pergunta": "Quais tributos podem ter as alíquotas alteradas por decreto?",
  "resposta": "O II, o IE, o IPI e o IOF, atendidas as condições e os limites da lei (art. 153, §1º, da CF). Também podem ser reduzidas e restabelecidas por ato do Executivo as alíquotas da CIDE-combustíveis (art. 177, §4º, I, b), e as do ICMS monofásico sobre combustíveis são definidas por convênio dos Estados. Nos demais casos, alterar alíquota exige lei."
 }
]$md$::jsonb,
$md$**Pegadinha 1:** "O IPI é exceção à anterioridade anual e à nonagesimal." **Errado!** O IPI é exceção só à **anual**: deve respeitar os **90 dias**. Já o **IR** é exceção só à **noventena**.

**Pegadinha 2:** "As imunidades do art. 150, VI, alcançam taxas e contribuições." **Falso:** alcançam apenas **impostos** (com extensão expressa ao IBS e à CBS).

**Pegadinha 3:** "A imunidade dos livros alcança a editora, que fica isenta de IR." **Errado:** é imunidade **objetiva**; alcança o produto, não a renda da empresa.

**Macete:** cobrança **imediata** (exceção às duas anterioridades): **II, IE, IOF, EC de guerra/calamidade e IEG**. "Importação, Exportação e Operações Financeiras não esperam nada."$md$),

($md$b1000000-0000-4000-8000-000000000020$md$, $md$a1000000-0000-4000-8000-000000000010$md$, $md$Crédito Tributário: Suspensão, Extinção, Exclusão, Decadência e Prescrição$md$, $md$Obrigação principal e acessória, lançamento e suas modalidades, causas de suspensão, extinção e exclusão do crédito, decadência e prescrição tributárias$md$,
$md$## Da obrigação ao crédito tributário

O fenômeno tributário segue uma sequência lógica:

1. **Hipótese de incidência:** a descrição abstrata na lei (ex.: "ser proprietário de imóvel urbano").
2. **Fato gerador:** a ocorrência concreta da situação descrita (art. 114 do CTN).
3. **Obrigação tributária:** surge com o fato gerador; é o vínculo entre o sujeito ativo e o passivo.
4. **Lançamento:** procedimento que **constitui o crédito tributário**, tornando-o líquido, certo e exigível.
5. **Crédito tributário:** o direito do Fisco de exigir o pagamento.

### Obrigação principal e acessória (art. 113)
- **Principal:** tem por objeto o **pagamento** de tributo ou penalidade pecuniária. Surge com o fato gerador e se extingue com o crédito.
- **Acessória:** tem por objeto **prestações positivas ou negativas** no interesse da arrecadação ou fiscalização (emitir nota fiscal, entregar declarações, escriturar livros). Pode existir sem a principal (ex.: entidade imune deve manter escrituração).
- A obrigação acessória, pelo simples fato de sua inobservância, **converte-se em principal** relativamente à **penalidade pecuniária** (§3º). Atenção: **multa não é tributo** (o tributo não constitui sanção de ato ilícito, art. 3º), mas integra a obrigação principal.

### Sujeito passivo (art. 121)
- **Contribuinte:** tem relação **pessoal e direta** com o fato gerador.
- **Responsável:** sem ser contribuinte, sua obrigação decorre de **disposição expressa de lei** (ex.: sucessores, terceiros, substituto tributário).

## Lançamento (art. 142)

Compete **privativamente à autoridade administrativa** constituir o crédito tributário pelo lançamento, procedimento tendente a verificar a ocorrência do fato gerador, determinar a matéria tributável, calcular o montante do tributo devido, identificar o sujeito passivo e, sendo o caso, propor a aplicação da penalidade. A atividade é **vinculada e obrigatória**, sob pena de responsabilidade funcional.

O lançamento rege-se pela **lei vigente na data do fato gerador**, ainda que posteriormente modificada ou revogada (art. 144). Por isso tem natureza **declaratória** da obrigação e **constitutiva** do crédito.

### Modalidades
1. **De ofício (direto, art. 149):** feito pela autoridade **sem participação** do sujeito passivo. Ex.: **IPTU** e **IPVA**. Também é usado para revisar lançamentos e aplicar multas.
2. **Por declaração (misto, art. 147):** o sujeito passivo **presta informações** e a autoridade calcula e lança. Ex.: ITBI e ITCMD, em alguns entes.
3. **Por homologação (autolançamento, art. 150):** o sujeito passivo **antecipa o pagamento** sem prévio exame da autoridade, que depois **homologa** a atividade. Ex.: **IR, IPI, ICMS, PIS e Cofins**. A maioria dos tributos hoje é assim.

**Súmula 436 do STJ:** a entrega de declaração pelo contribuinte reconhecendo débito fiscal **constitui o crédito tributário**, dispensada qualquer outra providência do Fisco. Se declarou e não pagou, o Fisco pode inscrever diretamente em dívida ativa.

## Suspensão da exigibilidade (art. 151)

Suspende a **exigibilidade** do crédito: o Fisco não pode cobrá-lo enquanto durar a causa, e o contribuinte tem direito à **certidão positiva com efeitos de negativa** (art. 206). A suspensão **não dispensa** o cumprimento das obrigações acessórias (parágrafo único).

Causas (macete **MODERECOPA**):
1. **MO**ratória;
2. **DE**pósito do montante **integral** (em dinheiro, **Súmula 112 do STJ**);
3. **RE**clamações e **RE**cursos administrativos;
4. **CO**ncessão de medida liminar em **mandado de segurança**;
5. **CO**ncessão de liminar ou tutela antecipada em **outras ações judiciais**;
6. **PA**rcelamento.

Detalhes importantes:
- A simples propositura de ação judicial **não** suspende a exigibilidade; é preciso **liminar, tutela ou depósito integral**.
- O depósito é **direito do contribuinte** e independe de autorização judicial.
- O **parcelamento** é espécie de moratória e não exclui juros e multas, salvo disposição de lei em contrário (art. 155-A).

## Extinção do crédito tributário (art. 156)

O rol do art. 156 inclui:
1. **pagamento**;
2. **compensação** (art. 170; é vedada antes do trânsito em julgado da decisão judicial que reconhece o crédito, art. 170-A);
3. **transação** (art. 171; concessões mútuas);
4. **remissão** (art. 172; perdão da dívida, por lei);
5. **prescrição e decadência**;
6. **conversão de depósito em renda**;
7. **pagamento antecipado e a homologação** do lançamento (art. 150, §§1º e 4º);
8. **consignação em pagamento** (art. 164), julgada procedente;
9. **decisão administrativa irreformável**, que não mais possa ser objeto de ação anulatória;
10. **decisão judicial passada em julgado**;
11. **dação em pagamento em bens imóveis**, na forma e condições da lei (incluída pela LC 104/2001).

## Exclusão do crédito tributário (art. 175)

Impede a constituição do crédito, embora o fato gerador tenha ocorrido. São só duas hipóteses:
- **Isenção** (arts. 176 a 179): dispensa legal do pagamento do **tributo**. Decorre sempre de **lei**. A isenção concedida por **prazo certo e sob condição onerosa** não pode ser livremente revogada (art. 178; Súmula 544 do STF).
- **Anistia** (arts. 180 a 182): perdão das **infrações** (penalidades), cometidas **antes** da lei que a concede. Não se aplica a atos qualificados como crimes ou contravenções, nem aos praticados com dolo, fraude ou simulação.

A exclusão **não dispensa** as obrigações acessórias (art. 175, parágrafo único).

Macete: **isenção** perdoa o **tributo** (para frente); **anistia** perdoa a **multa** (para trás). **Remissão** perdoa a dívida já constituída (extinção).

## Decadência (art. 173 e art. 150, §4º)

É a perda do **direito de constituir o crédito** (de lançar), pelo decurso de **5 anos**.

### Regra geral (art. 173, I)
O prazo conta a partir do **primeiro dia do exercício seguinte** àquele em que o lançamento poderia ter sido efetuado. Ex.: fato gerador em março de 2020; o prazo começa em 1º de janeiro de 2021 e termina em 31 de dezembro de 2025.

### Tributos sujeitos a lançamento por homologação (art. 150, §4º)
Se a lei não fixar outro prazo, ele é de **5 anos contados do fato gerador**. Expirado esse prazo sem manifestação da Fazenda, considera-se **homologado tacitamente** o lançamento e definitivamente extinto o crédito, **salvo** se comprovada a ocorrência de **dolo, fraude ou simulação**.

**Súmula 555 do STJ:** quando **não houver declaração** do débito, o prazo decadencial conta-se exclusivamente na forma do **art. 173, I**, nos casos em que a legislação atribui ao sujeito passivo o dever de antecipar o pagamento sem prévio exame da autoridade. Em síntese:
- **houve pagamento parcial** (sem dolo, fraude ou simulação) → art. 150, §4º (5 anos do fato gerador);
- **não houve pagamento nem declaração**, ou houve dolo, fraude ou simulação → art. 173, I (5 anos do primeiro dia do exercício seguinte);
- **houve declaração** sem pagamento → não há decadência a discutir, pois o crédito já está constituído (Súmula 436); corre a **prescrição**.

### Anulação por vício formal (art. 173, II)
O prazo de 5 anos conta da data em que se tornar definitiva a decisão que houver **anulado, por vício formal**, o lançamento anteriormente efetuado. É hipótese em que a decadência é **reaberta**.

## Prescrição (art. 174)

É a perda do **direito de cobrar** judicialmente o crédito já constituído. A ação para a cobrança do crédito tributário prescreve em **5 anos**, contados da data da sua **constituição definitiva** (após o fim do processo administrativo ou, nos casos da Súmula 436, do vencimento ou da entrega da declaração, o que ocorrer por último).

### Causas de interrupção
1. **despacho do juiz que ordenar a citação** em execução fiscal (redação da LC 118/2005);
2. **protesto judicial ou extrajudicial** (o protesto extrajudicial, por exemplo da CDA em cartório, foi incluído pela **LC 208/2024**);
3. qualquer **ato judicial que constitua em mora** o devedor;
4. qualquer **ato inequívoco, ainda que extrajudicial**, que importe em **reconhecimento do débito** pelo devedor (ex.: pedido de parcelamento).

### Prescrição intercorrente (art. 40 da Lei 6.830/1980)
Não localizado o devedor ou bens penhoráveis, o juiz **suspende** a execução por **1 ano**; depois, arquiva os autos. Se o processo ficar parado por **5 anos** a partir do arquivamento, o juiz, depois de ouvir a Fazenda, pode reconhecer a prescrição intercorrente **de ofício** (**Súmula 314 do STJ**: em execução fiscal, não localizados bens penhoráveis, suspende-se o processo por um ano, findo o qual se inicia o prazo da prescrição quinquenal intercorrente).

## Diferenças em relação ao Direito Civil

- No Tributário, prescrição e decadência **extinguem o próprio crédito** (art. 156, V). Por isso, quem **paga tributo prescrito tem direito à restituição**, ao contrário do que ocorre no Civil (art. 882 do CC).
- As normas gerais sobre prescrição e decadência tributárias são reservadas à **lei complementar** (art. 146, III, b, da CF). Por isso o STF declarou inconstitucionais os arts. 45 e 46 da Lei 8.212/1991, que fixavam prazo de 10 anos para as contribuições previdenciárias (**Súmula Vinculante 8**).
- O juiz pode reconhecer a prescrição tributária **de ofício**.

## Esquema de revisão

- Lançamento: privativo, vinculado e obrigatório; lei do fato gerador (art. 144).
- Modalidades: de ofício (IPTU, IPVA), declaração, homologação (IR, ICMS).
- Suspensão: **MODERECOPA**; extinção: art. 156 (11 incisos); exclusão: isenção e anistia.
- Decadência: 5 anos; art. 173, I (primeiro dia do exercício seguinte) ou art. 150, §4º (fato gerador, se houve pagamento).
- Prescrição: 5 anos da constituição definitiva; interrompe com despacho de citação, protesto judicial ou extrajudicial, ato que constitua em mora e reconhecimento do débito.
- SV 8: prazos só por lei complementar.$md$,
$md$CTN (Lei 5.172/1966):
arts. 3º, 113 a 121 (obrigação tributária e sujeito passivo);
arts. 142 a 150 (lançamento e modalidades);
art. 151 (suspensão); art. 155-A (parcelamento);
arts. 156 a 174 (extinção; decadência no art. 173; prescrição no art. 174 — protesto extrajudicial incluído pela LC 208/2024);
art. 170-A (compensação após o trânsito em julgado);
arts. 175 a 182 (exclusão: isenção e anistia); art. 206 (certidão positiva com efeitos de negativa).
CF/88, art. 146, III, b (lei complementar para prescrição e decadência).
Lei 6.830/1980 (Execução Fiscal), art. 40.
LC 104/2001, LC 118/2005 e LC 208/2024.
Súmula Vinculante 8. Súmula 544 do STF. Súmulas 112, 314, 436 e 555 do STJ.$md$,
$md$[
 {
  "pergunta": "Ajuizar ação contra o Fisco suspende a cobrança do tributo?",
  "resposta": "Não, por si só. A exigibilidade só fica suspensa se houver uma das causas do art. 151 do CTN: depósito do montante integral em dinheiro, liminar em mandado de segurança, liminar ou tutela em outra ação, recurso administrativo, moratória ou parcelamento. Sem isso, o Fisco pode inscrever em dívida ativa e ajuizar a execução fiscal."
 },
 {
  "pergunta": "Qual a diferença entre isenção, anistia e remissão?",
  "resposta": "A isenção dispensa o pagamento do tributo e exclui o crédito antes de ele ser constituído, valendo em regra para o futuro. A anistia perdoa as infrações e as multas cometidas antes da lei que a concede, também como causa de exclusão do crédito. A remissão é o perdão de uma dívida já constituída (tributo ou multa) e é causa de extinção do crédito (art. 156, IV, do CTN)."
 },
 {
  "pergunta": "Paguei um tributo que já estava prescrito. Posso pedir o dinheiro de volta?",
  "resposta": "Sim. Diferentemente do Direito Civil, no Direito Tributário a prescrição extingue o próprio crédito (art. 156, V, do CTN). O pagamento de crédito extinto é pagamento indevido, que dá direito à restituição (art. 165 do CTN). No Direito Civil, ao contrário, quem paga dívida prescrita não pode repetir o que pagou (art. 882 do CC)."
 },
 {
  "pergunta": "Quando começa o prazo de decadência do ICMS se a empresa não declarou nem pagou nada?",
  "resposta": "Pela Súmula 555 do STJ, se não houve declaração nem pagamento, o prazo de 5 anos conta-se na forma do art. 173, I, do CTN: a partir do primeiro dia do exercício seguinte àquele em que o lançamento poderia ter sido feito. Se a empresa tivesse pago parte do tributo, sem dolo, fraude ou simulação, o prazo seria de 5 anos contados do fato gerador (art. 150, §4º)."
 },
 {
  "pergunta": "O protesto da CDA em cartório interrompe a prescrição?",
  "resposta": "Sim, desde a LC 208/2024, que alterou o art. 174 do CTN para incluir o protesto judicial ou extrajudicial entre as causas de interrupção da prescrição tributária. Antes, apenas o protesto judicial tinha esse efeito. A regra nova vale para protestos realizados a partir da vigência da lei complementar, em julho de 2024."
 }
]$md$::jsonb,
$md$**Pegadinha 1:** "A propositura de ação anulatória suspende a exigibilidade do crédito." **Errado!** Só suspende com **depósito integral**, **liminar** ou **tutela** (art. 151).

**Pegadinha 2:** "Anistia é causa de extinção do crédito tributário." **Falso:** anistia e isenção são causas de **exclusão** (art. 175). **Remissão** é que extingue.

**Pegadinha 3:** "Como no Direito Civil, quem paga tributo prescrito não pode pedir restituição." **Errado:** no Tributário, a prescrição **extingue o crédito**, e cabe **restituição**.

**Macetes:** suspensão = **MODERECOPA**; exclusão = **isenção e anistia** ("o que **E**xclui é **I**sento e **A**nistiado"); decadência e prescrição = **5 anos**, sempre por **lei complementar** (SV 8).$md$),

($md$b1000000-0000-4000-8000-000000000021$md$, $md$a1000000-0000-4000-8000-000000000011$md$, $md$Advocacia, Inscrição na OAB e Prerrogativas$md$, $md$Atividades privativas, inscrição e estágio, incompatibilidades e impedimentos, direitos e prerrogativas do advogado, sociedade de advogados e advogado empregado$md$,
$md$## A advocacia na Constituição

O **advogado é indispensável à administração da justiça**, sendo inviolável por seus atos e manifestações no exercício da profissão, nos limites da lei (art. 133 da CF). No seu ministério privado, o advogado presta **serviço público** e exerce **função social** (art. 2º, §1º, do Estatuto). Não há **hierarquia nem subordinação** entre advogados, magistrados e membros do Ministério Público, devendo todos tratar-se com consideração e respeito recíprocos (art. 6º).

A **OAB** é serviço público independente, que não mantém vínculo funcional ou hierárquico com a Administração Pública (art. 44). Para o STF, é entidade *sui generis*: **não** se sujeita a concurso público para contratar pessoal nem ao controle do Tribunal de Contas (ADI 3026).

## Atividades privativas da advocacia (art. 1º)

1. a **postulação** a órgão do Poder Judiciário e aos juizados especiais;
2. as atividades de **consultoria, assessoria e direção jurídicas**.

**Exceções à postulação privativa** (capacidade postulatória das próprias partes), reconhecidas pelo STF (ADI 1127) e pela legislação:
- **habeas corpus**, que pode ser impetrado por qualquer pessoa (art. 1º, §1º);
- **Juizados Especiais Cíveis**, nas causas de até **20 salários mínimos** (Lei 9.099/1995, art. 9º); no recurso, o advogado é obrigatório;
- **Justiça do Trabalho**, pelo *jus postulandi* (art. 791 da CLT), salvo ação rescisória, cautelar, mandado de segurança e recursos de competência do TST (Súmula 425 do TST);
- **Juizados Especiais Federais**, nas causas de até 60 salários mínimos.

**Atos constitutivos de pessoas jurídicas:** só podem ser registrados se **visados por advogados** (art. 1º, §2º), sob pena de nulidade. A exigência é **dispensada** para **microempresas e empresas de pequeno porte** (LC 123/2006, art. 9º, §2º).

São **nulos** os atos privativos de advogado praticados por pessoa não inscrita na OAB, sem prejuízo das sanções civis, penais e administrativas (art. 4º). Exercer a profissão sem preencher as condições legais é **contravenção penal** (art. 47 do Decreto-Lei 3.688/1941).

### Mandato e atuação sem procuração (art. 5º)
O advogado postula em juízo ou fora dele **fazendo prova do mandato**. Afirmando **urgência**, pode atuar **sem procuração**, obrigando-se a apresentá-la no prazo de **15 dias**, prorrogável por igual período. A **renúncia** ao mandato obriga o advogado a continuar representando o cliente durante os **10 dias** seguintes à notificação, salvo se for substituído antes (§3º).

## Inscrição como advogado (art. 8º)

Requisitos:
1. **capacidade civil**;
2. **diploma** ou certidão de graduação em Direito, obtido em instituição de ensino oficialmente autorizada e credenciada;
3. **título de eleitor** e **quitação do serviço militar**, se brasileiro;
4. **aprovação em Exame de Ordem** (constitucionalidade reconhecida pelo STF, RE 603.583);
5. **não exercer atividade incompatível** com a advocacia;
6. **idoneidade moral**;
7. prestar **compromisso** perante o Conselho.

**Idoneidade moral:** a inidoneidade é declarada por decisão de, no mínimo, **2/3 dos votos** de todos os membros do Conselho competente, em procedimento com contraditório. **Não atende** ao requisito quem tiver sido condenado por **crime infamante**, salvo **reabilitação judicial** (§§3º e 4º). O Conselho Federal também já editou súmulas considerando inidôneo quem pratica violência contra a mulher, contra crianças e adolescentes, contra idosos, pessoas com deficiência e pessoas LGBTI+.

**Estrangeiro ou brasileiro graduado no exterior:** deve fazer prova do título de graduação **revalidado**, além de atender aos demais requisitos (§2º).

### Inscrição principal e suplementar (art. 10)
- **Principal:** no Conselho Seccional em cujo território o advogado pretende estabelecer seu **domicílio profissional**.
- **Suplementar:** obrigatória quando o advogado passa a exercer **habitualmente** a profissão em outro Estado, considerando-se habitualidade a intervenção judicial que exceder **5 causas por ano** (§2º).
- **Transferência:** em caso de mudança efetiva de domicílio profissional.

### Cancelamento e licenciamento
- **Cancelamento (art. 11):** a pedido; por **exclusão**; por **falecimento**; por passar a exercer, em caráter **definitivo**, atividade **incompatível**; ou por **perder** qualquer dos requisitos de inscrição. Novo pedido de inscrição **não restaura o número** anterior, e, se o cancelamento decorreu de exclusão, exige prova de **reabilitação**.
- **Licenciamento (art. 12):** a pedido, com motivo justificado; por passar a exercer, em caráter **temporário**, atividade **incompatível**; ou por sofrer **doença mental** considerada curável.

### Estagiário (art. 9º e art. 3º, §2º)
O estagiário inscrito pode praticar os atos de advocacia **em conjunto** com advogado e **sob responsabilidade** deste. Sozinho, pode praticar alguns atos previstos no Regulamento Geral (retirar e devolver autos em cartório, obter certidões, assinar petições de juntada de documentos). O estágio dura **2 anos** e pode ser realizado nos **últimos anos** do curso jurídico. Praticar ato excedente da sua habilitação é infração disciplinar (art. 34, XXIX).

## Incompatibilidades e impedimentos

- **Incompatibilidade:** **proibição total** de advogar, inclusive em causa própria (art. 28).
- **Impedimento:** **proibição parcial** (art. 30).

### Incompatibilidades (art. 28)
A advocacia é incompatível, mesmo em causa própria, com as atividades de:
1. **Chefe do Poder Executivo** e membros da **Mesa do Poder Legislativo** e seus substitutos legais;
2. membros do **Poder Judiciário**, do **Ministério Público**, dos **Tribunais e Conselhos de Contas**, dos juizados especiais, da justiça de paz, juízes classistas e todos os que exerçam função de julgamento em órgãos de deliberação coletiva da administração pública direta e indireta (o Estatuto ressalva os membros da OAB e dos tribunais eleitorais na representação dos advogados);
3. ocupantes de **cargos ou funções de direção** em órgãos da Administração Pública direta ou indireta;
4. ocupantes de cargos ou funções vinculados **direta ou indiretamente a qualquer órgão do Poder Judiciário** e os que exercem serviços **notariais e de registro**;
5. ocupantes de cargos ou funções vinculados direta ou indiretamente a **atividade policial** de qualquer natureza;
6. **militares** de qualquer natureza, na **ativa**;
7. ocupantes de cargos ou funções que tenham competência de **lançamento, arrecadação ou fiscalização de tributos** e contribuições parafiscais;
8. ocupantes de funções de direção e gerência em **instituições financeiras**, inclusive privadas.

A incompatibilidade permanece mesmo que o ocupante do cargo deixe de exercê-lo temporariamente (§1º). Não se incluem as funções de direção que não detenham poder de decisão relevante sobre interesses de terceiros, a juízo do Conselho competente, bem como a administração acadêmica diretamente relacionada ao magistério jurídico (§2º).

### Impedimentos (art. 30)
São impedidos de exercer a advocacia:
1. os **servidores** da administração direta, indireta e fundacional, **contra a Fazenda Pública que os remunere** ou à qual seja vinculada a entidade empregadora;
2. os **membros do Poder Legislativo**, em seus diferentes níveis, **contra ou a favor** das pessoas jurídicas de direito público, empresas públicas, sociedades de economia mista, fundações públicas, entidades paraestatais ou empresas concessionárias ou permissionárias de serviço público.

**Não** se incluem nas hipóteses do inciso I os **docentes dos cursos jurídicos** (parágrafo único).

Os **Procuradores-Gerais, Advogados-Gerais, Defensores-Gerais** e dirigentes de órgãos jurídicos da Administração Pública são **exclusivamente legitimados** para a advocacia vinculada à função que exerçam, durante o período da investidura (art. 29).

## Direitos e prerrogativas do advogado (art. 7º)

Destaques mais cobrados:
- **exercer, com liberdade,** a profissão em todo o território nacional (I);
- **inviolabilidade** de seu escritório ou local de trabalho, de seus instrumentos de trabalho, de sua correspondência escrita, eletrônica, telefônica e telemática, desde que relativas ao exercício da advocacia (II);
- **comunicar-se com seus clientes**, pessoal e reservadamente, **mesmo sem procuração**, quando estes se acharem presos, detidos ou recolhidos, ainda que considerados **incomunicáveis** (III);
- ter a presença de **representante da OAB** quando preso em **flagrante por motivo ligado ao exercício da advocacia**, para lavratura do auto, sob pena de nulidade; nos demais casos, a **comunicação expressa** à seccional (IV);
- não ser recolhido preso, **antes de sentença transitada em julgado**, senão em **sala de Estado-Maior**, com instalações e comodidades condignas, e, na sua falta, em **prisão domiciliar** (V);
- **ingressar livremente** nas salas de sessões dos tribunais, nas secretarias, cartórios, delegacias e prisões, mesmo fora do horário de expediente, desde que se ache presente qualquer servidor ou empregado (VI);
- **examinar**, em qualquer órgão dos Poderes Judiciário e Legislativo ou da Administração Pública, autos de processos findos ou em andamento, mesmo **sem procuração**, quando não estiverem sujeitos a sigilo (XIII);
- **examinar**, em qualquer instituição responsável por conduzir investigação, mesmo **sem procuração**, autos de flagrante e de investigações de qualquer natureza, findos ou em andamento, ainda que conclusos (XIV);
- **retirar-se** do recinto onde se encontre aguardando pregão para ato judicial, após **30 minutos** do horário designado e ao qual ainda não tenha comparecido a autoridade que deva presidi-lo, mediante comunicação protocolizada em juízo (XX);
- **assistir** a seus clientes investigados durante a apuração de infrações, sob pena de **nulidade absoluta** do interrogatório ou depoimento e dos elementos dele decorrentes, podendo apresentar razões e quesitos (XXI).

### Busca e apreensão em escritório (§6º e seguintes)
Presentes indícios de **autoria e materialidade** da prática de crime **por parte de advogado**, a autoridade judiciária pode decretar a quebra da inviolabilidade, em **decisão motivada**, expedindo mandado de busca e apreensão **específico e pormenorizado**, a ser cumprido na **presença de representante da OAB**. É vedada a utilização dos documentos e objetos pertencentes a **clientes** do advogado investigado, salvo se estes também forem investigados como coautores. A Lei 14.365/2022 detalhou esse procedimento, inclusive com a preservação do sigilo na cadeia de custódia.

### Imunidade profissional (§2º)
O advogado tem imunidade profissional, **não constituindo injúria ou difamação** puníveis qualquer manifestação de sua parte, no exercício de sua atividade, em juízo ou fora dele, **sem prejuízo das sanções disciplinares** perante a OAB pelos excessos que cometer. O **desacato**, que constava do texto original, foi excluído pelo STF (ADI 1127). A **calúnia** também não está coberta.

### Crime de violação de prerrogativas (art. 7º-B)
Violar direito ou prerrogativa de advogado previstos nos incisos **II, III, IV e V** do art. 7º é crime, punido com **detenção de 2 a 4 anos**, e multa (incluído pela Lei 13.869/2019, a Lei de Abuso de Autoridade).

### Desagravo público
O inscrito na OAB ofendido no exercício da profissão ou em razão dela tem direito ao **desagravo público**, promovido pelo Conselho competente, de ofício, a seu pedido ou de qualquer pessoa, **independentemente** da concordância do ofendido (art. 7º, XVII, e §5º; art. 18 do Regulamento Geral).

## Sociedade de advogados (arts. 15 a 17)

- Pode ser **sociedade simples de prestação de serviços de advocacia** (com dois ou mais sócios) ou **sociedade unipessoal de advocacia** (Lei 13.247/2016).
- Adquire personalidade jurídica com o **registro** dos atos constitutivos no **Conselho Seccional da OAB** em cuja base territorial tiver sede. **Não** é registrada na Junta Comercial nem no Cartório.
- Nenhum advogado pode integrar mais de uma sociedade de advogados, constituir mais de uma sociedade unipessoal ou integrar, simultaneamente, uma sociedade de advogados e uma unipessoal, **com sede ou filial na mesma área territorial** do respectivo Conselho Seccional (art. 15, §4º).
- Não são admitidas a registro as sociedades que apresentem **forma ou características de sociedade empresária**, que adotem **denominação de fantasia**, que realizem atividades estranhas à advocacia ou que incluam como sócio ou titular pessoa **não inscrita** como advogado (art. 16). A razão social deve conter o nome de pelo menos um advogado responsável.
- Além da sociedade, o sócio e o titular respondem **subsidiária e ilimitadamente** pelos danos causados aos clientes por ação ou omissão no exercício da advocacia, sem prejuízo da responsabilidade disciplinar (art. 17).

## Advogado empregado (arts. 18 a 21)

- A relação de emprego **não retira** a **isenção técnica** nem reduz a **independência profissional** do advogado (art. 18). Ele não é obrigado a prestar serviços profissionais de interesse pessoal dos empregadores, fora da relação de emprego.
- **Jornada:** desde a **Lei 14.365/2022**, a jornada do advogado empregado, quando prestar serviço para **empresas**, não pode exceder **8 horas contínuas diárias e 40 horas semanais** (art. 20). Antes, a regra era de 4 horas diárias e 20 semanais, salvo acordo ou dedicação exclusiva. O Conselho Federal entende que a expressão "prestar serviço para empresas" não inclui a contratação de advogados por escritórios de advocacia.
- **Horas extras:** adicional não inferior a **100%** sobre o valor da hora normal, mesmo havendo contrato escrito (art. 20, §2º).
- **Horas noturnas:** das **20h às 5h**, com adicional de **25%** (art. 20, §3º).
- **Honorários de sucumbência:** nas causas em que for parte o empregador, os honorários de sucumbência são devidos aos **advogados empregados** (art. 21).

## Esquema de revisão

- Privativas: postulação judicial e consultoria, assessoria e direção jurídicas.
- Exceções: HC, Juizados (até 20 SM), Justiça do Trabalho (jus postulandi).
- Atos constitutivos visados por advogado, exceto ME e EPP.
- Urgência: atuar sem procuração e juntá-la em 15 dias (prorrogáveis).
- Inscrição suplementar: mais de 5 causas por ano em outro Estado.
- Incompatibilidade = proibição total; impedimento = parcial.
- Prerrogativas: inviolabilidade do escritório; contato com cliente preso; sala de Estado-Maior; sair após 30 minutos de atraso; imunidade por injúria e difamação (não desacato nem calúnia).
- Advogado empregado em empresas: 8 h diárias e 40 h semanais; extra 100%; noturno 20h–5h com 25%.$md$,
$md$CF/88, art. 133.
Lei 8.906/1994 (Estatuto da Advocacia e da OAB):
arts. 1º a 5º (atividade de advocacia, mandato e nulidade de atos);
art. 6º (ausência de hierarquia); art. 7º e §§ (direitos e prerrogativas); art. 7º-B (crime de violação de prerrogativas);
arts. 8º a 14 (inscrição, estágio, cancelamento e licenciamento);
arts. 15 a 17 (sociedade de advogados); arts. 18 a 21 (advogado empregado — jornada alterada pela Lei 14.365/2022);
arts. 27 a 30 (incompatibilidades e impedimentos); art. 44 (OAB).
Regulamento Geral do Estatuto da Advocacia e da OAB (art. 18 — desagravo).
LC 123/2006, art. 9º, §2º. Lei 9.099/1995, art. 9º. CLT, art. 791. Súmula 425 do TST.
Lei 13.247/2016 (sociedade unipessoal). Lei 13.869/2019 (abuso de autoridade). Lei 14.365/2022.
STF: ADI 1127 (Estatuto); ADI 3026 (natureza da OAB); RE 603.583 (Exame de Ordem).$md$,
$md$[
 {
  "pergunta": "Servidor público pode advogar?",
  "resposta": "Depende do cargo. Se o cargo for incompatível (por exemplo, policial, servidor do Poder Judiciário, auditor fiscal com competência de lançamento ou ocupante de cargo de direção), não pode advogar de forma alguma, nem em causa própria (art. 28). Os demais servidores são apenas impedidos de advogar contra a Fazenda Pública que os remunere (art. 30, I), podendo atuar normalmente nas demais causas. Professores de cursos jurídicos não sofrem esse impedimento."
 },
 {
  "pergunta": "O advogado pode ver um inquérito sem ter procuração?",
  "resposta": "Pode examinar autos de flagrante e de investigações de qualquer natureza, findos ou em andamento, mesmo sem procuração (art. 7º, XIV). Mas, se os autos estiverem sujeitos a sigilo, deve apresentar procuração. A autoridade pode delimitar o acesso a diligências em andamento, cuja publicidade comprometeria sua eficácia, mas não aos elementos já documentados (Súmula Vinculante 14)."
 },
 {
  "pergunta": "Quando é obrigatória a inscrição suplementar?",
  "resposta": "Quando o advogado passa a exercer habitualmente a profissão na base territorial de outro Conselho Seccional, considerando-se habitualidade a intervenção judicial que exceder 5 causas por ano naquele Estado (art. 10, §2º, do Estatuto). Até esse limite, basta a inscrição principal."
 },
 {
  "pergunta": "O advogado pode ser processado por ofender o juiz durante uma audiência?",
  "resposta": "Pela imunidade profissional (art. 7º, §2º), não constituem injúria ou difamação puníveis as manifestações do advogado no exercício da atividade. Mas a imunidade não cobre o desacato (excluído do texto pelo STF na ADI 1127) nem a calúnia, e o advogado continua sujeito a sanções disciplinares na OAB pelos excessos que cometer."
 },
 {
  "pergunta": "Qual é a jornada do advogado empregado hoje?",
  "resposta": "Desde a Lei 14.365/2022, a jornada do advogado empregado que presta serviço para empresas não pode exceder 8 horas contínuas diárias e 40 horas semanais (art. 20 do Estatuto). As horas extras têm adicional mínimo de 100%, mesmo com contrato escrito, e o trabalho noturno, das 20h às 5h, tem adicional de 25%. Antes da lei, a regra era 4 horas diárias e 20 semanais, salvo acordo ou dedicação exclusiva."
 }
]$md$::jsonb,
$md$**Pegadinha 1:** "A imunidade profissional do advogado abrange injúria, difamação e desacato." **Errado!** O STF excluiu o **desacato** (ADI 1127). Ficam só **injúria e difamação**, sem prejuízo de sanção disciplinar.

**Pegadinha 2:** "Incompatibilidade e impedimento são sinônimos." **Falso:** incompatibilidade é **proibição total**; impedimento, **parcial**.

**Pegadinha 3:** "O advogado empregado tem jornada de 4 horas diárias." Era a regra **antiga**. Desde a Lei 14.365/2022, em empresas, são **8 horas diárias e 40 semanais**.

**Pegadinha 4:** a sociedade de advogados é registrada **na OAB**, nunca na Junta Comercial, e não pode ter **nome fantasia**.$md$),

($md$b1000000-0000-4000-8000-000000000022$md$, $md$a1000000-0000-4000-8000-000000000011$md$, $md$Honorários Advocatícios, Infrações e Sanções Disciplinares$md$, $md$Honorários contratuais, arbitrados e de sucumbência, prescrição, infrações do art. 34, censura, suspensão, exclusão e multa, processo disciplinar, reabilitação e prescrição da punibilidade$md$,
$md$## Honorários advocatícios

A prestação de serviço profissional assegura aos inscritos na OAB o direito aos **honorários convencionados**, aos **fixados por arbitramento judicial** e aos **de sucumbência** (art. 22 do Estatuto).

### 1. Honorários contratuais (convencionados)
- São ajustados entre advogado e cliente, preferencialmente em **contrato escrito** (art. 48 do Código de Ética e Disciplina, CED).
- Devem ser fixados com **moderação**, considerando a relevância e a complexidade da causa, o trabalho e o tempo necessários, o valor da causa e a condição econômica do cliente, entre outros critérios (art. 49 do CED).
- **Salvo estipulação em contrário**, 1/3 dos honorários é devido no **início** do serviço, outro 1/3 até a **decisão de primeira instância** e o restante **no final** (art. 22, §3º).
- **Cláusula quota litis:** é a participação do advogado no resultado da causa. É admitida, mas os honorários devem ser necessariamente representados por **pecúnia** e, quando acrescidos dos de sucumbência, **não podem ser superiores às vantagens advindas a favor do cliente** (art. 50 do CED). A participação em **bens** do cliente só é admitida excepcionalmente, quando ele não tiver condições pecuniárias, e deve ser contratada por escrito.
- **Aviltamento:** é vedada a fixação de honorários em valores aviltantes, inferiores aos da **tabela da Seccional**, salvo motivo plenamente justificável (art. 48, §6º, do CED).
- Se o advogado fizer **juntar aos autos o contrato de honorários antes de expedir-se o mandado de levantamento ou precatório**, o juiz deve determinar que lhe sejam pagos **diretamente**, por dedução da quantia a ser recebida pelo constituinte, salvo se este provar que já os pagou (art. 22, §4º).

### 2. Honorários arbitrados judicialmente
Na **falta de estipulação** ou de acordo, os honorários são fixados por **arbitramento judicial**, em remuneração compatível com o trabalho e o valor econômico da questão, **não podendo ser inferiores** aos estabelecidos na **tabela organizada pelo Conselho Seccional** (art. 22, §2º).

### 3. Honorários de sucumbência
- Os honorários incluídos na condenação, por arbitramento ou sucumbência, **pertencem ao advogado**, que tem **direito autônomo** para executar a sentença nessa parte, podendo requerer que o precatório seja expedido em seu favor (art. 23).
- Têm **natureza alimentar**, com os mesmos privilégios dos créditos trabalhistas, sendo **vedada a compensação** em caso de sucumbência parcial (art. 85, §14, do CPC). Os honorários são créditos alimentares também para efeito de precatório (**Súmula Vinculante 47**).
- O advogado **empregado** recebe os de sucumbência nas causas em que for parte o empregador (art. 21).

### 4. Advogado dativo
O advogado indicado para patrocinar causa de juridicamente necessitado, no caso de impossibilidade da Defensoria Pública no local, tem direito aos honorários fixados pelo juiz, segundo tabela organizada pelo Conselho Seccional, **pagos pelo Estado** (art. 22, §1º).

### Título executivo e cobrança
- A decisão judicial que fixar ou arbitrar honorários e o **contrato escrito** que os estipular são **títulos executivos** e constituem **crédito privilegiado** na falência, concordata, concurso de credores, insolvência civil e liquidação extrajudicial (art. 24).
- **Prescrição (art. 25):** a ação de cobrança de honorários prescreve em **5 anos**, contados: do **vencimento do contrato**, se houver; do **trânsito em julgado** da decisão que os fixar; da **ultimação do serviço extrajudicial**; da **desistência ou transação**; ou da **renúncia ou revogação do mandato**.
- **Prestação de contas:** a ação de prestação de contas pelas quantias recebidas do cliente ou de terceiros por conta dele prescreve em **5 anos** (art. 25-A).
- **Substabelecimento com reserva de poderes:** o advogado substabelecido **não pode cobrar honorários sem a intervenção** daquele que lhe conferiu o substabelecimento (art. 26).
- O advogado que precisar **cobrar judicialmente** honorários do cliente deve **renunciar ao mandato** (art. 54 do CED).

## Infrações disciplinares (art. 34)

O art. 34 lista **30 condutas** que constituem infração disciplinar. Elas se agrupam conforme a **sanção** correspondente:

### Punidas com censura (incisos I a XVI e XXIX)
Exemplos mais cobrados:
- exercer a profissão quando **impedido**, ou facilitar o exercício a não inscritos, proibidos ou impedidos (I);
- manter sociedade profissional fora das normas do Estatuto (II);
- valer-se de **agenciador de causas**, mediante participação nos honorários (III);
- **angariar ou captar causas**, com ou sem intervenção de terceiros (IV);
- assinar escrito destinado a processo judicial ou para fim extrajudicial que **não tenha feito**, ou em que não tenha colaborado (V);
- advogar contra literal disposição de lei, presumindo-se a boa-fé quando fundamentado na inconstitucionalidade, na injustiça da lei ou em pronunciamento judicial anterior (VI);
- **violar, sem justa causa, sigilo profissional** (VII);
- estabelecer **entendimento com a parte adversa** sem autorização do cliente ou ciência do advogado contrário (VIII);
- prejudicar, por culpa grave, interesse confiado ao seu patrocínio (IX);
- acarretar, conscientemente, por ato próprio, a anulação ou a nulidade do processo em que funcione (X);
- **abandonar a causa sem justo motivo** ou antes de decorridos 10 dias da comunicação da renúncia (XI);
- **recusar-se a prestar**, sem justo motivo, **assistência jurídica**, quando nomeado em virtude de impossibilidade da Defensoria Pública (XII);
- fazer **publicar na imprensa**, desnecessária e habitualmente, alegações forenses ou relativas a causas pendentes (XIII);
- deturpar o teor de dispositivo de lei, de citação doutrinária ou de julgado, bem como de depoimentos, documentos e alegações da parte contrária, para confundir o adversário ou iludir o juiz (XIV);
- fazer, em nome do constituinte, sem autorização escrita deste, **imputação a terceiro de fato definido como crime** (XV);
- deixar de cumprir, no prazo estabelecido, determinação emanada do órgão ou autoridade da OAB, em matéria da competência desta, depois de regularmente notificado (XVI);
- praticar, o **estagiário**, ato excedente de sua habilitação (XXIX).

A violação a preceito do **Código de Ética e Disciplina** também é punida com censura (art. 36, II), assim como a violação a preceito do Estatuto quando para a infração não se tenha estabelecido sanção mais grave (art. 36, III).

**Conversão da censura em advertência:** havendo **circunstância atenuante**, a censura pode ser convertida em **advertência**, em **ofício reservado**, **sem registro** nos assentamentos do inscrito (art. 36, parágrafo único).

### Punidas com suspensão (incisos XVII a XXV e XXX)
- prestar concurso a clientes ou a terceiros para realização de **ato contrário à lei** ou destinado a fraudá-la (XVII);
- solicitar ou receber de constituinte qualquer importância para **aplicação ilícita ou desonesta** (XVIII);
- **receber valores da parte contrária** ou de terceiro, relacionados com o objeto do mandato, **sem expressa autorização** do constituinte (XIX);
- **locupletar-se**, por qualquer forma, à custa do cliente ou da parte adversa, por si ou interposta pessoa (XX);
- **recusar-se, injustificadamente, a prestar contas** ao cliente de quantias recebidas dele ou de terceiros por conta dele (XXI);
- **reter, abusivamente, ou extraviar autos** recebidos com vista ou em confiança (XXII);
- deixar de pagar as contribuições, multas e preços de serviços devidos à OAB, depois de regularmente notificado (XXIII) — veja a observação sobre o STF abaixo;
- incidir em **erros reiterados que evidenciem inépcia profissional** (XXIV);
- manter **conduta incompatível** com a advocacia (XXV), o que inclui a prática reiterada de jogo de azar não autorizado por lei, a incontinência pública e escandalosa e a embriaguez ou toxicomania habituais (§1º);
- **praticar assédio moral, assédio sexual ou discriminação** (XXX, incluído pela **Lei 14.612/2023**, que também definiu essas condutas no §2º).

### Punidas com exclusão (incisos XXVI a XXVIII)
- fazer **falsa prova** de qualquer dos requisitos para inscrição na OAB (XXVI);
- tornar-se **moralmente inidôneo** para o exercício da advocacia (XXVII);
- praticar **crime infamante** (XXVIII).

## Sanções disciplinares (art. 35)

São quatro: **censura, suspensão, exclusão e multa**. As sanções devem constar dos assentamentos do inscrito, após o trânsito em julgado da decisão, **não podendo ser objeto de publicidade a de censura** (art. 35, parágrafo único).

### Suspensão (art. 37)
- Aplica-se às infrações dos incisos XVII a XXV e XXX e à **reincidência** em infração disciplinar.
- Acarreta ao infrator a **interdição do exercício profissional**, em todo o território nacional, pelo prazo de **30 dias a 12 meses** (§1º).
- Nas hipóteses do inciso **XXI** (prestação de contas), a suspensão **perdura até que satisfaça integralmente a dívida**, inclusive com correção monetária (§2º).
- Na hipótese do inciso **XXIV** (inépcia), a suspensão perdura até que preste **novas provas de habilitação** (§3º).
- **Inadimplência de anuidade:** o **STF** declarou **inconstitucional** a suspensão do exercício profissional por falta de pagamento de anuidades à OAB, por configurar sanção política para cobrança de tributo (Tema 732). A OAB deve cobrar a dívida pelas vias próprias.

### Exclusão (art. 38)
- Aplica-se em caso de **aplicação, por três vezes, de suspensão** e nas infrações dos incisos **XXVI a XXVIII**.
- Para a aplicação da exclusão, é necessária a manifestação favorável de **2/3 dos membros do Conselho Seccional** competente (parágrafo único).

### Multa (art. 39)
- Variável entre o mínimo correspondente ao valor de **uma anuidade** e o máximo de seu **décuplo**.
- É aplicada **cumulativamente** com a censura ou a suspensão, em havendo **circunstâncias agravantes**. Nunca é aplicada isoladamente.

### Circunstâncias atenuantes (art. 40)
Falta cometida na defesa de prerrogativa profissional; ausência de punição disciplinar anterior; exercício assíduo e proficiente de mandato ou cargo em qualquer órgão da OAB; prestação de relevantes serviços à advocacia ou à causa pública.

## Processo disciplinar (arts. 68 a 77)

- **Competência:** o poder de punir disciplinarmente os inscritos compete exclusivamente ao **Conselho Seccional em cuja base territorial tenha ocorrido a infração**, salvo se a falta for cometida perante o Conselho Federal (art. 70). O julgamento cabe ao **Tribunal de Ética e Disciplina** (TED) da Seccional.
- **Instauração:** de **ofício** ou mediante **representação** de qualquer autoridade ou pessoa interessada (art. 72). Não se admite representação **anônima** (o CED exige identificação do representante).
- **Sigilo:** o processo disciplinar tramita em **sigilo** até o seu término, só tendo acesso às informações as partes, seus defensores e a autoridade judiciária competente (art. 72, §2º).
- **Suspensão preventiva:** o TED pode suspender preventivamente o acusado, em caso de **repercussão prejudicial à dignidade da advocacia**, depois de ouvi-lo em sessão especial, devendo o processo disciplinar ser concluído no prazo máximo de **90 dias** (art. 70, §3º).
- **Recursos:** cabe recurso ao Conselho Seccional das decisões do TED e ao Conselho Federal das decisões não unânimes do Conselho Seccional ou que contrariem o Estatuto, decisão do Conselho Federal ou de outro Conselho Seccional (art. 75). Todos os recursos têm efeito **suspensivo**, exceto quando tratarem de eleições, de suspensão preventiva decidida pelo TED e de cancelamento da inscrição obtida com falsa prova (art. 77).

## Reabilitação (art. 41)

É permitido ao que tenha sofrido qualquer sanção disciplinar requerer, **1 ano após seu cumprimento**, a **reabilitação**, em face de provas efetivas de bom comportamento. Quando a sanção disciplinar resultar da prática de **crime**, o pedido de reabilitação depende também da correspondente **reabilitação criminal**.

## Prescrição da pretensão punitiva (art. 43)

- A pretensão à punibilidade das infrações disciplinares prescreve em **5 anos**, contados da data da **constatação oficial do fato**.
- **Prescrição intercorrente:** aplica-se a todo processo disciplinar **paralisado por mais de 3 anos**, pendente de despacho ou julgamento, devendo ser arquivado de ofício, ou a requerimento da parte interessada, sem prejuízo de serem apuradas as responsabilidades pela paralisação (§1º).
- **Interrupção** (§2º): pela instauração de processo disciplinar ou pela notificação válida feita diretamente ao representado; e pela decisão condenatória recorrível de qualquer órgão julgador da OAB.

## Esquema de revisão

- Honorários: contratuais, arbitrados (nunca abaixo da tabela) e de sucumbência (pertencem ao advogado; natureza alimentar).
- Sem contrato: 1/3 no início, 1/3 até a sentença, 1/3 no final.
- Prescrição de honorários: 5 anos (art. 25).
- Censura: I a XVI e XXIX (pode virar advertência reservada).
- Suspensão: XVII a XXV e XXX; 30 dias a 12 meses; XXI até pagar; XXIV até nova habilitação.
- Exclusão: XXVI a XXVIII ou 3 suspensões; quórum de 2/3.
- Multa: 1 a 10 anuidades, sempre cumulada, com agravantes.
- Inadimplência de anuidade: suspensão inconstitucional (STF, Tema 732).
- Reabilitação: 1 ano após o cumprimento.
- Prescrição disciplinar: 5 anos da constatação oficial; intercorrente: 3 anos parado.$md$,
$md$Lei 8.906/1994 (Estatuto da Advocacia e da OAB):
arts. 21 a 26 (honorários; art. 25: prescrição de 5 anos; art. 25-A: prestação de contas);
art. 34, I a XXX, §1º e §2º (infrações — inciso XXX incluído pela Lei 14.612/2023);
arts. 35 a 43 (sanções, atenuantes, reabilitação e prescrição);
arts. 68 a 77 (processo disciplinar).
Código de Ética e Disciplina da OAB (2015): arts. 48 a 54 (honorários).
CPC/2015, art. 85, §14. Súmula Vinculante 47.
STF, Tema 732 (inconstitucionalidade da suspensão por inadimplência de anuidade).$md$,
$md$[
 {
  "pergunta": "Se o contrato não diz quando pagar os honorários, como fica?",
  "resposta": "Salvo estipulação em contrário, o art. 22, §3º, do Estatuto divide o pagamento em três partes: 1/3 no início do serviço, 1/3 até a decisão de primeira instância e o restante no final. Se não houver sequer acordo sobre o valor, os honorários serão fixados por arbitramento judicial, nunca abaixo da tabela da Seccional (§2º)."
 },
 {
  "pergunta": "A OAB pode suspender o advogado que não paga a anuidade?",
  "resposta": "Não. Embora o art. 34, XXIII, e o art. 37, §2º, do Estatuto previssem a suspensão, o STF (Tema 732) declarou inconstitucional essa sanção, por funcionar como meio coercitivo indireto de cobrança de tributo (sanção política). A OAB deve cobrar as anuidades em atraso pela via judicial própria."
 },
 {
  "pergunta": "Quando a censura pode virar advertência?",
  "resposta": "Quando houver circunstância atenuante, a censura pode ser convertida em advertência, aplicada em ofício reservado e sem registro nos assentamentos do inscrito (art. 36, parágrafo único). As atenuantes estão no art. 40: falta cometida na defesa de prerrogativa profissional, ausência de punição anterior, exercício assíduo de mandato em órgão da OAB e prestação de relevantes serviços à advocacia ou à causa pública."
 },
 {
  "pergunta": "Qual o prazo para a OAB punir uma infração disciplinar?",
  "resposta": "A pretensão punitiva prescreve em 5 anos, contados da data da constatação oficial do fato (art. 43 do Estatuto). Além disso, se o processo ficar paralisado por mais de 3 anos, pendente de despacho ou julgamento, ocorre a prescrição intercorrente e ele deve ser arquivado. O prazo se interrompe com a instauração do processo ou a notificação válida do representado e com a decisão condenatória recorrível."
 },
 {
  "pergunta": "Advogado que pratica assédio moral contra estagiário sofre qual punição?",
  "resposta": "Desde a Lei 14.612/2023, praticar assédio moral, assédio sexual ou discriminação é infração disciplinar prevista no art. 34, XXX, do Estatuto, punida com suspensão (art. 37, I), de 30 dias a 12 meses, podendo ser cumulada com multa se houver agravantes. O §2º do art. 34 define cada uma dessas condutas. A responsabilização disciplinar não exclui a civil e a criminal."
 }
]$md$::jsonb,
$md$**Pegadinha 1:** "A multa disciplinar pode ser aplicada isoladamente." **Errado!** A multa é sempre **cumulativa** com censura ou suspensão, havendo **agravantes** (art. 39).

**Pegadinha 2:** "O advogado inadimplente com a anuidade pode ser suspenso." O texto do Estatuto diz que sim, mas o **STF declarou inconstitucional** (Tema 732).

**Pegadinha 3:** "A exclusão exige maioria simples do Conselho Seccional." **Falso:** exige **2/3** dos membros (art. 38, parágrafo único).

**Macete das sanções:** **censura** = I a XVI + XXIX; **suspensão** = XVII a XXV + XXX; **exclusão** = XXVI a XXVIII (falsa prova, inidoneidade e crime infamante: "**FIC**a fora").$md$)
on conflict (id) do update set
  materia_id = excluded.materia_id, titulo = excluded.titulo, subtitulo = excluded.subtitulo,
  explicacao_completa = excluded.explicacao_completa, base_legal = excluded.base_legal,
  duvidas_frequentes = excluded.duvidas_frequentes, dica_prova = excluded.dica_prova;
