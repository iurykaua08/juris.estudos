-- =====================================================================
-- JURIS ESTUDOS — DIREITO PENAL II (TEORIA DA PENA) — 3º PERÍODO
-- Novos assuntos: Dosimetria da Pena e Prescrição Penal (cumulativo, nada é apagado).
-- Idempotente: move a matéria para o 3º período e insere/atualiza os 2 assuntos.
-- =====================================================================

insert into public.materias (id, nome, eixo, periodo_sugerido, descricao) values
($md$a1000000-0000-4000-8000-000000000012$md$, $md$Direito Penal II — Teoria da Pena$md$, $md$Direito Público$md$, 3, $md$Finalidades e espécies de pena, dosimetria trifásica, regimes, penas alternativas, sursis, concurso de crimes, livramento condicional, extinção da punibilidade e prescrição penal.$md$)
on conflict (id) do update set nome = excluded.nome, eixo = excluded.eixo, periodo_sugerido = excluded.periodo_sugerido, descricao = excluded.descricao;

insert into public.assuntos (id, materia_id, titulo, subtitulo, explicacao_completa, base_legal, duvidas_frequentes, dica_prova) values
($md$b1000000-0000-4000-8000-000000000030$md$, $md$a1000000-0000-4000-8000-000000000012$md$, $md$Dosimetria da Pena (Sistema Trifásico — Art. 68 do CP)$md$, $md$Sanção Penal e Punibilidade — Individualização da pena, critério trifásico de Nélson Hungria, circunstâncias judiciais do art. 59, frações do STJ, agravantes e atenuantes, Súmula 231, compensação entre confissão e reincidência, majorantes e minorantes, concurso de causas e fixação do regime inicial$md$,
$md$## Individualização da pena

A Constituição determina que "a lei regulará a **individualização da pena**" (art. 5º, XLVI). A individualização ocorre em três momentos:

1. **Legislativo (cominação):** o legislador fixa, em abstrato, a espécie e os limites mínimo e máximo da pena para cada crime.
2. **Judicial (aplicação):** o juiz, na sentença, fixa a pena concreta do condenado. É a **dosimetria**.
3. **Executório:** durante o cumprimento, a pena é adaptada ao condenado (progressão, remição, livramento condicional), conforme a LEP.

A dosimetria é dever de fundamentação: toda decisão judicial deve ser motivada, sob pena de nulidade (art. 93, IX, da CF), e o juiz deve indicar, em cada fase, os motivos concretos de cada aumento ou diminuição (art. 387, II e III, do CPP).

## O critério trifásico (art. 68 do CP)

Na tradição brasileira houve duas propostas:
- **Critério bifásico (Roberto Lyra):** a pena-base seria fixada já considerando as circunstâncias judiciais e as agravantes e atenuantes; numa segunda etapa, as causas de aumento e de diminuição.
- **Critério trifásico (Nélson Hungria):** separa em **três fases** distintas. Foi o adotado pela **Reforma da Parte Geral de 1984**.

Pelo art. 68 do CP: "A pena-base será fixada atendendo-se ao critério do art. 59 deste Código; em seguida serão consideradas as circunstâncias **atenuantes e agravantes**; por último, as causas de **diminuição e de aumento**."

### Antes das três fases: o tipo e as qualificadoras
O juiz primeiro identifica o **tipo penal** e verifica se há **qualificadora**. A qualificadora **não integra nenhuma fase**: ela cria **novos limites** mínimo e máximo (ex.: furto simples, reclusão de 1 a 4 anos; furto qualificado, 2 a 8 anos). A partir desses limites, inicia-se a dosimetria.

Quando há **mais de uma qualificadora**, uma delas qualifica o crime e as demais podem ser usadas como **circunstância judicial** (1ª fase) ou, se coincidirem com uma agravante legal, como **agravante** (2ª fase), segundo o STJ.

## 1ª fase: pena-base (circunstâncias judiciais do art. 59)

O juiz fixa a pena-base analisando as **oito circunstâncias judiciais**:

1. **Culpabilidade:** o **grau de reprovabilidade** da conduta (intensidade do dolo, grau da culpa, premeditação). Não confundir com a culpabilidade como elemento do crime.
2. **Antecedentes:** a vida pregressa criminal. Só servem condenações **definitivas** que **não** configurem reincidência (por exemplo, condenações cujo período depurador de 5 anos já passou, ou crimes cometidos antes do fato em julgamento mas com trânsito posterior). O STF admite a valoração de condenações anteriores ao período depurador como maus antecedentes (Tema 150).
3. **Conduta social:** o comportamento do agente na família, no trabalho e na comunidade.
4. **Personalidade do agente:** traços de caráter revelados pelos elementos dos autos. O STJ exige elementos concretos e não aceita condenações anteriores para valorar negativamente a personalidade ou a conduta social, sob pena de *bis in idem*.
5. **Motivos do crime:** as razões que levaram à prática do delito, desde que não sejam elementares ou qualificadoras.
6. **Circunstâncias do crime:** o modo de execução, o tempo, o lugar, os instrumentos.
7. **Consequências do crime:** os efeitos do delito além do resultado típico (ex.: o abalo psicológico grave da vítima, o prejuízo expressivo).
8. **Comportamento da vítima:** se a vítima contribuiu para o crime (provocação, descuido). Para o STJ, essa circunstância é **neutra ou favorável** ao réu; **nunca** pode ser usada para aumentar a pena.

### Regras da 1ª fase
- A pena-base fica **travada entre o mínimo e o máximo** cominados em abstrato (art. 59, II).
- **Súmula 444 do STJ:** é vedada a utilização de **inquéritos policiais e ações penais em curso** para agravar a pena-base (presunção de inocência).
- É vedado usar como circunstância judicial **elemento que já integra o tipo** ou que será considerado em outra fase (*ne bis in idem*). Ex.: não se pode aumentar a pena de homicídio porque "a vítima morreu".
- **Frações:** a lei não fixa quanto cada circunstância desfavorável aumenta. O STJ admite, como parâmetros razoáveis (não obrigatórios), o aumento de **1/6 sobre a pena mínima** para cada circunstância negativa ou de **1/8 do intervalo entre a pena mínima e a máxima** para cada uma (já que são oito circunstâncias). Frações maiores exigem **fundamentação concreta**.

**Exemplo:** furto simples (1 a 4 anos). Intervalo de 3 anos. Duas circunstâncias negativas pelo critério de 1/8 do intervalo: 2 × (36 meses ÷ 8) = 9 meses → pena-base de **1 ano e 9 meses**. Pelo critério de 1/6 da mínima: 2 × 2 meses = 4 meses → **1 ano e 4 meses**.

## 2ª fase: pena intermediária (agravantes e atenuantes)

### Agravantes (arts. 61 e 62)
São circunstâncias que **sempre agravam** a pena, **quando não constituem ou qualificam o crime**:
- **reincidência** (art. 61, I);
- motivo **fútil ou torpe**;
- para facilitar ou assegurar a execução, a ocultação, a impunidade ou a vantagem de outro crime;
- à **traição**, de **emboscada**, mediante **dissimulação** ou outro recurso que dificultou ou tornou impossível a defesa do ofendido;
- com emprego de **veneno, fogo, explosivo, tortura** ou outro meio insidioso ou cruel, ou de que podia resultar perigo comum;
- contra **ascendente, descendente, irmão ou cônjuge**;
- com **abuso de autoridade** ou prevalecendo-se de relações domésticas, de coabitação ou de hospitalidade, ou com **violência contra a mulher**;
- com abuso de poder ou violação de dever inerente a cargo, ofício, ministério ou profissão;
- contra **criança, maior de 60 anos, enfermo ou mulher grávida**;
- quando o ofendido estava sob a imediata proteção da autoridade;
- em ocasião de incêndio, naufrágio, inundação, **calamidade pública** ou desgraça particular do ofendido;
- em estado de **embriaguez preordenada**.

O art. 62 traz as agravantes no **concurso de pessoas** (quem organiza ou dirige a atividade dos demais, quem coage ou induz outrem, quem executa o crime mediante paga ou promessa de recompensa, entre outros).

As agravantes do art. 61, II, aplicam-se, em regra, apenas aos **crimes dolosos**; a **reincidência** se aplica também aos culposos.

### Atenuantes (arts. 65 e 66)
São circunstâncias que **sempre atenuam** a pena:
- agente **menor de 21 anos** na data do **fato** ou **maior de 70 anos** na data da **sentença** (art. 65, I);
- **desconhecimento da lei** (II);
- motivo de **relevante valor social ou moral** (III, a);
- ter procurado, por sua espontânea vontade e com eficiência, logo após o crime, evitar-lhe ou minorar-lhe as consequências, ou ter, antes do julgamento, **reparado o dano** (III, b);
- cometido o crime sob **coação a que podia resistir**, em cumprimento de ordem de autoridade superior, ou sob a influência de **violenta emoção**, provocada por ato injusto da vítima (III, c);
- **confessado espontaneamente**, perante a autoridade, a autoria do crime (III, d);
- cometido o crime sob a influência de **multidão em tumulto**, se não o provocou (III, e).
- **Atenuante inominada (art. 66):** a pena pode ser atenuada em razão de circunstância **relevante**, anterior ou posterior ao crime, embora não prevista expressamente em lei (base da tese da *coculpabilidade*).

### Regras da 2ª fase
- **Súmula 231 do STJ:** a incidência da circunstância **atenuante não pode conduzir à redução da pena abaixo do mínimo legal**. A súmula foi questionada, mas a **Terceira Seção do STJ a manteve em agosto de 2024** (REsp 1.869.764), com base na tese vinculante do **STF no Tema 158** (RE 597.270). Do mesmo modo, a agravante não leva a pena acima do máximo.
- **Fração usual:** a jurisprudência adota **1/6** para cada agravante ou atenuante, admitindo fração diversa com fundamentação concreta.
- **Confissão:** "Quando a confissão for utilizada para a formação do convencimento do julgador, o réu fará jus à atenuante" (**Súmula 545 do STJ**). O STJ tem ampliado o alcance da atenuante, reconhecendo-a quando o réu admite a autoria perante a autoridade, ainda que a confissão seja **parcial ou qualificada**. No tráfico de drogas, a atenuante exige que o acusado admita a **traficância**, e não apenas a posse para uso (**Súmula 630 do STJ**).
- **Reincidência e maus antecedentes:** a mesma condenação não pode ser usada ao mesmo tempo como reincidência (2ª fase) e como maus antecedentes (1ª fase) (**Súmula 241 do STJ**). Condenações **distintas** podem ser usadas, uma em cada fase.

### Concurso entre agravantes e atenuantes (art. 67)
A pena deve aproximar-se do limite indicado pelas circunstâncias **preponderantes**: os **motivos determinantes** do crime, a **personalidade** do agente e a **reincidência**. A jurisprudência também trata a **menoridade relativa** e a **confissão** (ligada à personalidade) como preponderantes.

### Compensação entre confissão espontânea e reincidência (Tema 585 do STJ)
Na redação revisada em 2022, a tese do STJ é: é possível, na 2ª fase, a **compensação integral** da atenuante da confissão espontânea com a agravante da reincidência, **seja ela específica ou não**. Porém, nos casos de **multirreincidência**, prevalece a agravante, admitindo-se apenas **compensação proporcional** com a confissão.
- **Reincidência simples ou específica** (uma condenação anterior) → compensação **integral**.
- **Multirreincidência** (várias condenações anteriores) → a reincidência **prepondera**; compensação **proporcional**.
- Há precedentes do **STF** que consideram a reincidência sempre preponderante; nas provas, siga o enunciado da questão (se ela citar o STJ, aplique o Tema 585).

## 3ª fase: pena definitiva (causas de aumento e de diminuição)

- São expressas em **frações ou multiplicadores** (1/3, metade, 2/3, o dobro) e podem estar na **Parte Geral** (tentativa, art. 14, parágrafo único; arrependimento posterior, art. 16; participação de menor importância, art. 29, §1º; concurso formal e crime continuado) ou na **Parte Especial** (ex.: furto noturno, art. 155, §1º; majorantes do roubo, art. 157, §2º).
- Diferentemente das fases anteriores, nesta a pena **pode ficar abaixo do mínimo ou acima do máximo** cominados em abstrato.
- As frações incidem **sobre a pena resultante da fase anterior**.

### Incidência sucessiva (em cascata)
Havendo **mais de uma** causa, elas incidem **sucessivamente**: cada fração recai sobre a pena já aumentada ou diminuída pela causa anterior, e não todas sobre a pena intermediária.

**Exemplo:** pena intermediária de 6 anos; aumento de 1/3 e depois diminuição de 1/3 (tentativa):
- 6 anos + 1/3 = **8 anos**;
- 8 anos − 1/3 = **5 anos e 4 meses** (e não 6 anos, como resultaria da compensação das frações).

### Concurso de causas da Parte Especial (art. 68, parágrafo único)
No concurso de causas de aumento ou de diminuição **previstas na Parte Especial**, o juiz **pode limitar-se a um só aumento ou a uma só diminuição**, prevalecendo a causa que **mais aumente ou diminua**. A regra é **facultativa** e **não se aplica** às causas da **Parte Geral**, que incidem todas.

### Fundamentação concreta
**Súmula 443 do STJ:** o aumento na terceira fase de aplicação da pena no crime de **roubo circunstanciado** exige **fundamentação concreta**, não sendo suficiente para a sua exasperação a **mera indicação do número de majorantes**.

## Fixação do regime inicial (art. 33 do CP)

Após a pena definitiva, o juiz fixa o regime inicial (art. 59, III), considerando a **quantidade de pena**, a **reincidência** e as **circunstâncias judiciais** (art. 33, §3º).

### Reclusão (art. 33, §2º)
- pena **superior a 8 anos:** **fechado**;
- **não reincidente**, pena **superior a 4 e não excedente a 8 anos:** **semiaberto** (pode ser fechado, com fundamentação concreta);
- **não reincidente**, pena **igual ou inferior a 4 anos:** **aberto**;
- **reincidente:** em regra, regime mais gravoso.

### Detenção
Admite apenas **semiaberto ou aberto** como regime **inicial**; o fechado só por **regressão** (art. 33, caput).

### Súmulas essenciais
- **Súmula 269 do STJ:** é admissível o regime **semiaberto** aos **reincidentes** condenados a pena **igual ou inferior a 4 anos**, se **favoráveis** as circunstâncias judiciais.
- **Súmula 440 do STJ:** fixada a pena-base no mínimo legal, é **vedado** o estabelecimento de regime prisional **mais gravoso** do que o cabível em razão da sanção imposta, com base **apenas na gravidade abstrata** do delito.
- **Súmula 718 do STF:** a opinião do julgador sobre a **gravidade em abstrato** do crime **não constitui motivação idônea** para a imposição de regime mais severo do que o permitido segundo a pena aplicada.
- **Súmula 719 do STF:** a imposição do regime de cumprimento **mais severo** do que a pena aplicada permitir **exige motivação idônea**.
- **Crimes hediondos:** o STF declarou **inconstitucional** a obrigatoriedade do regime inicial **fechado** (HC 111.840); aplica-se o art. 33.
- **Detração para o regime:** o tempo de prisão provisória é computado para fins de determinação do regime inicial (art. 387, §2º, do CPP).

Depois do regime, o juiz examina a **substituição** por penas restritivas de direitos (art. 44) e, não sendo cabível, o **sursis** (art. 77).

## Esquema de revisão

- Individualização: legislativa, judicial e executória (art. 5º, XLVI, CF); critério trifásico de Nélson Hungria (art. 68).
- Qualificadora não é fase: muda os limites da pena; qualificadoras excedentes viram circunstância judicial ou agravante.
- 1ª fase: oito circunstâncias do art. 59; frações de 1/6 da mínima ou 1/8 do intervalo; travada nos limites; Súmula 444; comportamento da vítima só neutro ou favorável.
- 2ª fase: agravantes (61 e 62) e atenuantes (65 e 66); Súmula 231 mantida em 2024; Súmula 241 contra *bis in idem*.
- Tema 585: confissão compensa integralmente a reincidência (inclusive específica); multirreincidência prepondera.
- 3ª fase: frações em cascata; pode romper os limites; art. 68, parágrafo único, só para causas da Parte Especial; Súmula 443.
- Regime: mais de 8 anos fechado; mais de 4 até 8 semiaberto; até 4 aberto; detenção não começa no fechado.
- Súmulas 269 e 440 do STJ; 718 e 719 do STF; HC 111.840 afastou o fechado obrigatório nos hediondos.$md$,
$md$CF/88: art. 5º, XLVI (individualização da pena) e LVII (presunção de inocência); art. 93, IX (fundamentação).
Código Penal: art. 14, parágrafo único; art. 16; art. 29, §1º; art. 33 e §§2º e 3º (regimes); art. 59 (circunstâncias judiciais); arts. 61 e 62 (agravantes); arts. 63 e 64 (reincidência e período depurador); arts. 65 e 66 (atenuantes); art. 67 (concurso de circunstâncias); art. 68 e parágrafo único (critério trifásico e concurso de causas); art. 155, §§1º e 4º; art. 157, §2º.
Código de Processo Penal: art. 387, II, III e §2º (sentença condenatória e detração).
Lei 8.072/1990 (crimes hediondos).
Súmulas do STJ: 231, 241, 269, 440, 443, 444, 545 e 630.
Súmulas do STF: 718 e 719.
STJ: Tema 585 (compensação entre confissão e reincidência, tese revisada em 2022); REsp 1.869.764 (manutenção da Súmula 231, 2024).
STF: Tema 158 (RE 597.270 — atenuante não reduz abaixo do mínimo); Tema 150 (maus antecedentes após o período depurador); HC 111.840 (regime inicial dos hediondos).$md$,
$md$[{"pergunta": "A confissão espontânea pode reduzir a pena abaixo do mínimo legal?", "resposta": "Não. Pela Súmula 231 do STJ, nenhuma atenuante pode levar a pena abaixo do mínimo legal na segunda fase. A súmula foi rediscutida, mas a Terceira Seção do STJ a manteve em agosto de 2024, acompanhando a tese vinculante do STF no Tema 158. Assim, se a pena-base já está no mínimo, a confissão é reconhecida, mas não produz redução; só as causas de diminuição da terceira fase podem levar a pena abaixo do mínimo."}, {"pergunta": "Como fica a pena de quem confessou, mas é reincidente?", "resposta": "Segundo o Tema 585 do STJ (tese revisada em 2022), a confissão e a reincidência se compensam integralmente na segunda fase, ainda que a reincidência seja específica, e a pena intermediária fica igual à pena-base. Se o réu for multirreincidente (várias condenações anteriores), a reincidência prepondera e a compensação é apenas proporcional, de modo que a pena ainda sobe um pouco."}, {"pergunta": "O juiz pode aumentar a pena-base porque o réu responde a outros processos?", "resposta": "Não. A Súmula 444 do STJ veda o uso de inquéritos policiais e ações penais em curso para agravar a pena-base, em respeito à presunção de inocência. Só condenações transitadas em julgado podem ser valoradas, como maus antecedentes (1ª fase) ou como reincidência (2ª fase), nunca a mesma condenação nas duas fases (Súmula 241 do STJ)."}, {"pergunta": "Duas causas de aumento da Parte Especial devem ser aplicadas juntas?", "resposta": "Não necessariamente. Pelo art. 68, parágrafo único, do CP, no concurso de causas de aumento ou de diminuição previstas na Parte Especial, o juiz pode limitar-se a um só aumento ou a uma só diminuição, prevalecendo a causa que mais aumente ou diminua. A regra é facultativa e não vale para as causas da Parte Geral (como a tentativa), que incidem sempre. No roubo, o aumento exige fundamentação concreta, e não a mera contagem de majorantes (Súmula 443 do STJ)."}, {"pergunta": "Reincidente condenado a 3 anos de reclusão precisa começar no fechado?", "resposta": "Não obrigatoriamente. A Súmula 269 do STJ admite o regime semiaberto aos reincidentes condenados a pena igual ou inferior a 4 anos, se as circunstâncias judiciais do art. 59 forem favoráveis. Se elas forem desfavoráveis, o juiz pode fixar o fechado, com fundamentação concreta. O que não se admite é regime mais gravoso baseado apenas na gravidade abstrata do crime (Súmula 440 do STJ e Súmulas 718 e 719 do STF)."}]$md$::jsonb,
$md$**Pegadinha 1:** "As qualificadoras incidem na terceira fase da dosimetria, juntamente com as causas de aumento." **Errado!** Qualificadoras **alteram os limites** da pena em abstrato e são consideradas **antes** das três fases.

**Pegadinha 2:** "O comportamento da vítima pode ser valorado negativamente para aumentar a pena-base." **Falso.** Para o STJ, essa circunstância é sempre **neutra ou favorável** ao réu.

**Pegadinha 3:** "O art. 68, parágrafo único, permite aplicar só a maior causa de aumento, inclusive entre causas da Parte Geral." **Errado!** A faculdade vale apenas para causas da **Parte Especial**.

**Macete:** fases = "**Base → Meio → Fim**": **Base** (art. 59, travada), **Meio** (agravantes e atenuantes, travada pela Súmula 231), **Fim** (frações, **destravada**). Circunstâncias judiciais = "**CU-AN-CO-PE-MO-CI-CO-CO**".$md$),

