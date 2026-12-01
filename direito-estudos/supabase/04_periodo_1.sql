-- =====================================================================
-- JURIS ESTUDOS — 1º PERÍODO (Lote 1)
-- Introdução ao Estudo do Direito + Teoria Geral do Estado e Ciência Política
-- Idempotente: atualiza os assuntos existentes (IDs mantidos) e insere os novos.
-- =====================================================================

insert into public.materias (id, nome, eixo, periodo_sugerido, descricao) values
($md$a1000000-0000-4000-8000-000000000001$md$, $md$Introdução ao Estudo do Direito$md$, $md$Propedêuticas$md$, 1, $md$Conceitos fundamentais do Direito: norma jurídica, fontes, interpretação e aplicação da lei no tempo e no espaço.$md$),
($md$a1000000-0000-4000-8000-000000000013$md$, $md$Teoria Geral do Estado e Ciência Política$md$, $md$Propedêuticas$md$, 1, $md$Origem, conceito e elementos do Estado, formas de Estado e de governo, sistemas de governo, regimes políticos, democracia e representação, e a separação dos Poderes com seus freios e contrapesos.$md$)
on conflict (id) do update set nome = excluded.nome, eixo = excluded.eixo, periodo_sugerido = excluded.periodo_sugerido, descricao = excluded.descricao;

insert into public.assuntos (id, materia_id, titulo, subtitulo, explicacao_completa, base_legal, duvidas_frequentes, dica_prova) values
($md$b1000000-0000-4000-8000-000000000001$md$, $md$a1000000-0000-4000-8000-000000000001$md$, $md$Conceito de Direito, Fontes do Direito e Norma Jurídica$md$, $md$Teoria da Norma e Ordenamento — Acepções do Direito, Direito e Moral, teoria tridimensional, fontes materiais e formais, estrutura da norma jurídica e os planos da validade, vigência, eficácia e vigor$md$,
$md$## Conceito de Direito

A palavra "direito" vem do latim *directum* (aquilo que é reto, conforme a régua). Os romanos usavam *ius*, de onde vêm "jurídico" e "justiça". O termo tem várias **acepções**:

- **Direito como norma (direito objetivo, *norma agendi*):** o conjunto de regras que regem a vida social ("o Direito brasileiro proíbe...").
- **Direito como faculdade (direito subjetivo, *facultas agendi*):** o poder de agir conferido a alguém ("tenho direito à indenização").
- **Direito como justo:** aquilo que é devido por justiça ("é de direito que...").
- **Direito como ciência:** o estudo sistemático das normas (a Ciência do Direito, a dogmática jurídica).
- **Direito como fato social:** fenômeno observável na vida em sociedade (objeto da Sociologia Jurídica).

O brocardo *ubi societas, ibi ius* ("onde há sociedade, há direito") resume a ideia de que o Direito é inerente à convivência humana organizada.

### Teoria tridimensional (Miguel Reale)
Para **Miguel Reale**, o Direito é a integração dinâmica de três dimensões inseparáveis:
1. **Fato:** a realidade social e econômica que exige regulação;
2. **Valor:** o juízo sobre esse fato (o que é justo, útil, seguro);
3. **Norma:** a regra que integra o fato ao valor.

Essa integração é **dialética** (dialética de implicação e polaridade): os valores mudam, os fatos mudam, e a norma se transforma. É a concepção mais cobrada em provas brasileiras.

### Direito e Moral
- **Teoria do mínimo ético (Jellinek):** o Direito representa o **mínimo de moral** indispensável à convivência; seria um círculo **menor**, contido no círculo maior da Moral.
- **Teoria dos círculos secantes (Du Pasquier):** Direito e Moral têm uma **área comum** (ex.: não matar), mas cada um tem campo próprio. Há normas jurídicas moralmente neutras (regras de trânsito) e regras morais sem relevância jurídica (gratidão).
- **Critérios de distinção:**
  - **Coercibilidade:** o Direito admite o uso legítimo da força para ser cumprido; a Moral, não.
  - **Heteronomia x autonomia (Kant):** a norma jurídica é imposta de fora, independentemente da adesão íntima; a moral nasce da consciência do próprio sujeito.
  - **Exterioridade x interioridade (Thomasius):** o Direito se ocupa da conduta exterior; a Moral, da intenção.
  - **Bilateralidade atributiva (Miguel Reale):** a norma jurídica atribui a uma das partes o poder de **exigir** algo da outra; a moral não confere esse poder.

## Norma jurídica

Norma jurídica é o **sentido deôntico** (de dever-ser) extraído de um texto normativo, que qualifica condutas como obrigatórias, proibidas ou permitidas. **Texto e norma não se confundem**: de um mesmo dispositivo podem surgir várias normas, e uma norma pode resultar de vários dispositivos.

### Estrutura
- Para **Kelsen**, a norma jurídica completa tem a forma "**se A, deve ser B**": dado um fato (hipótese), deve ser aplicada uma consequência. Na sua formulação, a norma **primária** é a que prevê a **sanção** (dirigida ao juiz) e a **secundária** é a que descreve a conduta devida para evitá-la.
- Para **Hart**, há **regras primárias** (impõem deveres de conduta) e **regras secundárias** (de **reconhecimento**, de **alteração** e de **julgamento**), que tratam das próprias regras primárias.

### Características
**Generalidade, abstração, imperatividade, coercibilidade, bilateralidade** e **heteronomia**.

### Espécies relevantes
- **Regras x princípios:** regras são aplicadas na lógica do "tudo ou nada" (Dworkin) e são mandamentos **definitivos**; princípios são **mandamentos de otimização** (Alexy), com dimensão de peso, aplicados por ponderação.
- **Cogentes (de ordem pública)** x **dispositivas (supletivas)**: as primeiras não podem ser afastadas pela vontade das partes; as segundas sim (ex.: regras do regime de bens podem ser alteradas por pacto antenupcial).
- **Normas de conduta** x **normas de organização** (atribuem competências e estruturam órgãos).

## Planos da norma: existência, validade, vigência, eficácia e vigor

1. **Existência:** a norma existe quando foi produzida e **promulgada** pelo órgão competente.
2. **Validade:** é a **conformidade** da norma com as normas superiores que regulam sua produção.
   - **formal:** respeito ao procedimento e à competência;
   - **material:** compatibilidade do conteúdo com a norma superior.
   Uma lei inconstitucional existe, mas é **inválida**.
3. **Vigência:** é a **qualidade temporal** da norma: o período em que ela pode ser invocada, entre a entrada em vigor (após a *vacatio legis*) e a revogação. Durante a *vacatio legis*, a lei existe e é válida, mas **ainda não é vigente**.
4. **Eficácia:**
   - **jurídica (técnica):** aptidão para produzir efeitos, por ter os elementos necessários (ex.: normas constitucionais de eficácia limitada dependem de lei regulamentadora);
   - **social (efetividade):** a norma é **efetivamente cumprida** e aplicada na sociedade. Uma lei pode estar vigente e não ser socialmente eficaz (a chamada "lei que não pegou").
5. **Vigor:** é a **força vinculante** da norma, sua capacidade de produzir efeitos concretos (Tercio Sampaio Ferraz Jr.). Uma norma pode ter **vigor sem vigência**: é a **ultratividade**. Ex.: o Código Civil de 1916, revogado, continua regendo as sucessões abertas antes de 2003 (art. 1.787 do CC/2002); a lei penal temporária continua regendo os fatos praticados durante sua vigência (art. 3º do CP).

## O que são fontes do Direito

Fonte do Direito é a **origem** da norma jurídica: o meio pelo qual o Direito nasce e se torna obrigatório. A expressão vem da imagem da "nascente" de onde brota a água. Estudar as fontes é responder a duas perguntas: **por que** uma norma surge e **de que forma** ela se manifesta para obrigar a todos.

## Classificação

### Fontes materiais (ou de produção)
São os **fatores reais** que influenciam a criação da norma: fatos sociais, econômicos, políticos, morais, religiosos e tecnológicos. Também se chamam materiais os **órgãos** que produzem o Direito (Congresso Nacional, Assembleias, o próprio povo, no caso do costume).

Exemplos: a pandemia de COVID-19 levou à Lei 13.979/2020; a popularização da internet motivou o Marco Civil (Lei 12.965/2014) e a LGPD (Lei 13.709/2018).

### Fontes formais (ou de cognição)
São as **formas** pelas quais o Direito se exterioriza e pode ser conhecido. Dividem-se em:

- **Primárias, imediatas ou diretas:** têm força própria para criar Direito. No Brasil, a **lei**.
- **Secundárias, mediatas ou supletivas:** atuam quando a lei é omissa: **analogia, costumes e princípios gerais do Direito** (art. 4º da LINDB).

Parte da doutrina ainda fala em **fontes estatais** (lei, jurisprudência) e **não estatais** (costume, doutrina, negócio jurídico, poder normativo de grupos sociais, como convenções coletivas de trabalho).

## A lei: fonte formal primária

O Brasil segue a tradição romano-germânica (*civil law*), em que a lei escrita é o centro do sistema. O art. 5º, II, da CF consagra o **princípio da legalidade**: ninguém será obrigado a fazer ou deixar de fazer alguma coisa senão em virtude de lei.

### Lei em sentido amplo e em sentido estrito
- **Sentido amplo (material):** qualquer norma geral e abstrata (Constituição, leis, medidas provisórias, decretos, resoluções, portarias).
- **Sentido estrito (formal):** ato aprovado pelo Poder Legislativo segundo o processo legislativo da Constituição (leis complementares e ordinárias).

### Características da lei
1. **Generalidade:** dirige-se a todos que estejam na situação prevista.
2. **Abstração:** regula hipóteses, não casos concretos.
3. **Imperatividade:** impõe um dever de conduta.
4. **Coercibilidade:** pode ser imposta pela força estatal (sanção).
5. **Permanência:** vigora até ser revogada (salvo a lei temporária).

### Espécies normativas (art. 59 da CF)
Emendas à Constituição, leis complementares, leis ordinárias, leis delegadas, medidas provisórias, decretos legislativos e resoluções. Lembre: a lei complementar exige **maioria absoluta** (art. 69) e trata de matérias reservadas pela CF; a ordinária exige **maioria simples** (art. 47).

## Fontes formais secundárias

O art. 4º da LINDB dispõe que, quando a lei for omissa, o juiz decidirá de acordo com a **analogia**, os **costumes** e os **princípios gerais de direito**. A ordem é tradicionalmente lida como **sucessiva** (primeiro analogia, depois costumes, por fim princípios). A doutrina contemporânea pondera que os **princípios constitucionais** têm força normativa própria e não são mero último recurso.

### 1. Analogia
Consiste em aplicar a um caso **não previsto** a norma criada para um caso **semelhante**. O fundamento é a ideia de que situações iguais merecem tratamento igual (*ubi eadem ratio, ibi eadem legis dispositio*).

- **Analogia legal (legis):** usa-se um dispositivo específico como paradigma.
- **Analogia jurídica (iuris):** extrai-se a solução de um conjunto de normas ou do sistema como um todo.

No **Direito Penal**, só se admite analogia **em favor do réu** (*in bonam partem*), por força da legalidade estrita (art. 5º, XXXIX, CF e art. 1º do CP). No **Direito Tributário**, a analogia não pode resultar na exigência de tributo não previsto em lei (art. 108, §1º, do CTN).

### 2. Costume
É a prática **reiterada, constante e uniforme** de um comportamento (elemento objetivo, *corpus*) acompanhada da **convicção de que ele é obrigatório** (elemento subjetivo, *opinio juris vel necessitatis*). Sem a convicção de obrigatoriedade, há mero hábito social.

Espécies:
- **Secundum legem:** a própria lei remete ao costume. Ex.: art. 113 do CC (negócios jurídicos interpretados conforme os usos do lugar); art. 569, II, do CC (aluguel pago segundo o costume do lugar).
- **Praeter legem:** supre a lacuna da lei. Ex.: o **cheque pré-datado**, que nasceu da prática comercial. O STJ consolidou que sua apresentação antes da data combinada gera dano moral (Súmula 370).
- **Contra legem:** contraria a lei. **Não é admitido** como fonte no Direito brasileiro: o desuso não revoga a lei (art. 2º da LINDB).

### 3. Princípios gerais do Direito
São enunciados normativos amplos que dão coerência ao sistema. Exemplos clássicos: **viver honestamente, não lesar a ninguém e dar a cada um o que é seu** (Ulpiano); boa-fé; vedação ao enriquecimento sem causa; ninguém pode se beneficiar da própria torpeza (*nemo auditur propriam turpitudinem allegans*); vedação ao comportamento contraditório (*venire contra factum proprium*).

## Jurisprudência e sistema de precedentes

Jurisprudência é o **conjunto de decisões reiteradas** dos tribunais em um mesmo sentido. Classicamente era tratada como fonte **não formal** ou **indireta**. O CPC/2015 mudou esse cenário:

- O art. 926 obriga os tribunais a manter sua jurisprudência **estável, íntegra e coerente**.
- O art. 927 lista o que juízes e tribunais **observarão**: decisões do STF em controle concentrado; súmulas vinculantes; acórdãos em IAC, IRDR e recursos repetitivos; súmulas do STF (constitucional) e do STJ (infraconstitucional); e a orientação do plenário ou órgão especial a que estiverem vinculados.
- O juiz só pode deixar de seguir precedente invocado pela parte se demonstrar **distinção** (*distinguishing*, o caso é diferente) ou **superação** (*overruling*, o entendimento mudou), sob pena de nulidade por falta de fundamentação (art. 489, §1º, VI).

A **súmula vinculante** (art. 103-A da CF) é aprovada por **2/3** dos ministros do STF e vincula o Judiciário e a Administração Pública direta e indireta. O descumprimento autoriza **reclamação** ao STF.

## Doutrina

É a produção científica dos juristas (livros, artigos, pareceres, enunciados das Jornadas de Direito Civil do CJF). **Não obriga**, mas tem enorme força persuasiva: orienta a interpretação, influencia a elaboração das leis e fundamenta decisões judiciais. É considerada fonte **indireta** ou **não formal**.

## Equidade

Equidade é a **justiça do caso concreto**: adapta a regra geral às particularidades da situação para evitar uma solução injusta. Aristóteles a comparava à régua de Lesbos, flexível para medir superfícies irregulares.

Atenção: a equidade **não está** no art. 4º da LINDB. Pelo art. 140, parágrafo único, do CPC, o juiz só decide por equidade **nos casos previstos em lei**. Exemplos de autorização legal:
- art. 944, parágrafo único, do CC: redução equitativa da indenização quando houver desproporção entre a culpa e o dano;
- art. 413 do CC: redução equitativa da cláusula penal;
- art. 2º da Lei 9.307/1996: arbitragem de equidade, se as partes convencionarem;
- art. 8º da CLT: a Justiça do Trabalho pode decidir por equidade na falta de disposições legais ou contratuais.

## Vedação ao non liquet

O juiz **não pode se recusar a decidir** alegando lacuna ou obscuridade do ordenamento (art. 140 do CPC). Por isso o sistema prevê as fontes supletivas: a lei pode ter lacunas, mas o **ordenamento** é tratado como completo (dogma da completude).

> Lacuna é da lei, não do Direito: o sistema sempre oferece uma resposta.

## Esquema de revisão

- Direito: *norma agendi* (objetivo) e *facultas agendi* (subjetivo); teoria tridimensional de Reale (fato, valor e norma).
- Direito x Moral: coercibilidade, heteronomia, exterioridade e bilateralidade atributiva; mínimo ético (Jellinek) e círculos secantes (Du Pasquier).
- Planos da norma: existência, validade (formal e material), vigência (tempo), eficácia (jurídica e social) e vigor (força vinculante; ultratividade).
- Fonte material = fatores que geram a norma; fonte formal = forma como a norma se manifesta.
- Fonte formal primária = lei; secundárias = analogia, costumes e princípios (art. 4º da LINDB, "ACP").
- Costume = uso reiterado + convicção de obrigatoriedade; *contra legem* não revoga lei.
- Precedentes do art. 927 do CPC são de observância obrigatória; equidade só quando a lei autorizar (art. 140, parágrafo único, do CPC).$md$,
$md$CF/88: art. 5º, II (legalidade) e XXXIX (legalidade penal); art. 59 (espécies normativas); art. 103-A (súmula vinculante).
LINDB (Decreto-Lei 4.657/1942): art. 2º (só lei revoga lei); art. 4º (analogia, costumes e princípios gerais); art. 5º (fins sociais e bem comum).
CPC/2015: art. 140 e parágrafo único (vedação ao non liquet; equidade só quando a lei permitir); arts. 926 e 927 (precedentes); art. 489, §1º, V e VI (fundamentação com precedentes).
Código Civil: art. 113 (usos do lugar); art. 413 e art. 944, parágrafo único (equidade).
CTN, art. 108, §1º (analogia não cria tributo). CP, art. 1º. CLT, art. 8º.
Lei 9.307/1996, art. 2º (arbitragem por equidade).
Súmula 370 do STJ (cheque pré-datado).
LC 95/1998, art. 8º (vigência). Código Civil, art. 1.787 (ultratividade do CC/1916 nas sucessões). Código Penal, art. 3º (lei temporária e excepcional).$md$,
$md$[{"pergunta": "Costume pode revogar lei?", "resposta": "Não. O costume contra legem não revoga norma legal no Direito brasileiro, e o simples desuso também não. A lei só deixa de vigorar quando outra lei a revoga (art. 2º da LINDB), salvo se for temporária. O costume atua secundum legem (quando a lei remete a ele) e praeter legem (para suprir lacunas)."}, {"pergunta": "Qual a diferença entre analogia e interpretação extensiva?", "resposta": "Na analogia há lacuna: não existe norma para o caso e se aplica uma norma feita para situação semelhante. Na interpretação extensiva existe norma, mas seu texto disse menos do que queria dizer, e o intérprete apenas amplia o alcance das palavras. A distinção importa no Direito Penal: a analogia contra o réu é proibida, enquanto a interpretação extensiva é admitida por parte da doutrina e da jurisprudência."}, {"pergunta": "Súmula é fonte do Direito?", "resposta": "As súmulas vinculantes do STF (art. 103-A da CF) obrigam o Judiciário e a Administração Pública, por isso a doutrina majoritária as trata como fonte formal. As súmulas comuns do STF e do STJ não têm efeito vinculante pela Constituição, mas o art. 927, IV, do CPC determina que juízes e tribunais as observem, o que reforçou muito sua força normativa."}, {"pergunta": "O que são distinguishing e overruling?", "resposta": "São técnicas para não aplicar um precedente. No distinguishing, o juiz mostra que o caso concreto tem particularidades que o diferenciam do caso que gerou o precedente. No overruling, o próprio tribunal que criou o precedente o supera, por mudança social, legislativa ou de entendimento. Em ambos os casos a fundamentação é obrigatória (art. 489, §1º, VI, e art. 927, §§2º a 4º, do CPC)."}, {"pergunta": "Uma lei pode estar em vigor e não ser vigente?", "resposta": "Sim. Vigência é o período em que a norma pode ser invocada, entre a entrada em vigor e a revogação; vigor é sua força para produzir efeitos concretos. Uma norma revogada perde a vigência, mas pode manter vigor para os fatos ocorridos quando vigia: é a ultratividade. O Código Civil de 1916, por exemplo, continua regendo as sucessões abertas antes de 2003 (art. 1.787 do CC/2002)."}]$md$::jsonb,
$md$**Pegadinha 1:** "Para a teoria do mínimo ético, Direito e Moral são círculos secantes." **Errado!** O mínimo ético (Jellinek) põe o Direito **dentro** da Moral; os círculos **secantes** são de Du Pasquier.

**Pegadinha 2:** "A lei em *vacatio legis* é inválida." **Falso.** Ela existe e é **válida**, apenas **ainda não é vigente**.

**Pegadinha 3:** "Na omissão da lei, o juiz pode decidir livremente por equidade." **Errado!** A equidade não está no art. 4º da LINDB e só cabe quando a lei autorizar (art. 140, parágrafo único, do CPC); atenção à exceção do art. 8º da CLT.

**Macete:** planos da norma = "**E-V-V-E-V**": **E**xiste, é **V**álida, está **V**igente, é **E**ficaz e tem **V**igor. Fontes supletivas: **A**nalogia, **C**ostumes, **P**rincípios ("**ACP**").$md$),