($md$b1000000-0000-4000-8000-000000000031$md$, $md$a1000000-0000-4000-8000-000000000012$md$, $md$Prescrição Penal (PPP e PPE — Arts. 107, IV, e 109 a 119 do CP)$md$, $md$Sanção Penal e Punibilidade — Conceito e natureza, prescrição x decadência, crimes imprescritíveis, tabela do art. 109, redução do art. 115, prescrição em abstrato, superveniente e retroativa, vedação da prescrição virtual, prescrição executória, multa, concurso de crimes, termos iniciais, causas suspensivas e interruptivas$md$,
$md$## Conceito e natureza

**Prescrição penal** é a **perda do direito de punir** (*jus puniendi*) ou do direito de **executar a pena** (*jus punitionis*) pelo Estado, em razão de sua **inércia** durante o prazo fixado em lei. É **causa de extinção da punibilidade** (art. 107, IV, do CP).

Fundamentos: o decurso do tempo faz desaparecer o interesse social na punição, enfraquece as provas e torna a pena desnecessária para a prevenção; além disso, a prescrição pune a inércia estatal e garante a **segurança jurídica**.

- É matéria de **ordem pública**: pode e deve ser reconhecida **de ofício**, em qualquer fase do processo (art. 61 do CPP).
- Tem natureza de **direito material** (está no CP). Por isso, a contagem segue o **art. 10 do CP**: **inclui-se o dia do começo**, e os prazos são contados pelo calendário comum, **não se suspendendo** em feriados ou férias.

### Prescrição x decadência penal
- **Prescrição:** atinge a **pretensão punitiva ou executória** do Estado; aplica-se a **todos** os crimes (salvo os imprescritíveis); admite **suspensão e interrupção**.
- **Decadência:** é a perda do **direito de queixa** (ação penal privada) ou de **representação** (ação pública condicionada), por não ter sido exercido no prazo de **6 meses**, contados do dia em que o ofendido **soube quem é o autor** do crime (art. 103 do CP; art. 38 do CPP). É prazo **fatal**: **não se suspende nem se interrompe**.

## Crimes imprescritíveis

A Constituição prevê apenas **duas** hipóteses:
1. **Racismo** (art. 5º, XLII): crime **inafiançável e imprescritível**, sujeito à pena de reclusão (Lei 7.716/1989). O **STF** reconheceu que a **injúria racial** é espécie do gênero racismo e, portanto, também é imprescritível (**HC 154.248**, 2021). Em seguida, a **Lei 14.532/2023** deslocou a injúria racial para a Lei 7.716/1989 (art. 2º-A).
2. **Ação de grupos armados**, civis ou militares, contra a **ordem constitucional e o Estado Democrático** (art. 5º, XLIV).

**Atenção:** os crimes **hediondos**, a **tortura**, o **tráfico** de drogas e o **terrorismo** são **inafiançáveis e insuscetíveis de graça ou anistia** (art. 5º, XLIII), mas **são prescritíveis**.

## Tabela do art. 109 do CP

A prescrição regula-se pelo **máximo da pena privativa de liberdade** cominada (antes do trânsito em julgado) ou pela **pena aplicada** (depois), conforme a tabela:

- pena **inferior a 1 ano**: **3 anos** (prazo elevado de 2 para 3 anos pela Lei 12.234/2010);
- **igual a 1 ano até 2 anos**: **4 anos**;
- **mais de 2 até 4 anos**: **8 anos**;
- **mais de 4 até 8 anos**: **12 anos**;
- **mais de 8 até 12 anos**: **16 anos**;
- **mais de 12 anos**: **20 anos**.

As **penas restritivas de direitos** prescrevem no mesmo prazo das privativas de liberdade que substituíram (art. 109, parágrafo único).

### Redução pela metade (art. 115)
Os prazos são **reduzidos de metade** quando o criminoso era, **ao tempo do crime**, **menor de 21 anos**, ou, **na data da sentença**, **maior de 70 anos**. Para o STJ, "sentença" é a **primeira decisão condenatória** (sentença ou acórdão que condena pela primeira vez); não se aplica a redução se o réu completa 70 anos depois de acórdão que apenas confirma a condenação.

## Espécies de prescrição

### 1. Prescrição da Pretensão Punitiva (PPP)
Ocorre **antes do trânsito em julgado** definitivo da condenação. **Apaga todos os efeitos** de eventual condenação: não gera reincidência, maus antecedentes nem título executivo civil. Subdivide-se em:

**a) PPP em abstrato (propriamente dita) — art. 109:**
- calculada pela **pena máxima** cominada ao crime, considerando as **causas de aumento** (pelo máximo) e de **diminuição** (pelo mínimo) que incidem;
- **não** se consideram as **agravantes e atenuantes** (salvo a redução do art. 115);
- pode ser reconhecida a qualquer tempo, desde o fato até o trânsito em julgado.

**b) PPP superveniente (intercorrente) — art. 110, §1º:**
- calculada pela **pena aplicada** na sentença, após o trânsito em julgado **para a acusação** (ou depois de improvido seu recurso);
- conta-se **para frente**: da publicação da sentença condenatória até o trânsito em julgado definitivo.

**c) PPP retroativa — art. 110, §1º:**
- também calculada pela **pena aplicada**, com trânsito em julgado para a acusação;
- conta-se **para trás**, entre os marcos interruptivos anteriores à sentença;
- desde a **Lei 12.234/2010**, "**não pode, em nenhuma hipótese, ter por termo inicial data anterior à da denúncia ou queixa**". Assim, o período entre o **fato** e o **recebimento da denúncia** só conta para a PPP em **abstrato**. A regra não retroage para fatos anteriores a maio de 2010, por ser mais gravosa.
- **Súmula 146 do STF:** a prescrição da ação penal regula-se pela pena concretizada na sentença, quando não há recurso da acusação.

**d) Prescrição virtual (antecipada, em perspectiva): inadmissível.**
É a tese de reconhecer a prescrição com base na pena que **provavelmente** seria aplicada no futuro. **Súmula 438 do STJ:** é **inadmissível** a extinção da punibilidade pela prescrição da pretensão punitiva com fundamento em **pena hipotética**, independentemente da existência ou sorte do processo penal. O STF tem o mesmo entendimento (Tema 239).