($md$b1000000-0000-4000-8000-000000000002$md$, $md$a1000000-0000-4000-8000-000000000001$md$, $md$Ordenamento Jurídico, Antinomias e Lacunas (LINDB)$md$, $md$Teoria da Norma e Ordenamento — Unidade, coerência e completude do ordenamento, escalonamento normativo, antinomias e critérios de solução, lacunas e integração, vigência, revogação, repristinação e direito intertemporal na LINDB$md$,
$md$## Ordenamento jurídico

As normas não existem isoladas: formam um **ordenamento jurídico**, um conjunto organizado e hierarquizado. **Norberto Bobbio** (Teoria do Ordenamento Jurídico) identifica três características que o ordenamento pretende ter:

1. **Unidade:** todas as normas se reconduzem a um **fundamento comum** de validade. Para **Kelsen**, esse fundamento é a **norma fundamental hipotética** (*Grundnorm*), que manda obedecer à Constituição; para **Hart**, é a **regra de reconhecimento**, aceita pelos operadores do Direito.
2. **Coerência:** o sistema não deve conter normas **incompatíveis** entre si. Quando elas aparecem, há **antinomia**, que deve ser resolvida por critérios.
3. **Completude:** o ordenamento deve ter uma resposta para todo caso. Quando a lei é omissa, há **lacuna**, que deve ser **integrada**.

### Escalonamento normativo (pirâmide de Kelsen)
As normas se organizam em **graus hierárquicos**: cada norma retira seu fundamento de validade da norma superior. No Brasil, simplificadamente:
1. **Constituição Federal**, emendas constitucionais e tratados internacionais de direitos humanos aprovados pelo rito do art. 5º, §3º;
2. tratados de direitos humanos não aprovados por esse rito (**supralegais**, segundo o STF, RE 466.343);
3. leis complementares, ordinárias, delegadas, medidas provisórias, decretos legislativos e resoluções (atos **primários**; entre lei complementar e ordinária não há hierarquia, mas **reserva de matéria**, segundo o STF);
4. decretos regulamentares, portarias, instruções normativas (atos **secundários**).

## Antinomias: classificação

Antinomia é o conflito entre duas normas **válidas**, emanadas de autoridade competente, que dão soluções **incompatíveis** a um mesmo caso, colocando o aplicador em posição insustentável.

- **Quanto ao critério de solução:**
  - **aparente:** pode ser resolvida pelos critérios do ordenamento (hierárquico, cronológico ou especialidade);
  - **real:** não há critério capaz de resolvê-la, ou os critérios entram em choque sem solução; resolve-se pela revogação legislativa ou pela interpretação do juiz, com base nos arts. 4º e 5º da LINDB.
- **Quanto à extensão (Alf Ross):** **total-total** (as normas se contradizem em todo o âmbito de aplicação), **total-parcial** (uma se contradiz inteiramente com parte da outra) e **parcial-parcial** (contradição só em parte de ambas).
- **Quanto ao conteúdo:** **própria** (contradição lógica: uma norma manda, outra proíbe) e **imprópria** (de princípios, de valoração, teleológica).
- **Quanto ao grau:**
  - **de 1º grau:** envolve apenas um dos critérios;
  - **de 2º grau:** envolve o **choque entre dois critérios** (ex.: norma superior anterior x norma inferior posterior).

### Metacritérios (antinomias de 2º grau)
- **Hierárquico x cronológico:** prevalece o **hierárquico** (norma superior anterior vence norma inferior posterior).
- **Especialidade x cronológico:** prevalece, em regra, a **especialidade** (norma especial anterior vence norma geral posterior), conforme o art. 2º, §2º, da LINDB.
- **Hierárquico x especialidade:** não há regra segura; a doutrina majoritária faz prevalecer o **hierárquico**, mas admite exceções por razões de justiça (Bobbio fala em antinomia real).

## Lacunas e integração

### Espécies de lacunas (Maria Helena Diniz)
- **Normativa:** **ausência** de norma para o caso.
- **Ontológica:** existe norma, mas ela **não corresponde mais** aos fatos sociais (envelheceu diante da realidade).
- **Axiológica:** existe norma, mas sua aplicação levaria a uma solução **injusta** ou insatisfatória.

### Integração
Como o juiz não pode deixar de decidir (*vedação ao non liquet*, art. 140 do CPC), o ordenamento oferece meios de **integração** (art. 4º da LINDB): **analogia, costumes e princípios gerais do direito**, e, quando a lei autorizar, a **equidade**.
- **Autointegração:** o ordenamento se completa com recursos internos (analogia, princípios).
- **Heterointegração:** recorre-se a fontes externas à lei (costumes, equidade, direito comparado, como prevê o art. 8º da CLT).
- **Analogia *legis*** (parte de um dispositivo específico) x **analogia *iuris*** (parte do conjunto do ordenamento).

## O que é a LINDB

A **Lei de Introdução às Normas do Direito Brasileiro** (Decreto-Lei 4.657/1942) recebeu esse nome pela Lei 12.376/2010; antes se chamava "Lei de Introdução ao Código Civil". A mudança de nome reconheceu o que ela sempre foi: uma **norma de sobredireito** (*lex legum*), isto é, uma lei sobre leis, aplicável a **todos os ramos** do Direito, e não só ao Civil.

Ela trata de: vigência e eficácia das leis; obrigatoriedade; integração (lacunas); interpretação; aplicação no tempo; aplicação no espaço (Direito Internacional Privado); e, desde a Lei 13.655/2018, **segurança jurídica e eficiência** na aplicação do direito público.

## Ciclo de vida da lei

**Elaboração → sanção/promulgação → publicação → vacatio legis → vigência → revogação.**

Diferencie quatro conceitos que caem muito:
- **Existência:** a lei foi promulgada.
- **Validade:** foi produzida de acordo com a Constituição (forma e conteúdo).
- **Vigência:** está apta a produzir efeitos (já passou a vacatio e não foi revogada).
- **Eficácia:** produz efeitos concretos (eficácia jurídica e social).

## Vacatio legis

É o período entre a **publicação** e o **início da vigência**, para que a sociedade conheça a nova norma e se adapte.

- **Regra geral (art. 1º):** sem disposição em contrário, a lei entra em vigor **45 dias** após publicada.
- **Estados estrangeiros (art. 1º, §1º):** quando admitida a obrigatoriedade da lei brasileira lá, **3 meses** após publicada.
- **Leis de pequena repercussão:** podem entrar em vigor "na data de sua publicação" (art. 8º da LC 95/1998).
- **Leis de grande repercussão:** costumam ter vacatio longa. O Código Civil de 2002 teve 1 ano (entrou em vigor em janeiro de 2003) e o CPC de 2015 também teve 1 ano (vigência em março de 2016).

### Contagem
Pelo art. 8º, §1º, da LC 95/1998, inclui-se a data da publicação e o último dia do prazo, e a lei entra em vigor **no dia subsequente** à consumação integral do prazo. A cláusula padrão é: "Esta lei entra em vigor após decorridos (número) dias de sua publicação oficial."

### Correções
- Se o texto for **republicado para correção antes** de entrar em vigor, o prazo da vacatio **recomeça a contar da nova publicação** (art. 1º, §3º).
- Correções feitas **depois** da vigência são consideradas **lei nova** (art. 1º, §4º).

## Obrigatoriedade (art. 3º)

Ninguém se escusa de cumprir a lei alegando que não a conhece. É o **princípio da obrigatoriedade** ou da inescusabilidade, fundamental para a segurança jurídica. Há, porém, situações em que o erro sobre a lei tem relevância:

- **CC, art. 139, III:** o **erro de direito** pode anular o negócio jurídico, desde que não implique recusa à aplicação da lei e seja o motivo único ou principal do negócio.
- **CP, art. 21:** o desconhecimento da lei é inescusável, mas o **erro sobre a ilicitude do fato** (erro de proibição), se inevitável, isenta de pena.
- **Lei das Contravenções Penais, art. 8º:** na ignorância ou errada compreensão da lei, quando escusáveis, a pena pode deixar de ser aplicada.

## Continuidade e revogação (art. 2º)

Não se destinando à vigência temporária, a lei vigora **até que outra a modifique ou revogue** (princípio da continuidade).

Formas de revogação:
- **Quanto à extensão:** total (**ab-rogação**) ou parcial (**derrogação**).
- **Quanto ao modo:** **expressa** (a lei nova declara o que revoga, como manda o art. 9º da LC 95/1998) ou **tácita** (por incompatibilidade, ou quando a lei nova regula inteiramente a matéria).

A lei nova que estabeleça disposições gerais ou especiais **a par** das já existentes **não revoga nem modifica** a anterior (art. 2º, §2º). Ou seja: lei geral posterior não revoga, por si só, lei especial anterior.

## Antinomias (conflito de normas)

Quando duas normas válidas dão soluções incompatíveis para o mesmo caso, usam-se três critérios (Norberto Bobbio):

1. **Hierárquico:** norma superior prevalece sobre a inferior (*lex superior*).
2. **Cronológico:** norma posterior prevalece sobre a anterior (*lex posterior*).
3. **Especialidade:** norma especial prevalece sobre a geral (*lex specialis*).

A antinomia é **aparente** quando um desses critérios resolve o conflito, e **real** quando não há critério capaz de resolvê-la. Nos conflitos entre critérios (antinomia de segundo grau), a doutrina entende que o hierárquico prevalece sobre os demais e que a especialidade, em regra, prevalece sobre a cronologia.

## Repristinação (art. 2º, §3º)

Repristinar é "ressuscitar" a lei revogada porque a lei que a revogou também perdeu a vigência.

Exemplo: a Lei A é revogada pela Lei B; depois, a Lei C revoga a Lei B. A Lei A **não volta** a valer automaticamente. Só volta se a Lei C disser isso **expressamente**.

**Efeito repristinatório** é diferente: quando o STF declara uma lei inconstitucional, ela é nula desde a origem e, por isso, nunca revogou validamente a norma anterior, que volta a ser aplicada. Está previsto para a cautelar em ADI no art. 11, §2º, da Lei 9.868/1999.

## Aplicação da lei no tempo

A lei nova tem **efeito imediato e geral**, mas deve respeitar (art. 6º da LINDB e art. 5º, XXXVI, da CF):

1. **Ato jurídico perfeito:** o já consumado segundo a lei vigente ao tempo em que se efetuou (ex.: contrato validamente celebrado).
2. **Direito adquirido:** o que o titular, ou alguém por ele, já pode exercer, ainda que não o tenha exercido, incluindo os de termo prefixado ou condição preestabelecida inalterável a arbítrio de outrem (ex.: quem já preencheu os requisitos da aposentadoria antes da reforma).
3. **Coisa julgada:** a decisão judicial de que já não caiba recurso.

Pontos de jurisprudência:
- **Não há direito adquirido a regime jurídico** (STF): o servidor não tem direito à manutenção das regras de sua carreira, só à irredutibilidade da remuneração.
- **Não há direito adquirido em face da Constituição originária**, que pode desconstituir situações anteriores.
- A **Súmula Vinculante 1** do STF protege o ato jurídico perfeito: ofende essa garantia a decisão que desconsidera, sem analisar as circunstâncias do caso, acordo de adesão da LC 110/2001 (correções do FGTS).

### Retroatividade e ultratividade
- **Retroatividade:** em regra vedada quando atinge as três garantias. No Penal, a lei **mais benéfica** retroage sempre (art. 5º, XL, CF e art. 2º do CP), inclusive após o trânsito em julgado.
- **Ultratividade:** a lei revogada continua regulando fatos ocorridos durante sua vigência. Ex.: leis penais temporárias e excepcionais (art. 3º do CP); a sucessão é regulada pela lei vigente ao tempo da abertura (art. 1.787 do CC).

## Aplicação da lei no espaço

O Brasil adota a **territorialidade moderada**: em regra aplica-se a lei brasileira no território nacional, mas a LINDB admite a aplicação de lei estrangeira em certos casos. Destaques:
- **Art. 7º:** a lei do país em que for **domiciliada** a pessoa determina as regras sobre começo e fim da personalidade, nome, capacidade e direitos de família.
- **Art. 10:** a sucessão obedece à lei do país do **domicílio do falecido**, mas a sucessão de bens de estrangeiros situados no Brasil será regulada pela lei brasileira em benefício do cônjuge ou filhos brasileiros, se a lei pessoal do falecido não lhes for mais favorável (§1º e art. 5º, XXXI, CF).
- **Art. 17:** leis, atos e sentenças estrangeiras não terão eficácia no Brasil quando ofenderem a soberania nacional, a ordem pública e os bons costumes.

## Segurança jurídica no direito público (Lei 13.655/2018)

A Lei 13.655/2018 incluiu os **arts. 20 a 30** na LINDB, voltados a decisões administrativas, controladoras e judiciais:

- **Art. 20:** não se decide com base em **valores jurídicos abstratos** sem considerar as **consequências práticas** da decisão (consequencialismo).
- **Art. 21:** a decisão que invalidar ato ou contrato deve indicar suas consequências jurídicas e administrativas.
- **Art. 22:** na interpretação de normas de gestão pública, consideram-se os **obstáculos e dificuldades reais** do gestor.
- **Art. 23:** nova interpretação que imponha novo dever deve prever **regime de transição**.
- **Art. 24:** a revisão de atos já completados leva em conta as **orientações gerais da época**.
- **Art. 28:** o agente público responde pessoalmente por suas decisões ou opiniões técnicas apenas em caso de **dolo ou erro grosseiro**.

## Esquema de revisão

- Ordenamento (Bobbio): unidade, coerência e completude; fundamento na *Grundnorm* (Kelsen) ou na regra de reconhecimento (Hart).
- Antinomia: conflito entre normas válidas; aparente (há critério) x real (não há).
- Critérios: hierárquico, cronológico e especialidade; metacritérios: hierárquico vence cronológico; especialidade vence cronológico.
- Lacunas: normativa, ontológica e axiológica; integração pelo art. 4º da LINDB (analogia, costumes e princípios).
- Vacatio padrão: 45 dias no Brasil e 3 meses no exterior; republicação antes da vigência reinicia o prazo.
- Repristinação só expressa (art. 2º, §3º); efeito repristinatório decorre da declaração de inconstitucionalidade.
- Lei nova respeita ato jurídico perfeito, direito adquirido e coisa julgada; no Penal, lei benéfica retroage sempre.$md$,
$md$LINDB (Decreto-Lei 4.657/1942; nome dado pela Lei 12.376/2010):
art. 1º e §§1º, 3º e 4º (vacatio legis e correções);
art. 2º e §§1º a 3º (continuidade, revogação e repristinação);
art. 3º (obrigatoriedade); art. 6º e §§ (ato jurídico perfeito, direito adquirido e coisa julgada);
arts. 7º, 10 e 17 (lei no espaço);
arts. 20 a 30 (segurança jurídica — Lei 13.655/2018).
CF/88: art. 5º, XXXVI (garantias) e XL (retroatividade penal benéfica).
LC 95/1998: art. 8º e §1º (cláusula de vigência e contagem); art. 9º (revogação expressa).
CC: art. 139, III (erro de direito); art. 1.787 (lei da sucessão).
CP: arts. 2º, 3º e 21. Decreto-Lei 3.688/1941 (LCP), art. 8º.
Lei 9.868/1999, art. 11, §2º. Súmula Vinculante 1.
CF/88: art. 5º, §3º (tratados de direitos humanos). CPC/2015: art. 140 (vedação ao non liquet). CLT, art. 8º (heterointegração). STF: RE 466.343 (supralegalidade dos tratados de direitos humanos).$md$,
$md$[{"pergunta": "Uma lei publicada sem cláusula de vigência entra em vigor quando?", "resposta": "Quarenta e cinco dias depois de oficialmente publicada (art. 1º da LINDB). Inclui-se o dia da publicação e o último dia do prazo, e a lei entra em vigor no dia seguinte ao término (LC 95/1998, art. 8º, §1º)."}, {"pergunta": "Repristinação e efeito repristinatório são a mesma coisa?", "resposta": "Não. A repristinação depende de previsão expressa na nova lei (art. 2º, §3º, LINDB). O efeito repristinatório decorre da declaração de inconstitucionalidade: como a lei inconstitucional é nula, ela nunca revogou validamente a anterior, que volta a valer. Na cautelar em ADI, isso está previsto no art. 11, §2º, da Lei 9.868/1999."}, {"pergunta": "Qual a diferença entre antinomia aparente e antinomia real?", "resposta": "Na antinomia aparente, o próprio ordenamento oferece um critério para resolver o conflito: hierárquico, cronológico ou da especialidade, como quando uma lei especial anterior convive com uma lei geral posterior (art. 2º, §2º, da LINDB). Na antinomia real, não há critério capaz de resolver o conflito, ou os critérios se chocam sem solução segura. Ela só se resolve pela edição de nova norma ou pela interpretação do juiz, orientada pelos arts. 4º e 5º da LINDB."}, {"pergunta": "Lei nova pode atingir contrato assinado antes dela?", "resposta": "O ato jurídico perfeito é protegido (art. 5º, XXXVI, CF e art. 6º LINDB). O STF entende que essa proteção vale inclusive contra normas de ordem pública e que mesmo os efeitos futuros de contratos antigos não podem ser alterados por lei nova (vedação à retroatividade mínima), ressalvadas normas constitucionais originárias."}, {"pergunta": "Servidor público tem direito adquirido às regras da carreira vigentes quando tomou posse?", "resposta": "Não. Para o STF, não existe direito adquirido a regime jurídico: a lei pode alterar a forma de cálculo de gratificações, adicionais e outras regras estatutárias. O que se garante é a irredutibilidade do valor nominal da remuneração (art. 37, XV, da CF)."}]$md$::jsonb,
$md$**Pegadinha 1:** "Revogada a lei revogadora, a lei revogada volta automaticamente a vigorar." **Errado!** Não existe repristinação tácita no Brasil (art. 2º, §3º, da LINDB).

**Pegadinha 2:** "No conflito entre norma especial anterior e norma geral posterior, prevalece sempre a posterior." **Falso.** Pelo metacritério, a **especialidade** prevalece sobre o critério **cronológico**.

**Pegadinha 3:** "Lacuna ontológica é a ausência de norma para o caso concreto." **Errado!** Ausência de norma é lacuna **normativa**; a **ontológica** ocorre quando a norma existe mas não corresponde mais à realidade social.

**Macete:** Bobbio = "**UCC**" (**U**nidade, **C**oerência, **C**ompletude). Lacunas de Maria Helena Diniz = "**NOA**" (**N**ormativa, **O**ntológica, **A**xiológica).$md$),