### 2. Prescrição da Pretensão Executória (PPE) — art. 110, caput
- Ocorre **após o trânsito em julgado** da condenação, quando o Estado não consegue **executar** a pena.
- Regula-se pela **pena aplicada**, e o prazo é **aumentado de 1/3 se o condenado for reincidente** (art. 110, caput).
- **Súmula 220 do STJ:** a reincidência **não influi** no prazo da prescrição da pretensão **punitiva** (o aumento de 1/3 vale só para a executória).
- Extingue **apenas a pena principal**; **subsistem os efeitos secundários** da condenação: **reincidência**, **maus antecedentes**, obrigação de **reparar o dano** (título executivo judicial no cível), entre outros.
- **Evasão ou revogação do livramento:** a prescrição é regulada pelo **tempo que resta** da pena (art. 113).
- **Termo inicial:** o art. 112, I, fala em trânsito em julgado **para a acusação**. O **STF (Tema 788, ARE 848.107)** fixou que o prazo da PPE só começa a correr com o trânsito em julgado **para ambas as partes**, entendimento aplicável aos casos em que o trânsito para a acusação não havia ocorrido até **12 de novembro de 2020**.

### Quadro comparativo
- **Momento:** PPP antes do trânsito; PPE depois.
- **Base de cálculo:** PPP em abstrato pela pena máxima; retroativa e superveniente pela pena aplicada; PPE pela pena aplicada.
- **Reincidência:** não aumenta a PPP (Súmula 220); aumenta a PPE em 1/3.
- **Efeitos:** PPP apaga todos; PPE só extingue a pena, mantendo os secundários.