($md$b1000000-0000-4000-8000-000000000025$md$, $md$a1000000-0000-4000-8000-000000000001$md$, $md$Hermenêutica Jurídica e Interpretação da Lei$md$, $md$Teoria da Norma e Ordenamento — Hermenêutica, interpretação e aplicação, métodos clássicos, interpretação quanto à origem e ao resultado, escolas hermenêuticas, princípios de interpretação constitucional e regras especiais de interpretação$md$,
$md$## Hermenêutica, interpretação e aplicação

Os três termos são próximos, mas não sinônimos:

- **Hermenêutica:** é a **teoria científica** da interpretação. Estuda e sistematiza os princípios e métodos para determinar o sentido e o alcance das normas. O nome vem de **Hermes**, o mensageiro dos deuses gregos, que traduzia a vontade divina aos homens.
- **Interpretação:** é a **atividade prática** de revelar o sentido e o alcance de uma norma, aplicando as técnicas que a hermenêutica fornece.
- **Aplicação:** é o **enquadramento** de um caso concreto na norma interpretada (subsunção), resultando em uma decisão.

> Carlos Maximiliano resumiu a ideia: a hermenêutica é a teoria; a interpretação, a sua aplicação prática.

### O brocardo *in claris cessat interpretatio*
Durante muito tempo se disse que, sendo a lei clara, não haveria o que interpretar (*in claris cessat interpretatio*). Esse brocardo é **rejeitado** pela doutrina moderna: até para concluir que um texto é claro já se fez interpretação. Além disso, **texto e norma não se confundem**: a norma é o **sentido** que se extrai do texto pela interpretação (Friedrich Müller; no Brasil, Eros Grau e Humberto Ávila).

### O mandamento da LINDB
"Na aplicação da lei, o juiz atenderá aos **fins sociais** a que ela se dirige e às **exigências do bem comum**" (art. 5º da LINDB). O CPC repete a orientação, acrescentando a dignidade da pessoa humana, a proporcionalidade, a razoabilidade, a legalidade, a publicidade e a eficiência (art. 8º).

## Métodos (ou técnicas) clássicos de interpretação

Sistematizados por **Savigny** no século XIX, os métodos **não são excludentes**: o intérprete deve combiná-los.

1. **Gramatical (literal ou filológico):** parte do significado das **palavras** e da sintaxe do texto. É o ponto de partida, mas raramente o ponto de chegada.
2. **Lógico:** busca o sentido por meio de **raciocínios lógicos** (dedução, indução, argumento *a contrario*, *a fortiori*, *a maiori ad minus*), eliminando contradições.
3. **Sistemático:** interpreta a norma em **conjunto com o ordenamento**, considerando sua posição no código, o capítulo em que está e os princípios do sistema. "O direito não se interpreta em tiras" (Eros Grau).
4. **Histórico:** investiga o **contexto** em que a norma surgiu: projetos, exposição de motivos, debates parlamentares (*occasio legis*) e a evolução do instituto.
5. **Sociológico e teleológico:** busca a **finalidade** (*telos*) da norma e sua adaptação à realidade social atual. É o método consagrado pelo art. 5º da LINDB.
6. **Axiológico:** considera os **valores** que a norma protege (dignidade, igualdade, liberdade).

### Vontade do legislador ou vontade da lei?
- **Teoria subjetivista (*mens legislatoris*):** interpretar é descobrir a vontade do legislador histórico.
- **Teoria objetivista (*mens legis*):** a lei, uma vez promulgada, ganha vida própria e deve ser interpretada conforme seu sentido atual. Prevalece na doutrina moderna: "a lei é mais sábia que o legislador" (Radbruch).

## Classificação da interpretação

### Quanto à origem (sujeito que interpreta)
- **Autêntica (legislativa):** feita pelo **próprio órgão** que editou a norma, por meio de lei interpretativa. É obrigatória. No Direito Tributário, a lei expressamente interpretativa pode retroagir, excluída a aplicação de penalidade (art. 106, I, do CTN).
- **Judicial (jurisprudencial):** feita pelos **juízes e tribunais**. Em regra vincula as partes, mas ganhou força geral com súmulas vinculantes e precedentes obrigatórios (art. 927 do CPC).
- **Doutrinária (científica):** feita pelos **juristas**. Não obriga, mas tem grande força persuasiva.

### Quanto ao resultado (alcance)
- **Declarativa:** o texto diz exatamente o que a norma quer; o intérprete apenas declara o sentido.
- **Extensiva (ampliativa):** a lei **disse menos** do que queria (*lex minus dixit quam voluit*); o intérprete amplia o alcance das palavras.
- **Restritiva:** a lei **disse mais** do que queria (*lex plus dixit quam voluit*); o intérprete reduz o alcance.
- **Ab-rogante:** quando a norma é inaplicável por contradição insuperável com outra, o intérprete conclui que ela não pode produzir efeitos. É excepcional.

## Escolas hermenêuticas

- **Escola da Exegese (França, século XIX):** nasceu com o **Código Napoleônico** (1804). O direito se resume à **lei**; o juiz é "a boca da lei" (Montesquieu); a interpretação deve buscar a vontade do legislador. Culto ao texto legal.
- **Escola Histórica (Savigny):** o direito é produto do **espírito do povo** (*Volksgeist*), que evolui organicamente. Sistematizou os métodos gramatical, lógico, histórico e sistemático.
- **Jurisprudência dos Conceitos (Puchta):** o direito é um sistema de **conceitos** organizados em pirâmide, dos quais se deduzem as soluções por lógica formal.
- **Jurisprudência dos Interesses (Ihering na segunda fase e Philipp Heck):** a norma resolve **conflitos de interesses**; o juiz deve investigar quais interesses o legislador quis proteger. Ihering: "o fim é o criador de todo o direito".
- **Escola do Direito Livre (Kantorowicz, Ehrlich):** o juiz deve buscar a solução justa mesmo **fora ou contra a lei**, quando ela for omissa ou injusta.
- **Positivismo kelseniano:** a norma superior fornece apenas uma **moldura** com várias interpretações possíveis; escolher uma delas é um **ato de vontade** do órgão aplicador, e não apenas de conhecimento.
- **Hermenêutica filosófica (Heidegger e Gadamer):** toda compreensão parte de **pré-compreensões** e se dá num **círculo hermenêutico**; interpretar é sempre aplicar (*applicatio*). No Brasil, Lenio Streck desenvolve essa linha (Crítica Hermenêutica do Direito).

## Interpretação constitucional

Por conta da supremacia, da abertura e da carga política da Constituição, a doutrina (especialmente **Konrad Hesse** e **Canotilho**) desenvolveu princípios próprios de interpretação constitucional:

1. **Unidade da Constituição:** as normas constitucionais devem ser lidas como um **sistema harmônico**, sem hierarquia entre normas originárias (o STF não admite "normas constitucionais inconstitucionais").
2. **Efeito integrador:** deve-se privilegiar as soluções que favoreçam a **integração política e social**.
3. **Máxima efetividade (eficiência):** deve-se atribuir à norma constitucional o sentido que lhe dê **maior eficácia**, sobretudo nos direitos fundamentais.
4. **Justeza (conformidade funcional):** o intérprete não pode **subverter a repartição de funções** estabelecida pela Constituição.
5. **Concordância prática (harmonização):** havendo conflito entre bens constitucionais, busca-se uma solução que **preserve ao máximo** cada um, sem sacrificar totalmente nenhum.
6. **Força normativa da Constituição (Hesse):** a Constituição tem força própria para conformar a realidade; deve-se dar preferência às soluções que a atualizem e a tornem permanente.
7. **Interpretação conforme a Constituição:** entre os sentidos possíveis de uma norma infraconstitucional, escolhe-se aquele compatível com a Constituição. É também técnica de decisão no controle de constitucionalidade (Lei 9.868/1999, art. 28, parágrafo único).

## Regras especiais de interpretação no ordenamento

- **Direito Civil:**
  - os negócios jurídicos devem ser interpretados conforme a **boa-fé** e os **usos do lugar** de sua celebração (art. 113 do CC; os §§1º e 2º, incluídos pela Lei 13.874/2019, detalham os critérios);
  - nas declarações de vontade, atende-se mais à **intenção** nelas consubstanciada do que ao sentido literal da linguagem (art. 112);
  - os negócios jurídicos **benéficos** e a **renúncia** interpretam-se **estritamente** (art. 114);
  - nos contratos de **adesão**, cláusulas ambíguas ou contraditórias interpretam-se em favor do **aderente** (art. 423).
- **Direito do Consumidor:** as cláusulas contratuais serão interpretadas de maneira **mais favorável ao consumidor** (art. 47 do CDC).
- **Direito Penal:** é vedada a **analogia** em prejuízo do réu (*in malam partem*), mas admite-se a **interpretação analógica** quando a própria lei a autoriza, com uma fórmula casuística seguida de uma genérica (ex.: "ou outro meio insidioso ou cruel", art. 121, §2º, III, do CP).
- **Direito Tributário (CTN):**
  - interpreta-se **literalmente** a legislação que disponha sobre suspensão ou exclusão do crédito, outorga de **isenção** e dispensa de obrigações acessórias (art. 111);
  - a lei que define infrações ou comina penalidades interpreta-se da maneira **mais favorável ao acusado**, em caso de dúvida (art. 112).
- **Direito do Trabalho:** na dúvida sobre o sentido da norma, adota-se a interpretação **mais favorável ao trabalhador** (*in dubio pro operario*).

## Brocardos úteis (e seus limites)

- *Ubi lex non distinguit, nec nos distinguere debemus*: onde a lei não distingue, não cabe ao intérprete distinguir.
- *Exceptiones sunt strictissimae interpretationis*: as exceções interpretam-se restritivamente.
- *Lex specialis derogat legi generali*: a lei especial afasta a geral.
- *Ubi eadem ratio, ibi eadem legis dispositio*: onde há a mesma razão, aplica-se a mesma disposição (fundamento da analogia).

Brocardos são **ferramentas auxiliares**: nenhum deles substitui a análise sistemática e teleológica do caso concreto.

## Esquema de revisão

- Hermenêutica é a teoria; interpretação é a atividade; aplicação é o enquadramento no caso.
- *In claris cessat interpretatio* é rejeitado: todo texto exige interpretação.
- Métodos: gramatical, lógico, sistemático, histórico, sociológico/teleológico (art. 5º da LINDB) e axiológico, sempre combinados.
- Origem: autêntica (legislador), judicial e doutrinária. Resultado: declarativa, extensiva, restritiva e ab-rogante.
- Escolas: Exegese, Histórica, Conceitos, Interesses, Direito Livre, Kelsen (moldura) e hermenêutica filosófica.
- Interpretação constitucional: unidade, efeito integrador, máxima efetividade, justeza, concordância prática, força normativa e interpretação conforme.
- Regras especiais: isenção literal (CTN, art. 111); penalidade pró-acusado (art. 112); adesão pró-aderente (CC, art. 423); consumidor (CDC, art. 47); Penal admite interpretação analógica, não analogia *in malam partem*.$md$,
$md$LINDB (Decreto-Lei 4.657/1942): art. 4º (integração) e art. 5º (fins sociais e bem comum).
CPC/2015: art. 8º (critérios de aplicação do ordenamento); art. 489, §2º (fundamentação na colisão de normas); art. 927 (precedentes).
Código Civil: arts. 112, 113 (com §§1º e 2º incluídos pela Lei 13.874/2019), 114 e 423.
CDC (Lei 8.078/1990): art. 47.
Código Penal: art. 1º (legalidade); art. 121, §2º, III (exemplo de interpretação analógica).
CTN (Lei 5.172/1966): art. 106, I (lei interpretativa); arts. 107 a 112 (interpretação e integração da legislação tributária).
Lei 9.868/1999: art. 28, parágrafo único (interpretação conforme a Constituição).$md$,
$md$[{"pergunta": "Interpretação extensiva e analogia são a mesma coisa?", "resposta": "Não. Na interpretação extensiva existe norma para o caso, mas o texto disse menos do que pretendia, e o intérprete apenas amplia o alcance das palavras. Na analogia não existe norma: há lacuna, e aplica-se a regra prevista para um caso semelhante. No Direito Penal a diferença é decisiva, porque a analogia contra o réu é proibida."}, {"pergunta": "Qual a diferença entre interpretação analógica e analogia no Direito Penal?", "resposta": "A interpretação analógica é autorizada pela própria lei, que traz uma enumeração casuística seguida de uma fórmula genérica, como no homicídio qualificado por veneno, fogo, explosivo, asfixia, tortura 'ou outro meio insidioso ou cruel' (art. 121, §2º, III, do CP). É admitida inclusive contra o réu. A analogia é forma de integração de lacuna e, no Penal, só é admitida em favor do réu (in bonam partem)."}, {"pergunta": "A interpretação autêntica é sempre feita por lei?", "resposta": "Na acepção técnica, sim: é a interpretação feita pelo próprio órgão que editou a norma, por meio de outra norma da mesma hierarquia, como uma lei interpretativa. Ela vincula a todos. Exposições de motivos e debates parlamentares não são interpretação autêntica: servem apenas como elementos da interpretação histórica."}, {"pergunta": "Como se interpreta uma isenção tributária?", "resposta": "Literalmente. O art. 111 do CTN determina interpretação literal da legislação que disponha sobre suspensão ou exclusão do crédito tributário, outorga de isenção e dispensa de obrigações acessórias. Por isso, não se pode estender uma isenção por analogia ou interpretação extensiva a situações não previstas. A jurisprudência admite, porém, a interpretação teleológica dentro do texto, para não chegar a resultados absurdos."}, {"pergunta": "O que é o princípio da concordância prática?", "resposta": "É o princípio de interpretação constitucional segundo o qual, havendo conflito entre bens jurídicos constitucionais (por exemplo, liberdade de imprensa e intimidade), o intérprete deve buscar uma solução que preserve ao máximo cada um deles, sem sacrificar totalmente nenhum. Também é chamado de princípio da harmonização e está ligado à técnica de ponderação."}]$md$::jsonb,
$md$**Pegadinha 1:** "Pelo brocardo *in claris cessat interpretatio*, a lei clara dispensa interpretação." **Errado!** A doutrina moderna rejeita o brocardo: até a conclusão de que o texto é claro decorre de interpretação.

**Pegadinha 2:** "A interpretação analógica é vedada no Direito Penal por violar a legalidade." **Falso.** Vedada é a **analogia** *in malam partem*; a **interpretação analógica**, autorizada pelo próprio tipo penal, é admitida.

**Pegadinha 3:** "A isenção tributária comporta interpretação extensiva para atender à finalidade da lei." **Errado!** O art. 111 do CTN exige interpretação **literal**.

**Macete:** métodos clássicos = "**GLoSHiSTe**" (Gramatical, Lógico, Sistemático, Histórico, Sociológico/Teleológico). Resultado: lei disse **menos** → **extensiva**; disse **mais** → **restritiva**.$md$),

($md$b1000000-0000-4000-8000-000000000026$md$, $md$a1000000-0000-4000-8000-000000000001$md$, $md$Relação Jurídica, Direito Subjetivo, Direito Potestativo, Dever Jurídico e Direito Adquirido$md$, $md$Teoria da Norma e Ordenamento — Elementos da relação jurídica, teorias do direito subjetivo, pretensão, direito potestativo e sujeição, dever jurídico, ônus, faculdade, expectativa de direito e direito adquirido$md$,
$md$## Relação jurídica

Relação jurídica é o **vínculo entre duas ou mais pessoas, ou entre uma pessoa e um bem, que o Direito reconhece e ao qual atribui efeitos jurídicos**. Nem toda relação social é jurídica: uma amizade não é; um contrato de locação é.

Para Miguel Reale, a relação jurídica exige dois requisitos: uma **relação intersubjetiva** (vínculo entre pessoas) e que esse vínculo corresponda a uma **hipótese normativa**, de modo que dele derivem consequências obrigatórias.

### Elementos
1. **Sujeitos:**
   - **ativo:** o titular do direito, que pode exigir o comportamento;
   - **passivo:** quem deve cumprir o dever correspondente.
   Podem ser pessoas naturais ou jurídicas. Em muitas relações, as duas partes são ao mesmo tempo credoras e devedoras (contratos bilaterais).
2. **Objeto:**
   - **imediato:** a **prestação** (dar, fazer ou não fazer);
   - **mediato:** o **bem** sobre o qual recai a prestação (o imóvel, o dinheiro).
3. **Fato propulsor (fato jurídico):** o acontecimento que faz nascer, modificar ou extinguir a relação (um contrato, um ato ilícito, o nascimento).
4. **Proteção jurídica:** a garantia de que o Estado assegurará o cumprimento, inclusive coercitivamente (ação judicial).

### Relações de direito pessoal x real
- **Pessoal (obrigacional):** vincula sujeitos **determinados**; é **relativa** (*inter partes*). Ex.: o credor só pode exigir o pagamento do devedor.
- **Real:** vincula o titular a uma **coisa**, com dever geral de abstenção de **todos** (sujeito passivo universal); é **absoluta** (*erga omnes*). Ex.: a propriedade.

## Direito objetivo x direito subjetivo

- **Direito objetivo (*norma agendi*):** o conjunto de normas jurídicas que regem a vida em sociedade.
- **Direito subjetivo (*facultas agendi*):** o **poder** que a ordem jurídica confere a alguém para agir e exigir de outrem determinado comportamento, em defesa de seu interesse.

Os dois são faces da mesma moeda: o direito subjetivo nasce do direito objetivo e existe porque a norma o assegura.

### Teorias sobre a natureza do direito subjetivo
1. **Teoria da vontade (Savigny e Windscheid):** o direito subjetivo é um **poder da vontade** reconhecido pela ordem jurídica. Crítica: incapazes e nascituros têm direitos sem ter vontade juridicamente relevante.
2. **Teoria do interesse (Ihering):** o direito subjetivo é o **interesse juridicamente protegido**. Tem um elemento substancial (o interesse) e um formal (a proteção, a ação). Crítica: há interesses protegidos que não são direitos subjetivos (como o benefício reflexo de uma lei tarifária).
3. **Teorias mistas ou ecléticas (Jellinek):** o direito subjetivo é o **interesse protegido** que dá a alguém a **possibilidade de agir** (poder da vontade). É a posição dominante.
4. **Teorias negativistas:** **Kelsen** reduz o direito subjetivo ao reflexo de um dever jurídico ou à possibilidade de pôr em movimento a sanção; **Duguit** substitui a noção por **situações jurídicas** subjetivas e objetivas.

### Pretensão
**Violado o direito, nasce para o titular a pretensão**, que se extingue pela prescrição (art. 189 do CC). A pretensão é o **poder de exigir** de outrem uma prestação. Daí a ligação entre **direitos subjetivos prestacionais, pretensão e prescrição**.

### Classificação dos direitos subjetivos
- **Absolutos** (oponíveis a todos: propriedade, direitos da personalidade) x **relativos** (oponíveis a pessoa determinada: crédito).
- **Patrimoniais** (apreciáveis economicamente) x **extrapatrimoniais** (vida, honra, imagem).
- **Transmissíveis** x **intransmissíveis** (os personalíssimos, como os direitos da personalidade, art. 11 do CC).
- **Principais** x **acessórios** (a fiança acompanha o crédito).
- **Renunciáveis** x **irrenunciáveis**.

## Direito potestativo

Expressão difundida por **Chiovenda**: é o poder de **alterar unilateralmente a esfera jurídica de outra pessoa**, que fica em **estado de sujeição**, sem que dela se exija qualquer prestação.

- Não há **dever** correspondente: o outro não precisa fazer nada, apenas **suporta** os efeitos.
- Por isso, o direito potestativo **não pode ser violado** e **não gera pretensão**; logo, não se sujeita à **prescrição**. Quando a lei fixa prazo para exercê-lo, o prazo é **decadencial**.
- É exercido por **ações constitutivas** (positivas ou negativas) ou por simples declaração.

Exemplos:
- revogar um mandato (art. 682, I, do CC);
- anular um negócio jurídico por vício do consentimento (prazo decadencial de 4 anos, art. 178);
- pedir o **divórcio**: desde a **EC 66/2010**, o divórcio é direito potestativo, que independe de prazo ou de culpa e não pode ser impedido pelo outro cônjuge;
- denunciar (resilir) um contrato por prazo indeterminado;
- exercer o direito de preferência.

## Dever jurídico, obrigação, ônus e sujeição

- **Dever jurídico:** a necessidade de observar determinado comportamento imposto pela norma, sob pena de **sanção**. É o correlato do direito subjetivo. Pode ser **genérico** (dever de todos de não lesar ninguém, *neminem laedere*) ou **específico**.
- **Obrigação (em sentido técnico):** é a espécie de dever jurídico de natureza **patrimonial**, em que o devedor deve uma prestação a um credor determinado.
- **Ônus:** é o comportamento que alguém deve adotar **no próprio interesse**, para obter uma vantagem ou evitar uma desvantagem. Seu descumprimento **não é ilícito** nem gera sanção, apenas a perda da vantagem. Exemplos: o **ônus da prova** (art. 373 do CPC), o ônus de registrar o título para ter a propriedade do imóvel, o ônus de contestar.
- **Estado de sujeição:** a posição de quem suporta o exercício de um direito potestativo.
- **Faculdade jurídica:** a possibilidade de agir contida no próprio direito subjetivo (o proprietário tem as faculdades de usar, gozar e dispor). Não é um direito autônomo.

## Expectativa de direito e direito adquirido

### Expectativa de direito
É a **esperança** de adquirir um direito, ainda **não incorporada** ao patrimônio do titular porque falta algum requisito. Ex.: o servidor que ainda não completou o tempo para se aposentar tem mera expectativa. A expectativa **não é protegida** contra lei nova.

### Direito adquirido
Conforme a LINDB, consideram-se adquiridos os direitos que o seu titular, ou alguém por ele, **possa exercer**, como aqueles cujo começo do exercício tenha **termo prefixo** ou **condição preestabelecida inalterável** a arbítrio de outrem (art. 6º, §2º). A Constituição protege o direito adquirido, o **ato jurídico perfeito** e a **coisa julgada** contra a lei nova (art. 5º, XXXVI).

A noção clássica vem de **Gabba**: direito adquirido é o que já se incorporou ao patrimônio do titular, por ter ocorrido o fato idôneo a produzi-lo, segundo a lei vigente ao tempo desse fato, ainda que não tenha sido exercido.

Pontos de jurisprudência:
- **Aposentadoria:** os proventos regulam-se pela lei vigente ao tempo em que o servidor reuniu os requisitos necessários (**Súmula 359 do STF**, *tempus regit actum*). Quem preencheu todos os requisitos antes de uma reforma previdenciária tem direito adquirido às regras antigas, mesmo que só peça a aposentadoria depois.
- **Não há direito adquirido a regime jurídico** (ex.: forma de cálculo de vantagens de servidores), garantida a irredutibilidade nominal da remuneração.
- **Não há direito adquirido contra a Constituição originária**, que pode desconstituir situações anteriores.

### Graus de retroatividade (Matos Peixoto)
- **Máxima (restitutória):** a lei nova atinge atos já consumados e efeitos já produzidos (ex.: desfaz pagamentos já feitos).
- **Média:** atinge efeitos **pendentes** de atos anteriores, vencidos mas ainda não cumpridos (ex.: prestações vencidas e não pagas).
- **Mínima (temperada):** atinge apenas os **efeitos futuros** de atos anteriores (ex.: prestações que vencerão depois da lei nova).

O **STF** entende que a garantia do art. 5º, XXXVI, impede **todos os graus** de retroatividade em relação a contratos anteriores, inclusive a mínima, mesmo diante de normas de ordem pública (**ADI 493**). A Constituição originária, porém, pode ter retroatividade mínima (ex.: o art. 17 do ADCT sobre remunerações em desacordo com a Constituição).

## Abuso de direito

Também comete **ato ilícito** o titular de um direito que, ao exercê-lo, excede **manifestamente** os limites impostos pelo seu **fim econômico ou social**, pela **boa-fé** ou pelos **bons costumes** (art. 187 do CC). A responsabilidade é **objetiva**: independe de culpa (Enunciado 37 da I Jornada de Direito Civil). O direito subjetivo, portanto, não é absoluto: tem função social.

## Esquema de revisão

- Relação jurídica: sujeitos, objeto (imediato e mediato), fato propulsor e proteção jurídica.
- Direito objetivo é *norma agendi*; direito subjetivo é *facultas agendi*.
- Teorias: vontade (Windscheid), interesse (Ihering), mista (Jellinek) e negativistas (Kelsen e Duguit).
- Violado o direito, nasce a pretensão, que prescreve (art. 189 do CC).
- Direito potestativo: sujeição, sem dever correspondente, não gera pretensão; prazos decadenciais.
- Ônus: comportamento no próprio interesse; descumpri-lo não é ilícito.
- Direito adquirido x expectativa: art. 6º, §2º, da LINDB; Súmula 359 do STF; sem direito adquirido a regime jurídico.
- STF veda até a retroatividade mínima sobre contratos (ADI 493); abuso de direito é ilícito objetivo (art. 187).$md$,
$md$CF/88: art. 5º, XXXVI (direito adquirido, ato jurídico perfeito e coisa julgada); art. 226, §6º (divórcio — EC 66/2010); ADCT, art. 17.
LINDB (Decreto-Lei 4.657/1942): art. 6º, caput e §§1º a 3º.
Código Civil: art. 11 (direitos da personalidade); art. 178 (decadência para anular); art. 187 (abuso de direito); art. 189 (pretensão); art. 682, I (revogação do mandato).
CPC/2015: art. 373 (ônus da prova).
Súmula 359 do STF.
STF: ADI 493 (vedação de retroatividade mínima sobre contratos).
Enunciado 37 da I Jornada de Direito Civil (CJF).$md$,
$md$[{"pergunta": "Qual a diferença entre direito subjetivo e direito potestativo?", "resposta": "No direito subjetivo, ao poder do titular corresponde um dever de outra pessoa de realizar uma prestação (pagar, entregar, fazer). Se o dever for descumprido, há violação, nasce a pretensão e corre a prescrição. No direito potestativo, o titular altera sozinho a esfera jurídica de outrem, que fica apenas sujeito aos efeitos, sem dever de prestar nada. Por isso não há violação nem pretensão, e os prazos para exercê-lo são decadenciais."}, {"pergunta": "Ônus da prova é um dever?", "resposta": "Não. Ônus é um encargo que a parte assume no próprio interesse: se não provar o fato que alega, não comete ilícito nem sofre sanção, apenas corre o risco de perder a causa. O dever jurídico, ao contrário, é imposto no interesse de outrem e seu descumprimento gera sanção. Por isso se diz que o ônus é um imperativo do próprio interesse."}, {"pergunta": "Quem completou os requisitos para se aposentar antes de uma reforma pode se aposentar pelas regras antigas depois dela?", "resposta": "Sim. Nesse caso há direito adquirido: os requisitos foram preenchidos sob a lei anterior, e o direito já se incorporou ao patrimônio, ainda que não exercido (art. 6º, §2º, da LINDB e Súmula 359 do STF). Quem ainda não havia preenchido todos os requisitos tinha mera expectativa de direito e fica sujeito às novas regras, observadas as eventuais regras de transição."}, {"pergunta": "O divórcio pode ser impedido pelo outro cônjuge?", "resposta": "Não. Desde a EC 66/2010, que deu nova redação ao art. 226, §6º, da CF, o divórcio é um direito potestativo: basta a vontade de um dos cônjuges, sem prazo mínimo de casamento nem discussão de culpa. O outro cônjuge fica em estado de sujeição e pode discutir apenas questões acessórias, como partilha, guarda e alimentos."}, {"pergunta": "O que é retroatividade mínima e por que o STF a veda nos contratos?", "resposta": "Retroatividade mínima é a aplicação da lei nova apenas aos efeitos futuros de atos celebrados antes dela, como as prestações de um contrato que vencerão depois da nova lei. O STF entende que mesmo esse grau ofende o ato jurídico perfeito protegido pelo art. 5º, XXXVI, da CF, inclusive quando a lei nova é de ordem pública (ADI 493). Por isso os contratos continuam regidos pela lei do tempo de sua celebração."}]$md$::jsonb,
$md$**Pegadinha 1:** "O direito potestativo, quando violado, gera pretensão sujeita a prescrição." **Errado!** Direito potestativo **não pode ser violado** nem gera pretensão; seus prazos são **decadenciais**.

**Pegadinha 2:** "Para a teoria da vontade, de Ihering, direito subjetivo é o interesse juridicamente protegido." **Falso.** A teoria da **vontade** é de **Windscheid** (e Savigny); Ihering formulou a teoria do **interesse**.

**Pegadinha 3:** "Normas de ordem pública podem atingir os efeitos futuros de contratos anteriores." **Errado!** Para o STF, nem a retroatividade **mínima** é admitida (ADI 493).

**Macete:** direito subjetivo ↔ **dever** ↔ **pretensão** ↔ **prescrição**; direito potestativo ↔ **sujeição** ↔ **decadência**. "**Sub**jetivo **pres**creve; **Pot**estativo **dec**ai"$md$),