## Prescrição da multa (art. 114)

- **2 anos**, quando a multa for a **única** pena cominada ou aplicada;
- no **mesmo prazo** estabelecido para a pena privativa de liberdade, quando a multa for **alternativa ou cumulativamente** cominada ou cumulativamente aplicada.
- As penas mais leves prescrevem **com as mais graves** (art. 118).

## Prescrição no concurso de crimes

- No caso de concurso de crimes, a extinção da punibilidade incidirá sobre a pena de **cada um, isoladamente** (art. 119).
- **Súmula 497 do STF:** quando se tratar de **crime continuado**, a prescrição regula-se pela pena imposta na sentença, **não se computando o acréscimo** decorrente da continuação.
- O mesmo raciocínio vale para o **concurso formal próprio**: despreza-se a exasperação.

## Termo inicial da PPP (art. 111)

A prescrição, antes de transitar em julgado a sentença final, começa a correr:
1. do dia em que o crime se **consumou**;
2. no caso de **tentativa**, do dia em que **cessou a atividade criminosa**;
3. nos crimes **permanentes**, do dia em que **cessou a permanência**;
4. nos de **bigamia** e nos de **falsificação ou alteração de assentamento do registro civil**, da data em que o fato se tornou **conhecido**;
5. nos crimes contra a **dignidade sexual** ou que envolvam **violência contra a criança e o adolescente**, previstos no CP ou em legislação especial, da data em que a vítima **completar 18 anos**, salvo se a esse tempo já houver sido proposta a ação penal (redação da Lei 14.344/2022).