($md$b1000000-0000-4000-8000-000000000027$md$, $md$a1000000-0000-4000-8000-000000000013$md$, $md$Elementos Constitutivos, Formas de Estado e Formas de Governo$md$, $md$Estado, Poder e Governo — Conceito e origem do Estado, teorias contratualistas, povo, população e nação, território, soberania e finalidade, Estado unitário, federação e confederação, federalismo brasileiro, monarquia e república$md$,
$md$## O que é o Estado

O Estado é a **sociedade política organizada**, dotada de **poder soberano**, que se exerce sobre um **povo** fixado em determinado **território**, para a realização do **bem comum**. A definição mais repetida no Brasil é a de **Dalmo de Abreu Dallari**: o Estado é "a ordem jurídica soberana que tem por fim o bem comum de um povo situado em determinado território".

Outras definições importantes:
- **Max Weber:** o Estado é a comunidade humana que, dentro de determinado território, reivindica com êxito o **monopólio do uso legítimo da força física**.
- **Hans Kelsen:** o Estado é a **personificação da ordem jurídica** nacional; Estado e Direito se identificam.
- **Georg Jellinek:** autor da clássica **teoria dos três elementos** (povo, território e poder soberano).

A expressão "Estado" (*lo stato*) foi consagrada por **Maquiavel**, em *O Príncipe* (1513): "Todos os Estados, todos os domínios que tiveram e têm poder sobre os homens são Estados e são ou repúblicas ou principados".

## Origem do Estado

### Teorias da formação originária
- **Origem familiar (patriarcal):** o Estado seria a ampliação da família, sob a autoridade do patriarca.
- **Origem pela força (violenta):** o Estado nasceria da dominação de um grupo mais forte sobre os mais fracos (Oppenheimer; em outra chave, a leitura marxista do Estado como instrumento da classe dominante).
- **Origem econômica:** o Estado surgiria para organizar a produção e proteger a propriedade.
- **Origem natural (Aristóteles):** o homem é um **animal político** (*zoon politikon*), e a pólis é o desenvolvimento natural das associações humanas.

### Contratualistas
Para os contratualistas, o Estado nasce de um **pacto** entre os indivíduos, que abandonam o **estado de natureza** e criam a sociedade política:
- **Thomas Hobbes (*Leviatã*, 1651):** no estado de natureza há a "guerra de todos contra todos" e "o homem é o lobo do homem" (*homo homini lupus*). Os indivíduos transferem seus direitos a um soberano **absoluto**, em troca de segurança.
- **John Locke (*Segundo Tratado sobre o Governo*, 1689):** o estado de natureza é relativamente pacífico, mas inseguro. O pacto cria um governo **limitado**, para proteger os **direitos naturais** (vida, liberdade e propriedade). Se o governo os violar, o povo tem **direito de resistência**. É a base do liberalismo.
- **Jean-Jacques Rousseau (*Do Contrato Social*, 1762):** o homem nasce bom e livre, mas a sociedade o corrompe. O pacto cria a **vontade geral**, expressão da soberania **popular**, que é inalienável e indivisível. Inspira a democracia direta.

## Elementos constitutivos do Estado

A doutrina tradicional aponta três elementos essenciais (**povo, território e soberania**); muitos autores acrescentam a **finalidade** e o **governo** como elementos.

### 1. Povo (elemento humano)
É o **conjunto de pessoas** que mantêm com o Estado um **vínculo jurídico-político** de **nacionalidade**. Não confunda:
- **População:** conceito **demográfico** e numérico: todas as pessoas que estão no território em dado momento, inclusive estrangeiros e apátridas.
- **Nação:** conceito **sociológico e cultural**: comunidade unida por laços de origem, língua, tradições, religião e sentimento de pertencimento. Pode haver nação sem Estado (os curdos) e Estado com várias nações (Estados plurinacionais, como a Bolívia).
- **Cidadãos:** os nacionais no **gozo dos direitos políticos** (para a Ciência Política e o Direito Constitucional brasileiro, cidadania em sentido estrito está ligada ao alistamento eleitoral).

### 2. Território (elemento material ou geográfico)
É o **limite espacial** dentro do qual o Estado exerce sua soberania. Abrange:
- o **solo** e o **subsolo**;
- as **águas interiores** (rios, lagos);
- o **mar territorial**, que no Brasil tem **12 milhas marítimas** (Lei 8.617/1993);
- o **espaço aéreo** sobrejacente.

O Brasil também tem uma **zona contígua** (de 12 a 24 milhas), uma **zona econômica exclusiva** (até 200 milhas) e direitos de soberania sobre a **plataforma continental** para exploração de recursos naturais (Lei 8.617/1993; art. 20, V e VI, da CF). Para fins penais, consideram-se extensão do território as embarcações e aeronaves brasileiras públicas ou a serviço do governo, onde quer que estejam (art. 5º, §1º, do CP).

### 3. Soberania (elemento formal ou político)
É o **poder supremo** do Estado. O conceito foi sistematizado por **Jean Bodin** (*Os Seis Livros da República*, 1576): a soberania é o poder **absoluto e perpétuo** de uma república.
- **Soberania interna:** supremacia do poder estatal sobre todos os outros poderes dentro do território.
- **Soberania externa:** **independência** em relação aos demais Estados, em condição de **igualdade** na ordem internacional.
- **Características (Dallari):** una, indivisível, inalienável e imprescritível.

Na CF/88, a soberania é **fundamento** da República (art. 1º, I), e "todo o poder emana do povo" (art. 1º, parágrafo único). Hoje se fala em **soberania relativizada** pela integração internacional (tratados, cortes internacionais, blocos econômicos).

### 4. Finalidade
O Estado não é um fim em si mesmo: existe para alcançar o **bem comum**, entendido como o conjunto de condições que permitem o desenvolvimento integral da pessoa humana. No Brasil, os **objetivos fundamentais** estão no art. 3º da CF (construir uma sociedade livre, justa e solidária; garantir o desenvolvimento nacional; erradicar a pobreza; promover o bem de todos).

## Formas de Estado

A **forma de Estado** diz respeito à **distribuição territorial do poder político**: se há um único centro de poder ou vários.

### 1. Estado unitário
Existe **um só centro** de poder político, que edita as leis para todo o território.
- **Unitário puro (centralizado):** toda decisão é tomada pelo poder central (modelo teórico).
- **Unitário descentralizado administrativamente:** o poder central cria órgãos ou entes regionais que apenas **executam** decisões (a França é o exemplo clássico; o Brasil Império, de 1824, também era unitário).
- **Unitário descentralizado política e administrativamente (Estado regional ou autonômico):** as regiões têm alguma **autonomia legislativa**, concedida pelo poder central (Itália e Espanha).

### 2. Estado federal (federação)
É a união de entes dotados de **autonomia política**, sob uma **Constituição** comum, sem direito de separação. Surgiu com a **Constituição dos Estados Unidos de 1787**.

Características:
- **Descentralização política:** os entes têm competências legislativas próprias, fixadas na Constituição.
- **Autonomia** (auto-organização, autogoverno, autolegislação e autoadministração), mas **soberania** apenas do Estado federal.
- **Indissolubilidade:** **não há direito de secessão**.
- **Constituição rígida** como fundamento jurídico.
- **Participação** dos entes na vontade nacional (no Brasil, pelo **Senado**, que representa os Estados, art. 46).
- Um **órgão guardião** da Constituição (no Brasil, o STF), que resolve conflitos federativos (art. 102, I, f).
- Possibilidade de **intervenção** federal excepcional (arts. 34 a 36).

Quanto à formação:
- **Por agregação (centrípeta):** Estados soberanos abrem mão da soberania e se unem (Estados Unidos).
- **Por segregação (centrífuga):** um Estado unitário se descentraliza (o **Brasil**, a partir da **Proclamação da República**, em 1889, e da Constituição de 1891).

### 3. Confederação
É a **união de Estados soberanos** por meio de um **tratado internacional**, para fins comuns (defesa, comércio). Os Estados **mantêm a soberania** e têm, em regra, **direito de secessão**. Exemplo histórico: os Estados Unidos entre 1781 e 1787 (Artigos da Confederação). Não confunda com a Confederação Helvética, nome histórico da Suíça, que hoje é uma federação.

### O federalismo brasileiro
- **Forma federativa:** a República Federativa do Brasil é formada pela **união indissolúvel** dos Estados, Municípios e Distrito Federal (art. 1º). A organização político-administrativa compreende **União, Estados, DF e Municípios**, todos **autônomos** (art. 18).
- **Federalismo de três níveis (tridimensional):** o Brasil inclui os **Municípios** como entes federativos, peculiaridade da CF/88.
- **Federalismo cooperativo:** há **competências comuns** (art. 23) e **concorrentes** (art. 24), além da repartição de receitas tributárias.
- **Cláusula pétrea:** não será objeto de deliberação proposta de emenda tendente a abolir a **forma federativa de Estado** (art. 60, §4º, I).
- **Territórios federais** não são entes federativos: integram a União (art. 18, §2º). Hoje não existe nenhum.

## Formas de governo

A **forma de governo** responde a **como o poder é exercido e transmitido** e qual a relação entre governantes e governados.

### Classificações históricas
- **Aristóteles:** formas **puras** (visam ao bem comum) e **impuras** (visam ao interesse dos governantes), conforme o número de governantes:
  - governo de **um**: **monarquia** (pura) e **tirania** (impura);
  - de **poucos**: **aristocracia** (pura) e **oligarquia** (impura);
  - de **muitos**: **politeia** ou república (pura) e **democracia**, no sentido de demagogia (impura).
- **Maquiavel:** os Estados são **repúblicas** ou **principados**.
- **Montesquieu:** **república** (democrática ou aristocrática), **monarquia** (governo de um só, segundo leis fixas) e **despotismo** (governo de um só, sem leis, pelo arbítrio).

### Monarquia x República (classificação moderna)

**Monarquia:**
- **vitaliciedade:** o monarca governa enquanto viver ou até abdicar;
- **hereditariedade:** a sucessão segue a linha familiar;
- **irresponsabilidade:** o monarca não responde politicamente (*the king can do no wrong*).
- Pode ser **absoluta** (poder concentrado no rei) ou **constitucional** (limitada por uma Constituição; no modelo parlamentarista, "o rei reina, mas não governa").

**República** (*res publica*, coisa pública):
- **eletividade:** os governantes são escolhidos pelo povo;
- **temporariedade:** os mandatos têm prazo certo;
- **responsabilidade:** os governantes respondem por seus atos (no Brasil, inclusive por crime de responsabilidade, art. 85).

### A república no Brasil
- O Brasil adotou a **República** em 15 de novembro de 1889.
- O **plebiscito de 1993**, previsto no art. 2º do ADCT, confirmou a **república** (contra a monarquia) e o **presidencialismo** (contra o parlamentarismo).
- A forma republicana **não está** entre as cláusulas pétreas expressas do art. 60, §4º (que protege a forma **federativa**). A doutrina majoritária entende que, após o plebiscito de 1993, ela é **cláusula pétrea implícita**, e a forma republicana também é **princípio constitucional sensível**, cuja violação autoriza intervenção federal (art. 34, VII, a).

## Esquema de revisão

- Estado = povo + território + soberania (+ finalidade); Dallari: ordem jurídica soberana voltada ao bem comum.
- Contratualistas: Hobbes (absoluto, segurança), Locke (limitado, direitos naturais) e Rousseau (vontade geral).
- Povo (vínculo jurídico de nacionalidade) ≠ população (dado numérico) ≠ nação (laço cultural).
- Soberania (Bodin): interna (supremacia) e externa (independência); fundamento da República (art. 1º, I).
- Formas de Estado: unitário, federal (autonomia, sem secessão) e confederação (soberania e secessão).
- Brasil: federação por segregação (1889), de três níveis, cooperativa; forma federativa é cláusula pétrea (art. 60, §4º, I).
- Monarquia: vitaliciedade, hereditariedade e irresponsabilidade; República: eletividade, temporariedade e responsabilidade.
- Plebiscito de 1993 manteve república e presidencialismo (art. 2º do ADCT).$md$,
$md$CF/88: art. 1º, caput, I e parágrafo único (forma federativa, soberania e soberania popular); art. 3º (objetivos fundamentais); art. 18 (organização político-administrativa e territórios); art. 20, V e VI (plataforma continental e mar territorial como bens da União); arts. 23 e 24 (competências comuns e concorrentes); arts. 34 a 36 (intervenção; art. 34, VII, a — forma republicana); art. 46 (Senado como representação dos Estados); art. 60, §4º, I (forma federativa como cláusula pétrea); art. 85 (crimes de responsabilidade); art. 102, I, f (conflitos federativos).
ADCT: art. 2º (plebiscito de 1993 sobre forma e sistema de governo).
Lei 8.617/1993 (mar territorial de 12 milhas, zona contígua, zona econômica exclusiva e plataforma continental).
Código Penal: art. 5º, §1º (território por extensão).$md$,
$md$[{"pergunta": "Qual a diferença entre povo, população e nação?", "resposta": "Povo é o conjunto de pessoas ligadas ao Estado pelo vínculo jurídico-político da nacionalidade. População é um conceito demográfico: todas as pessoas que estão no território num dado momento, incluindo estrangeiros e apátridas. Nação é um conceito sociológico e cultural: uma comunidade unida por origem, língua, tradições e sentimento de pertencimento, que pode existir sem Estado próprio."}, {"pergunta": "Os Estados-membros da federação brasileira são soberanos?", "resposta": "Não. Na federação, apenas o Estado federal (a República Federativa do Brasil) é soberano. Os entes federativos (União, Estados, DF e Municípios) têm autonomia: capacidade de auto-organização, autogoverno, autolegislação e autoadministração, nos limites da Constituição (art. 18). Por isso não têm direito de secessão, e a união é indissolúvel (art. 1º)."}, {"pergunta": "A forma republicana de governo é cláusula pétrea?", "resposta": "Não expressamente: o art. 60, §4º, I, protege a forma federativa de Estado, e não a forma republicana de governo. Porém, a doutrina majoritária sustenta que, após o plebiscito de 1993 (art. 2º do ADCT), em que o povo escolheu a república, ela se tornou cláusula pétrea implícita. Além disso, a forma republicana é princípio constitucional sensível, cuja violação por Estado-membro autoriza intervenção federal (art. 34, VII, a)."}, {"pergunta": "Qual a diferença entre federação por agregação e por segregação?", "resposta": "Na federação por agregação (centrípeta), Estados soberanos abrem mão da soberania e se unem num novo Estado federal, como ocorreu com os Estados Unidos em 1787. Na federação por segregação (centrífuga), um Estado unitário se descentraliza politicamente e cria entes autônomos, como ocorreu no Brasil com a Proclamação da República, em 1889, transformando as províncias do Império em Estados."}, {"pergunta": "Qual a diferença entre a visão de Hobbes e a de Locke sobre o Estado?", "resposta": "Para Hobbes (Leviatã), o estado de natureza é de guerra de todos contra todos, e os indivíduos transferem seus direitos a um soberano absoluto em troca de segurança; não há direito de resistência. Para Locke (Segundo Tratado sobre o Governo), o estado de natureza é relativamente pacífico, e o Estado é criado para proteger direitos naturais (vida, liberdade e propriedade); o governo é limitado, e o povo pode resistir se ele violar esses direitos."}]$md$::jsonb,
$md$**Pegadinha 1:** "A forma republicana de governo é cláusula pétrea expressa no art. 60, §4º, da CF." **Errado!** A cláusula pétrea expressa é a forma **federativa de Estado**; a forma republicana é, no máximo, cláusula pétrea **implícita** e princípio sensível (art. 34, VII, a).

**Pegadinha 2:** "Na confederação, os Estados perdem a soberania e não podem se separar." **Falso.** Na **confederação** os Estados **mantêm a soberania** e, em regra, podem se separar; quem perde a soberania são os entes da **federação**.

**Pegadinha 3:** "População e povo são conceitos equivalentes." **Errado!** **Povo** é vínculo jurídico de nacionalidade; **população** é conceito numérico, que inclui estrangeiros.

**Macete:** monarquia = "**VHI**" (**V**italiciedade, **H**ereditariedade, **I**rresponsabilidade); república = "**ETR**" (**E**letividade, **T**emporariedade, **R**esponsabilidade). Elementos do Estado = "**PoTeSo**" (**Po**vo, **Te**rritório, **So**berania).$md$),