## Causas impeditivas e suspensivas (art. 116)

Antes de passar em julgado a sentença final, a prescrição **não corre**:
1. enquanto não resolvida, em outro processo, **questão de que dependa o reconhecimento da existência do crime** (questão prejudicial);
2. enquanto o agente cumpre pena no **exterior**;
3. na pendência de **embargos de declaração** ou de **recursos aos Tribunais Superiores**, quando **inadmissíveis** (incluído pela Lei 13.964/2019);
4. enquanto não cumprido ou não rescindido o **acordo de não persecução penal** (incluído pela Lei 13.964/2019).

Depois do trânsito em julgado, a prescrição executória **não corre** durante o tempo em que o condenado está **preso por outro motivo** (parágrafo único).

Outras hipóteses legais: a **suspensão do processo** do réu citado por **edital** que não comparece nem constitui advogado (art. 366 do CPP), limitada, segundo a **Súmula 415 do STJ**, ao **máximo da pena cominada**; a **suspensão condicional do processo** (art. 89, §6º, da Lei 9.099/1995); e a imunidade parlamentar processual, quando a Casa susta o andamento da ação (art. 53, §5º, da CF).

## Causas interruptivas (art. 117)

O curso da prescrição **interrompe-se** (o prazo **recomeça do zero**):
1. pelo **recebimento** da denúncia ou da queixa;
2. pela **pronúncia**;
3. pela **decisão confirmatória da pronúncia**;
4. pela **publicação da sentença ou acórdão condenatórios recorríveis**;
5. pelo **início ou continuação do cumprimento da pena**;
6. pela **reincidência**.