($md$b1000000-0000-4000-8000-000000000028$md$, $md$a1000000-0000-4000-8000-000000000013$md$, $md$Sistemas de Governo e Regimes Políticos$md$, $md$Estado, Poder e Governo — Presidencialismo, parlamentarismo, semipresidencialismo e sistema diretorial, experiência brasileira, democracia direta, representativa e semidireta, plebiscito, referendo e iniciativa popular, autoritarismo e totalitarismo, Estado de Direito, sistemas eleitorais e partidos$md$,
$md$## Forma, sistema e regime: três perguntas diferentes

- **Forma de Estado:** como o poder se distribui no **território**? (unitário, federal)
- **Forma de governo:** como o poder é **transmitido** e qual a relação governante x governado? (monarquia, república)
- **Sistema de governo:** como se relacionam o **Poder Executivo** e o **Poder Legislativo**? (presidencialismo, parlamentarismo)
- **Regime político:** como o poder é **exercido** em relação à **liberdade** e à **participação** dos cidadãos? (democracia, autocracia)

O Brasil é uma **federação** (forma de Estado), **república** (forma de governo), **presidencialista** (sistema de governo) e **democrática** (regime político).

## Sistemas de governo

### 1. Presidencialismo
Criado pela **Constituição dos Estados Unidos de 1787**, inspirado na separação dos Poderes de Montesquieu. Características:
- **Chefia unipessoal:** o **Presidente** acumula as funções de **chefe de Estado** (representa o país externamente e simboliza a unidade nacional) e de **chefe de governo** (dirige a administração e a política interna).
- **Eleição do Presidente** pelo povo (direta ou indiretamente), **independente** da eleição do Legislativo.
- **Mandato fixo:** o Presidente não pode ser afastado por mera perda de apoio político; só por **impeachment** (crime de responsabilidade) ou por condenação criminal.
- **Independência** entre Executivo e Legislativo: o Presidente não pode dissolver o Congresso, e o Congresso não pode derrubar o governo por moção de desconfiança.
- **Ministros** de livre nomeação e exoneração pelo Presidente, que não precisam do apoio do Parlamento.
- **Veto** presidencial aos projetos de lei.

**Críticas:** rigidez em crises políticas (o mandato fixo pode prolongar governos sem apoio) e risco de concentração de poder no Executivo. No Brasil, fala-se em **presidencialismo de coalizão** (Sérgio Abranches, 1988): o Presidente precisa formar ampla coalizão partidária para governar.

### 2. Parlamentarismo
Desenvolveu-se historicamente na **Inglaterra**, a partir da limitação progressiva do poder real. Características:
- **Chefia dual:** separam-se o **chefe de Estado** (monarca ou Presidente, com funções principalmente representativas) e o **chefe de governo** (o **Primeiro-Ministro**, que dirige efetivamente o governo).
- O **Gabinete** (Conselho de Ministros) depende da **confiança** da maioria parlamentar.
- **Responsabilidade política** do governo perante o Parlamento: a perda de apoio leva à queda do Gabinete, por **moção de desconfiança** (ou de censura).
- **Possibilidade de dissolução** do Parlamento pelo chefe de Estado, convocando novas eleições.
- **Mandato** do governo **não é fixo**: depende do apoio parlamentar.

**Vantagens:** flexibilidade para resolver crises (troca o governo sem ruptura institucional). **Críticas:** instabilidade, sobretudo em sistemas com muitos partidos.

### 3. Semipresidencialismo
Combina elementos dos dois: um **Presidente eleito diretamente**, com poderes relevantes (como dissolver o Parlamento e conduzir a política externa), convive com um **Primeiro-Ministro** responsável perante o Parlamento. Exemplos: **França** (Constituição de 1958, V República) e **Portugal**.

### 4. Sistema diretorial (convencional)
O Executivo é exercido por um **órgão colegiado** eleito pelo Parlamento. Exemplo: o **Conselho Federal da Suíça**, com sete membros e presidência rotativa anual.

### Quadro comparativo
- **Chefia:** presidencialismo = una (Estado e governo); parlamentarismo = dual.
- **Mandato do governo:** presidencialismo = fixo; parlamentarismo = depende da confiança do Parlamento.
- **Responsabilidade do governo:** presidencialismo = jurídica (impeachment); parlamentarismo = política (moção de desconfiança).
- **Dissolução do Parlamento:** presidencialismo = não há; parlamentarismo = possível.

## A experiência brasileira

- **Império (1824-1889):** monarquia com **Poder Moderador** (Benjamin Constant), exercido pelo Imperador; a partir de 1847, desenvolveu-se um **parlamentarismo às avessas**, com a figura do Presidente do Conselho de Ministros, mas com forte ingerência do Imperador.
- **República (desde 1889):** **presidencialismo**, com uma exceção:
  - **1961-1963:** após a renúncia de Jânio Quadros, a **EC 4/1961** instituiu o **parlamentarismo** para limitar os poderes de João Goulart. O **plebiscito de 1963** restabeleceu o presidencialismo.
- **Plebiscito de 1993** (art. 2º do ADCT): o povo confirmou a **república** e o **presidencialismo**.
- Na CF/88, o Presidente da República exerce o Poder Executivo, auxiliado pelos Ministros de Estado (art. 76), e é eleito pelo **sistema majoritário absoluto**, com **segundo turno** se nenhum candidato obtiver a maioria absoluta dos votos válidos, não computados os brancos e nulos (art. 77).

## Regimes políticos

### Democracia
"Governo do povo, pelo povo e para o povo" (Abraham Lincoln). Pressupõe **soberania popular**, **pluralismo**, **eleições livres e periódicas**, **liberdades fundamentais** e **alternância no poder**.

Modalidades:
1. **Democracia direta:** o povo decide pessoalmente as questões públicas, em assembleia. Era praticada na **Atenas** clássica (com uma cidadania restrita, que excluía mulheres, escravos e estrangeiros) e sobrevive em alguns cantões suíços (*Landsgemeinde*).
2. **Democracia representativa (indireta):** o povo elege **representantes** que decidem em seu nome. Funda-se no **mandato representativo** (livre): o representante atua pela nação, e não está preso às instruções dos eleitores (diferente do mandato imperativo).
3. **Democracia semidireta (participativa):** combina a representação com **instrumentos de participação direta**. É o modelo da **CF/88**: "Todo o poder emana do povo, que o exerce por meio de **representantes eleitos** ou **diretamente**, nos termos desta Constituição" (art. 1º, parágrafo único).

### Instrumentos de democracia direta na CF/88 (art. 14)
- **Plebiscito:** consulta **prévia** ao ato legislativo ou administrativo; o povo aprova ou rejeita a ideia antes de ela ser concretizada. Ex.: plebiscito de 1993; plebiscitos para criação, incorporação, fusão ou desmembramento de Estados e Municípios (art. 18, §§3º e 4º).
- **Referendo:** consulta **posterior** ao ato, para ratificá-lo ou rejeitá-lo. Ex.: o referendo de 2005 sobre a proibição do comércio de armas de fogo (art. 35 do Estatuto do Desarmamento), em que a proibição foi rejeitada.
- **Iniciativa popular:** apresentação de projeto de lei à Câmara dos Deputados, subscrito por, no mínimo, **1% do eleitorado nacional**, distribuído por pelo menos **5 Estados**, com não menos de **0,3%** dos eleitores de cada um deles (art. 61, §2º). Ex.: a Lei da Ficha Limpa (LC 135/2010).

Compete exclusivamente ao **Congresso Nacional autorizar referendo e convocar plebiscito** (art. 49, XV), regulamentados pela Lei 9.709/1998. A EC 111/2021 passou a prever **consultas populares** sobre questões locais realizadas junto com as eleições municipais (art. 14, §§12 e 13).

### Autocracia
Concentração do poder, sem controle efetivo pelos governados.
- **Autoritarismo:** o poder se concentra em um líder ou grupo; há restrição das liberdades políticas e da oposição, mas a sociedade mantém certa esfera de autonomia (religião, economia, vida privada).
- **Totalitarismo:** o Estado busca o **controle total** da vida social e individual, por meio de **partido único**, **ideologia oficial**, propaganda de massa, polícia política e terror. Conceito estudado por **Hannah Arendt** (*Origens do Totalitarismo*, 1951), a partir do nazismo e do stalinismo.

## Estado de Direito e suas fases

- **Estado Liberal de Direito (século XIX):** submissão do Estado à lei; garantia das **liberdades negativas** (direitos de 1ª dimensão); Estado mínimo.
- **Estado Social de Direito (século XX):** o Estado passa a **intervir** para assegurar **direitos sociais** (2ª dimensão): Constituições do México (1917) e de Weimar (1919); no Brasil, a Constituição de 1934.
- **Estado Democrático de Direito:** acrescenta a **participação popular** e a busca da igualdade material, com a supremacia de uma Constituição com força normativa. É o modelo do **art. 1º** da CF/88.

## Sistemas eleitorais

1. **Majoritário:** vence quem obtém mais votos.
   - **simples (relativo):** basta a maioria dos votos, em turno único. No Brasil: **Senadores** (art. 46) e **Prefeitos** de Municípios com **até 200 mil eleitores**;
   - **absoluto:** exige mais da metade dos votos válidos, com **segundo turno** se necessário. No Brasil: **Presidente** (art. 77), **Governadores** (art. 28) e **Prefeitos** de Municípios com **mais de 200 mil eleitores** (art. 29, II).
2. **Proporcional:** as cadeiras são distribuídas conforme a votação de cada partido, pelo **quociente eleitoral** e pelo **quociente partidário**. No Brasil: **Deputados federais, estaduais, distritais e Vereadores** (art. 45), com **lista aberta** (o eleitor escolhe o candidato dentro do partido).
3. **Misto:** combina os dois (ex.: Alemanha, com voto distrital e voto em lista).

### Partidos políticos
- São **pessoas jurídicas de direito privado**, com **autonomia** para definir sua estrutura interna (art. 17, §1º), registradas no Cartório de Registro Civil de Pessoas Jurídicas e com estatuto registrado no **TSE** (art. 17, §2º).
- Desde a **EC 97/2017**, estão **vedadas as coligações nas eleições proporcionais** (a partir de 2020); permanecem as coligações nas majoritárias. A EC também criou a **cláusula de desempenho**, progressiva, para acesso ao fundo partidário e à propaganda gratuita.
- A **Lei 14.208/2021** criou as **federações partidárias**: reunião de partidos que atuam como uma só agremiação, com abrangência nacional e duração mínima de **4 anos**. O STF declarou a lei constitucional, por não configurar retorno disfarçado das coligações proporcionais, salvo quanto ao prazo para registro, que deve ser o mesmo exigido dos partidos (ADI 7021).
- **Fidelidade partidária:** o mandato nas eleições **proporcionais** pertence ao **partido**; quem deixa a legenda sem justa causa perde o mandato. A regra **não se aplica** aos cargos **majoritários** (STF, ADI 5081), e a EC 111/2021 trouxe a hipótese de saída com anuência do partido (art. 17, §6º).

## Esquema de revisão

- Forma de Estado (território), forma de governo (transmissão do poder), sistema de governo (Executivo x Legislativo) e regime político (liberdade e participação).
- Presidencialismo: chefia una, mandato fixo, impeachment, independência dos Poderes.
- Parlamentarismo: chefia dual, Primeiro-Ministro dependente da confiança do Parlamento, moção de desconfiança e dissolução.
- Brasil: presidencialista, com exceção de 1961-1963 (EC 4/1961); plebiscito de 1993.
- Democracia semidireta (art. 1º, parágrafo único): plebiscito (antes), referendo (depois) e iniciativa popular (1% do eleitorado, 5 Estados, 0,3% em cada).
- Autoritarismo restringe liberdades; totalitarismo busca controle total (Hannah Arendt).
- Majoritário simples: Senador e Prefeito de Município com até 200 mil eleitores; absoluto: Presidente, Governador e Prefeito de Município com mais de 200 mil eleitores; proporcional: Deputados e Vereadores.
- Coligações proporcionais vedadas (EC 97/2017); federações partidárias válidas (Lei 14.208/2021; ADI 7021).$md$,
$md$CF/88: art. 1º, caput e parágrafo único (Estado Democrático de Direito e soberania popular); art. 14, I a III e §§12 e 13 (plebiscito, referendo, iniciativa popular e consultas locais); art. 17 (partidos políticos; §1º com a redação da EC 97/2017); art. 18, §§3º e 4º; art. 28 (eleição de Governador); art. 29, II (segundo turno nos Municípios com mais de 200 mil eleitores); arts. 45 e 46 (sistemas proporcional e majoritário); art. 49, XV; art. 61, §2º (iniciativa popular); arts. 76 e 77 (Poder Executivo e eleição presidencial); art. 85.
ADCT: art. 2º (plebiscito de 1993).
EC 4/1961 (parlamentarismo); EC 97/2017 (vedação de coligações proporcionais e cláusula de desempenho); EC 111/2021.
Lei 9.709/1998 (plebiscito, referendo e iniciativa popular).
Lei 9.096/1995 (Lei dos Partidos Políticos) e Lei 14.208/2021 (federações partidárias).
Lei 9.504/1997 (Lei das Eleições). LC 135/2010 (Ficha Limpa, de iniciativa popular).
STF: ADI 7021 (federações partidárias); ADI 5081 (fidelidade partidária e cargos majoritários).$md$,
$md$[{"pergunta": "Qual a diferença entre plebiscito e referendo?", "resposta": "A diferença está no momento da consulta. O plebiscito é convocado antes do ato legislativo ou administrativo: o povo decide previamente sobre a questão, como no plebiscito de 1993 sobre forma e sistema de governo. O referendo é convocado depois do ato, para que o povo o ratifique ou rejeite, como no referendo de 2005 sobre a proibição do comércio de armas. Em ambos os casos, cabe exclusivamente ao Congresso Nacional convocar o plebiscito ou autorizar o referendo (art. 49, XV)."}, {"pergunta": "O Brasil já foi parlamentarista?", "resposta": "Sim, duas vezes em sentido amplo. No Império, a partir de 1847, houve um parlamentarismo às avessas, com Presidente do Conselho de Ministros, mas sob forte influência do Imperador. Na República, de 1961 a 1963, a EC 4/1961 instituiu o parlamentarismo para limitar os poderes de João Goulart, e o plebiscito de 1963 restabeleceu o presidencialismo, confirmado novamente no plebiscito de 1993."}, {"pergunta": "Toda cidade grande tem segundo turno para prefeito?", "resposta": "O critério é o número de eleitores, e não de habitantes. Só há segundo turno para prefeito nos Municípios com mais de 200 mil eleitores, quando nenhum candidato obtém a maioria absoluta dos votos válidos no primeiro turno (art. 29, II, da CF). Nos demais Municípios, vence quem tiver a maioria simples dos votos, em turno único."}, {"pergunta": "Qual a diferença entre autoritarismo e totalitarismo?", "resposta": "Ambos são formas de autocracia. No autoritarismo, o poder se concentra num líder ou grupo, com restrição das liberdades políticas e da oposição, mas a sociedade preserva certa autonomia em esferas como religião, economia e vida privada. No totalitarismo, estudado por Hannah Arendt, o Estado busca controlar todas as dimensões da vida, por meio de partido único, ideologia oficial, propaganda de massa, polícia política e terror."}, {"pergunta": "As federações partidárias não são coligações disfarçadas?", "resposta": "O STF entendeu que não (ADI 7021). Diferentemente das coligações, que eram alianças pontuais para uma eleição, a federação exige abrangência nacional, duração mínima de 4 anos e atuação como uma só agremiação durante o mandato, sob pena de sanções. Por isso foi considerada compatível com a vedação de coligações proporcionais da EC 97/2017. O STF só declarou inconstitucional o prazo diferenciado de registro, que deve ser o mesmo dos partidos."}]$md$::jsonb,
$md$**Pegadinha 1:** "O referendo é a consulta popular prévia à edição do ato normativo." **Errado!** Consulta **prévia** é o **plebiscito**; o **referendo** é **posterior** ao ato.

**Pegadinha 2:** "No presidencialismo, o Presidente pode ser destituído por moção de desconfiança do Parlamento." **Falso.** Moção de desconfiança é típica do **parlamentarismo**; no presidencialismo, o afastamento ocorre por **impeachment** (crime de responsabilidade).

**Pegadinha 3:** "Haverá segundo turno para Prefeito nos Municípios com mais de 200 mil habitantes." **Errado!** O critério é de **eleitores**, e não de habitantes (art. 29, II).

**Macete:** "**P**lebiscito = **P**rimeiro, **R**eferendo = **R**atifica". Iniciativa popular = "**1 – 5 – 0,3**" (1% do eleitorado, 5 Estados, 0,3% em cada).$md$),

($md$b1000000-0000-4000-8000-000000000029$md$, $md$a1000000-0000-4000-8000-000000000013$md$, $md$Separação dos Poderes e Freios e Contrapesos$md$, $md$Estado, Poder e Governo — Aristóteles, Locke e Montesquieu, Federalistas e checks and balances, funções típicas e atípicas, art. 2º da CF, cláusula pétrea, mecanismos de controle recíproco, CPI, veto, impeachment, ativismo judicial e diálogos institucionais$md$,
$md$## Poder uno, funções divididas

Em rigor, o **poder político é uno e indivisível**: pertence ao povo (art. 1º, parágrafo único, da CF). O que se divide são as **funções estatais** (legislar, administrar e julgar), atribuídas a **órgãos** diferentes. Por isso muitos autores preferem falar em **separação de funções** ou **divisão orgânica do poder**. A expressão "separação dos Poderes", porém, está consagrada na Constituição e na tradição.

O objetivo da separação é **evitar a concentração** do poder e proteger a **liberdade** dos indivíduos contra o arbítrio.

## Evolução histórica

### Aristóteles
Em *A Política*, identificou três **funções** em todo governo: a **deliberativa** (assembleia que decide sobre a guerra, a paz e as leis), a **executiva** (magistraturas) e a **judiciária** (tribunais). Mas não propôs que fossem exercidas por órgãos distintos.

### John Locke
No *Segundo Tratado sobre o Governo* (1689), distinguiu:
- o **Poder Legislativo**, considerado **supremo**;
- o **Poder Executivo**, que aplica as leis internamente;
- o **Poder Federativo**, que cuida das relações exteriores (guerra, paz, alianças).
Admitia ainda a **prerrogativa** do Executivo para agir em prol do bem público na ausência de lei.

### Montesquieu
Em *O Espírito das Leis* (1748), formulou a teoria clássica, a partir da observação da Constituição inglesa:
- **três Poderes**: **Legislativo**, **Executivo** e **Judiciário** ("poder de julgar");
- cada um exercido por **órgãos distintos**, com **independência**;
- "**Tudo estaria perdido** se o mesmo homem, ou o mesmo corpo de principais, ou dos nobres, ou do povo, exercesse esses três poderes".
- A ideia central: "**é preciso que, pela disposição das coisas, o poder freie o poder**" (*le pouvoir arrête le pouvoir*).
- Para Montesquieu, o juiz seria apenas "a **boca que pronuncia as palavras da lei**" (*la bouche de la loi*), um poder "de certo modo nulo".

### Consagração constitucional
- **Declaração dos Direitos do Homem e do Cidadão (França, 1789), art. 16:** "Toda sociedade na qual a garantia dos direitos não está assegurada, nem a **separação dos poderes** determinada, **não tem Constituição**".
- **Constituição dos Estados Unidos (1787):** adotou a separação com um sistema de **freios e contrapesos** (*checks and balances*), defendido por **James Madison**, Alexander Hamilton e John Jay em ***O Federalista*** (artigos 47 a 51): "a ambição deve ser posta para contrabalançar a ambição".
- ***Marbury v. Madison* (1803):** a Suprema Corte americana afirmou o poder do Judiciário de declarar a inconstitucionalidade de leis (*judicial review*), um dos freios mais importantes do sistema.

## Separação rígida x flexível

- **Separação rígida (pura):** cada Poder exerce **exclusivamente** sua função, sem interferência. É mais um modelo teórico.
- **Separação flexível (relativa):** cada Poder exerce **predominantemente** sua função **típica**, mas também desempenha funções **atípicas**, e os Poderes se **controlam reciprocamente**. É o modelo brasileiro e o da maioria das democracias.

## A separação dos Poderes na CF/88

- "São Poderes da União, **independentes e harmônicos** entre si, o **Legislativo**, o **Executivo** e o **Judiciário**" (art. 2º).
- É **cláusula pétrea**: não será objeto de deliberação proposta de emenda tendente a abolir a **separação dos Poderes** (art. 60, §4º, III).
- É **princípio fundamental** da República (Título I).
- **Independência:** cada Poder tem suas próprias garantias, como as garantias da magistratura (vitaliciedade, inamovibilidade e irredutibilidade de subsídio, art. 95), as imunidades parlamentares (art. 53) e a autonomia administrativa e financeira do Judiciário (art. 99).
- **Harmonia:** os Poderes devem atuar de forma cooperativa e respeitosa, e se submetem a controles recíprocos.

## Funções típicas e atípicas

**Poder Legislativo:**
- **típicas:** **legislar** e **fiscalizar** (controle externo contábil, financeiro, orçamentário, operacional e patrimonial, com o auxílio do Tribunal de Contas, arts. 70 e 71);
- **atípicas:** **administrar** (organizar seus serviços, prover cargos, art. 51, IV, e art. 52, XIII) e **julgar** (o **Senado** processa e julga o Presidente da República nos crimes de responsabilidade, art. 52, I).

**Poder Executivo:**
- **típica:** **administrar** (executar as leis, chefiar a Administração, conduzir as relações internacionais);
- **atípicas:** **legislar** (editar **medidas provisórias**, art. 62, e **leis delegadas**, art. 68; decretos autônomos, art. 84, VI) e **julgar** em processos administrativos (que não fazem coisa julgada judicial).

**Poder Judiciário:**
- **típica:** **julgar** (dizer o direito no caso concreto, com definitividade);
- **atípicas:** **legislar** (elaborar os **regimentos internos** dos tribunais, art. 96, I, a) e **administrar** (organizar suas secretarias, conceder férias e licenças aos juízes, prover cargos, art. 96, I).

## Freios e contrapesos (*checks and balances*) na CF/88

São mecanismos pelos quais cada Poder **limita e controla** os demais, garantindo o equilíbrio.

### Do Executivo sobre o Legislativo
- **Veto** presidencial, total ou parcial, a projetos de lei inconstitucionais (veto jurídico) ou contrários ao interesse público (veto político), em **15 dias úteis** (art. 66, §1º). O veto parcial deve abranger texto integral de artigo, parágrafo, inciso ou alínea (§2º).
- **Iniciativa privativa** de leis em certas matérias (art. 61, §1º).
- **Medidas provisórias** em caso de relevância e urgência (art. 62).

### Do Legislativo sobre o Executivo
- **Derrubada do veto** pelo voto da **maioria absoluta** dos Deputados e Senadores, em **sessão conjunta** (art. 66, §4º).
- **Processo de impeachment**: a Câmara autoriza a instauração do processo por **2/3** de seus membros (art. 51, I), e o Senado julga, sendo a condenação proferida por **2/3** dos Senadores (art. 52, I e parágrafo único).
- **Sustar os atos normativos** do Executivo que exorbitem do poder regulamentar ou dos limites de delegação legislativa (art. 49, V).
- **Rejeitar medidas provisórias** e apreciar sua constitucionalidade (art. 62, §5º).
- **Comissões Parlamentares de Inquérito (CPIs)**, com **poderes de investigação próprios das autoridades judiciais**, criadas por **1/3** dos membros da Casa, para apuração de **fato determinado** e por **prazo certo** (art. 58, §3º). As conclusões, se for o caso, são encaminhadas ao Ministério Público. As CPIs **não podem** decretar prisão (salvo em flagrante), determinar interceptação telefônica nem busca e apreensão domiciliar (**cláusula de reserva de jurisdição**, segundo o STF).
- **Convocar Ministros** de Estado para prestar informações, sob pena de crime de responsabilidade (art. 50).
- **Julgamento anual das contas** do Presidente, com parecer prévio do TCU (art. 49, IX, e art. 71, I).
- **Aprovação**, pelo Senado, de autoridades indicadas pelo Presidente (art. 52, III).

### Do Executivo e do Legislativo sobre o Judiciário
- **Nomeação dos Ministros do STF** pelo Presidente, depois de aprovada a escolha pela **maioria absoluta do Senado** (art. 101, parágrafo único). O mesmo ocorre com os Ministros do STJ (art. 104, parágrafo único).
- **Julgamento dos Ministros do STF** pelo Senado nos crimes de responsabilidade (art. 52, II).
- **Iniciativa e aprovação das leis orçamentárias**, que definem os recursos do Judiciário.

### Do Judiciário sobre os demais Poderes
- **Controle de constitucionalidade** das leis e atos normativos (difuso e concentrado).
- **Controle de legalidade** dos atos administrativos (art. 5º, XXXV: a lei não excluirá da apreciação do Poder Judiciário lesão ou ameaça a direito).
- O **Presidente do STF** preside o julgamento do impeachment no Senado (art. 52, parágrafo único).
- **Mandado de injunção** e **ação direta de inconstitucionalidade por omissão** contra a inércia legislativa.

## Debates contemporâneos

### Ativismo judicial x autocontenção
- **Ativismo judicial:** postura proativa do Judiciário na concretização de valores constitucionais, que às vezes ocupa espaços deixados pelos outros Poderes (ex.: reconhecimento da união homoafetiva, ADI 4277 e ADPF 132; criminalização da homofobia como racismo, ADO 26).
- **Autocontenção judicial (*self-restraint*):** postura de deferência às escolhas dos Poderes eleitos, reservando a intervenção judicial a violações claras da Constituição.
- O debate envolve a **legitimidade democrática** do Judiciário (a chamada **dificuldade contramajoritária**, de Alexander Bickel).

### Diálogos institucionais e efeito *backlash*
- **Diálogos institucionais:** a última palavra sobre o sentido da Constituição não é exclusiva de um Poder; o Legislativo pode reagir a decisões judiciais editando novas leis ou emendas (o efeito vinculante da ADI não alcança a função legislativa).
- **Efeito *backlash*:** reação política e social contrária a uma decisão judicial. Ex.: após o STF declarar inconstitucional a **vaquejada** (ADI 4983), o Congresso aprovou a **EC 96/2017**, afirmando que práticas desportivas com animais que sejam manifestações culturais não são consideradas cruéis.

### Instituições fora da tripartição clássica
O **Ministério Público**, a **Defensoria Pública** e os **Tribunais de Contas** têm autonomia funcional e administrativa, mas **não são Poderes**. Parte da doutrina fala em "função de fiscalização" ou em órgãos constitucionais autônomos; outra parte critica a ideia de um "quarto Poder".

## Esquema de revisão

- O poder é uno; dividem-se as funções (legislar, administrar e julgar) entre órgãos distintos.
- Aristóteles (três funções), Locke (Legislativo, Executivo e Federativo) e Montesquieu (*le pouvoir arrête le pouvoir*).
- Declaração de 1789, art. 16: sem separação dos Poderes não há Constituição; *O Federalista*: *checks and balances*.
- CF/88, art. 2º: Poderes independentes e harmônicos; separação dos Poderes é cláusula pétrea (art. 60, §4º, III).
- Funções atípicas: Senado julga o Presidente; Executivo edita MP e lei delegada; tribunais elaboram regimentos.
- Freios: veto e derrubada (maioria absoluta em sessão conjunta), impeachment (2/3 na Câmara e 2/3 no Senado), CPI (1/3, fato determinado, prazo certo), nomeação de Ministros do STF com aprovação do Senado e controle de constitucionalidade.
- CPI tem poderes de investigação judicial, mas não pode violar a reserva de jurisdição (prisão, interceptação e busca domiciliar).
- Ativismo x autocontenção; diálogos institucionais e efeito *backlash* (vaquejada e EC 96/2017).$md$,
$md$CF/88: art. 1º, parágrafo único; art. 2º (independência e harmonia dos Poderes); art. 5º, XXXV; art. 49, V, IX e X; art. 50; art. 51, I e IV; art. 52, I a III e XIII e parágrafo único; art. 53 (imunidades parlamentares); art. 58, §3º (CPI); art. 60, §4º, III (cláusula pétrea); art. 61, §1º; art. 62 (medidas provisórias); art. 66, §§1º, 2º e 4º (veto e derrubada); art. 68 (leis delegadas); arts. 70 e 71 (controle externo e TCU); art. 84, VI; art. 95; art. 96, I; art. 99; art. 101, parágrafo único; art. 104, parágrafo único.
EC 96/2017 (práticas desportivas com animais).
Lei 1.079/1950 (crimes de responsabilidade e processo de impeachment). Lei 1.579/1952 (CPIs).
Declaração dos Direitos do Homem e do Cidadão (1789), art. 16.
STF: ADI 4277 e ADPF 132 (união homoafetiva); ADO 26 (homofobia); ADI 4983 (vaquejada).$md$,
$md$[{"pergunta": "O Poder Legislativo pode julgar?", "resposta": "Sim, como função atípica. O exemplo mais cobrado é o do Senado Federal, que processa e julga o Presidente da República, o Vice-Presidente, os Ministros do STF, os membros do CNJ e do CNMP, o Procurador-Geral da República e o Advogado-Geral da União nos crimes de responsabilidade (art. 52, I e II, da CF). Nesses julgamentos, a sessão é presidida pelo Presidente do STF, e a condenação exige 2/3 dos votos do Senado."}, {"pergunta": "A CPI pode decretar a prisão de um depoente?", "resposta": "Não, salvo em flagrante delito. A CPI tem poderes de investigação próprios das autoridades judiciais (art. 58, §3º, da CF), podendo, por exemplo, quebrar sigilos bancário, fiscal e de dados telefônicos de forma fundamentada. Mas o STF entende que certas medidas estão sujeitas à cláusula de reserva de jurisdição e só podem ser decretadas por juiz: prisão (exceto flagrante), interceptação telefônica e busca e apreensão domiciliar."}, {"pergunta": "Como o veto presidencial pode ser derrubado?", "resposta": "O veto é apreciado em sessão conjunta do Congresso Nacional, dentro de 30 dias de seu recebimento, e só pode ser rejeitado pelo voto da maioria absoluta dos Deputados e Senadores (art. 66, §4º, da CF). Se o veto for derrubado, o projeto é enviado ao Presidente para promulgação. É um exemplo típico de freio e contrapeso entre Executivo e Legislativo."}, {"pergunta": "Qual a diferença entre a separação dos Poderes de Locke e a de Montesquieu?", "resposta": "Locke distinguiu os Poderes Legislativo (supremo), Executivo e Federativo (relações exteriores), sem destacar um Poder Judiciário autônomo. Montesquieu, em O Espírito das Leis, formulou a tripartição clássica em Legislativo, Executivo e Judiciário, com órgãos distintos e controle recíproco, para que o poder freie o poder. É a formulação de Montesquieu que inspirou as Constituições modernas."}, {"pergunta": "Ministério Público é um quarto Poder?", "resposta": "Não. A CF/88 adota a tripartição: Legislativo, Executivo e Judiciário (art. 2º). O Ministério Público é uma função essencial à Justiça, com autonomia funcional e administrativa e garantias semelhantes às da magistratura, mas não constitui Poder autônomo. A doutrina às vezes o descreve como órgão constitucional autônomo ou como exercente de uma função de fiscalização."}]$md$::jsonb,
$md$**Pegadinha 1:** "Para Locke, os três Poderes eram o Legislativo, o Executivo e o Judiciário." **Errado!** Locke falava em Legislativo, Executivo e **Federativo**; a tripartição com o **Judiciário** é de **Montesquieu**.

**Pegadinha 2:** "A derrubada do veto exige 3/5 dos votos em cada Casa, em dois turnos." **Falso.** Exige **maioria absoluta** dos Deputados e Senadores, em **sessão conjunta** (art. 66, §4º); 3/5 em dois turnos é o quórum das **emendas constitucionais**.

**Pegadinha 3:** "A CPI, por ter poderes de autoridade judicial, pode determinar interceptação telefônica." **Errado!** Interceptação, prisão (salvo flagrante) e busca domiciliar estão sob **reserva de jurisdição**.

**Macete:** CPI = "**1/3 – Fato – Prazo**" (requerimento de um terço, fato determinado e prazo certo). Impeachment = "**2/3 + 2/3**" (Câmara autoriza e Senado condena).$md$)
on conflict (id) do update set materia_id = excluded.materia_id, titulo = excluded.titulo, subtitulo = excluded.subtitulo, explicacao_completa = excluded.explicacao_completa, base_legal = excluded.base_legal, duvidas_frequentes = excluded.duvidas_frequentes, dica_prova = excluded.dica_prova;