Pontos importantes:
- **Súmula 191 do STJ:** a **pronúncia** é causa interruptiva da prescrição, **ainda que o Tribunal do Júri venha a desclassificar** o crime.
- O **STF** firmou que o **acórdão condenatório sempre interrompe** a prescrição, **inclusive quando confirma** a sentença condenatória de primeiro grau (HC 176.473).
- A sentença **absolutória** e a que reconhece a extinção da punibilidade **não** interrompem.
- **Comunicabilidade:** salvo os casos dos incisos V e VI, a interrupção produz efeitos **relativamente a todos os autores** do crime; nos crimes **conexos** que sejam objeto do mesmo processo, estende-se aos demais a interrupção relativa a qualquer deles (art. 117, §1º).
- Interrompida a prescrição, salvo a hipótese do inciso V, todo o prazo começa a correr, **novamente, do dia da interrupção** (art. 117, §2º).

## Prescrição da medida de segurança

- **Inimputável (absolvição imprópria):** a prescrição regula-se pela **pena máxima** cominada em abstrato ao crime.
- **Semi-imputável:** como há condenação com pena substituída por medida de segurança, regula-se pela **pena aplicada** e depois substituída.
- **Súmula 527 do STJ:** o tempo de duração da medida de segurança não deve ultrapassar o limite máximo da pena abstratamente cominada ao delito praticado.

## Esquema de revisão

- Prescrição é causa de extinção da punibilidade (art. 107, IV), de ordem pública e reconhecível de ofício; prazo penal (art. 10), inclui o dia do começo.
- Decadência: 6 meses do conhecimento da autoria; não se suspende nem se interrompe.
- Imprescritíveis: só racismo (inclusive injúria racial, HC 154.248 e Lei 14.532/2023) e ação de grupos armados; hediondos prescrevem.
- Tabela do art. 109: 3, 4, 8, 12, 16 e 20 anos; metade para menor de 21 no fato ou maior de 70 na sentença (art. 115).
- PPP em abstrato (pena máxima), superveniente e retroativa (pena aplicada); retroativa não vai antes da denúncia (Lei 12.234/2010); prescrição virtual é inadmissível (Súmula 438).
- PPE: pena aplicada + 1/3 se reincidente (Súmula 220 só afasta o aumento na PPP); subsistem efeitos secundários; termo inicial no trânsito para ambas as partes (Tema 788).
- Multa isolada: 2 anos (art. 114); concurso: crime a crime (art. 119); continuidade não entra no cálculo (Súmula 497).
- Suspendem: art. 116 (prejudicial, pena no exterior, recursos inadmissíveis, ANPP); interrompem: art. 117 (recebimento, pronúncia, confirmação, condenação recorrível, início da pena, reincidência).$md$,
$md$CF/88: art. 5º, XLII (racismo imprescritível), XLIII (crimes hediondos e equiparados) e XLIV (ação de grupos armados imprescritível); art. 53, §5º.
Código Penal: art. 10 (contagem do prazo penal); art. 103 (decadência); art. 107, IV (extinção da punibilidade); art. 109 e parágrafo único (tabela); art. 110, caput e §1º (prescrição executória, retroativa e superveniente — redação da Lei 12.234/2010); art. 111 (termo inicial da PPP — inciso V pela Lei 14.344/2022); art. 112 (termo inicial da PPE); art. 113; art. 114 (multa); art. 115 (redução pela metade); art. 116 (suspensão — incisos III e IV pela Lei 13.964/2019); art. 117 e §§1º e 2º (interrupção); art. 118; art. 119 (concurso de crimes).
Código de Processo Penal: art. 38 (decadência); art. 61 (reconhecimento de ofício); art. 366 (suspensão pela citação por edital).
Lei 7.716/1989 (crimes de racismo), art. 2º-A (injúria racial — Lei 14.532/2023).
Lei 9.099/1995, art. 89, §6º. Lei 12.234/2010. Lei 13.964/2019.
Súmulas do STF: 146 e 497.
Súmulas do STJ: 191, 220, 415, 438 e 527.
STF: HC 154.248 (injúria racial imprescritível); Tema 788 (ARE 848.107 — termo inicial da PPE); Tema 239 (prescrição virtual); HC 176.473 (acórdão confirmatório interrompe a prescrição).$md$,
$md$[{"pergunta": "Crimes hediondos são imprescritíveis?", "resposta": "Não. A Constituição só prevê duas hipóteses de imprescritibilidade: o racismo (art. 5º, XLII), que inclui a injúria racial segundo o STF (HC 154.248) e, hoje, também pela Lei 14.532/2023, e a ação de grupos armados contra a ordem constitucional e o Estado Democrático (art. 5º, XLIV). Os crimes hediondos, a tortura, o tráfico e o terrorismo são inafiançáveis e insuscetíveis de graça ou anistia (art. 5º, XLIII), mas prescrevem normalmente."}, {"pergunta": "Qual a diferença prática entre prescrição punitiva e executória?", "resposta": "A prescrição da pretensão punitiva ocorre antes do trânsito em julgado e apaga todos os efeitos da condenação: o réu não fica com reincidência, maus antecedentes nem título para indenização civil. A executória ocorre depois do trânsito em julgado e extingue apenas o cumprimento da pena; os efeitos secundários permanecem, inclusive a reincidência. Além disso, na executória o prazo aumenta de 1/3 se o condenado for reincidente."}, {"pergunta": "O juiz pode reconhecer a prescrição pela pena que provavelmente seria aplicada?", "resposta": "Não. Essa é a chamada prescrição virtual ou em perspectiva, que a Súmula 438 do STJ declara inadmissível: não se extingue a punibilidade pela prescrição da pretensão punitiva com fundamento em pena hipotética, independentemente da existência ou sorte do processo. O STF tem o mesmo entendimento. Até a sentença, só se reconhece a prescrição pela pena máxima em abstrato."}, {"pergunta": "A prescrição retroativa pode considerar o tempo entre o crime e a denúncia?", "resposta": "Para fatos posteriores à Lei 12.234/2010, não. Desde essa lei, o art. 110, §1º, do CP determina que a prescrição pela pena aplicada não pode, em nenhuma hipótese, ter por termo inicial data anterior à da denúncia ou queixa. O período entre o fato e o recebimento da denúncia só conta para a prescrição em abstrato, calculada pela pena máxima. Como a lei é mais gravosa, não retroage para fatos anteriores à sua vigência."}, {"pergunta": "Quando começa a correr a prescrição executória?", "resposta": "O art. 112, I, do CP fala em trânsito em julgado para a acusação, mas o STF, no Tema 788 (ARE 848.107), fixou que o prazo da prescrição executória só começa a correr com o trânsito em julgado para ambas as partes, pois antes disso o Estado não pode executar a pena. O entendimento vale para os casos em que o trânsito para a acusação não havia ocorrido até 12 de novembro de 2020."}]$md$::jsonb,
$md$**Pegadinha 1:** "A reincidência aumenta em 1/3 o prazo da prescrição da pretensão punitiva." **Errado!** O aumento vale só para a **executória**; na punitiva, a reincidência não influi (**Súmula 220 do STJ**).

**Pegadinha 2:** "No crime continuado, a prescrição considera a pena total, com o acréscimo da continuidade." **Falso.** O acréscimo **não se computa** (**Súmula 497 do STF**), e cada crime prescreve isoladamente (art. 119).

**Pegadinha 3:** "Admite-se a prescrição virtual para evitar processos inúteis." **Errado!** É **inadmissível** (**Súmula 438 do STJ**).

**Macete:** tabela do art. 109 = "**3-4-8-12-16-20**" para penas "**<1, 1-2, 2-4, 4-8, 8-12, >12**". Redução pela metade = "**21 no fato, 70 na sentença**". Interrompem (art. 117) = "**Re-Pro-Con-Pu-In-Rei**" (**Re**cebimento, **Pro**núncia, **Con**firmação, **Pu**blicação da condenação, **In**ício da pena, **Rei**ncidência).$md$)
on conflict (id) do update set materia_id = excluded.materia_id, titulo = excluded.titulo, subtitulo = excluded.subtitulo, explicacao_completa = excluded.explicacao_completa, base_legal = excluded.base_legal, duvidas_frequentes = excluded.duvidas_frequentes, dica_prova = excluded.dica_prova;
