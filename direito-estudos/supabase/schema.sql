-- =====================================================================
-- JURIS ESTUDOS — Script completo do Supabase
-- Cole tudo no SQL Editor do Supabase e clique em "Run".
-- Ordem: extensões → tabelas → índices → RLS → seed (6 matérias / 12 assuntos)
-- O script é idempotente: pode ser executado mais de uma vez.
-- =====================================================================

create extension if not exists "pgcrypto";

-- ---------------------------------------------------------------------
-- 1. TABELAS
-- ---------------------------------------------------------------------
create table if not exists public.materias (
  id               uuid primary key default gen_random_uuid(),
  nome             text not null,
  eixo             text not null,               -- Direito Privado, Direito Público, Propedêuticas...
  periodo_sugerido int  not null check (periodo_sugerido between 1 and 10),
  descricao        text,
  created_at       timestamptz not null default now()
);

create table if not exists public.assuntos (
  id                  uuid primary key default gen_random_uuid(),
  materia_id          uuid not null references public.materias(id) on delete cascade,
  titulo              text not null,
  subtitulo           text,
  explicacao_completa text not null,            -- Markdown
  base_legal          text,
  duvidas_frequentes  jsonb not null default '[]'::jsonb,  -- [{ "pergunta": "...", "resposta": "..." }]
  dica_prova          text,
  created_at          timestamptz not null default now(),
  constraint duvidas_eh_array check (jsonb_typeof(duvidas_frequentes) = 'array')
);

create index if not exists assuntos_materia_id_idx on public.assuntos(materia_id);
create index if not exists materias_periodo_idx   on public.materias(periodo_sugerido);

-- ---------------------------------------------------------------------
-- 2. ROW LEVEL SECURITY — somente usuários autenticados podem LER
-- ---------------------------------------------------------------------
alter table public.materias enable row level security;
alter table public.assuntos enable row level security;

drop policy if exists "Autenticados podem ler materias" on public.materias;
create policy "Autenticados podem ler materias"
  on public.materias for select
  using (auth.role() = 'authenticated');

drop policy if exists "Autenticados podem ler assuntos" on public.assuntos;
create policy "Autenticados podem ler assuntos"
  on public.assuntos for select
  using (auth.role() = 'authenticated');

-- Anônimos não leem nada; inserções/edições só pelo painel do Supabase (service role).
revoke all on public.materias from anon;
revoke all on public.assuntos from anon;
grant select on public.materias to authenticated;
grant select on public.assuntos to authenticated;

-- ---------------------------------------------------------------------
-- 2b. ASSUNTOS SALVOS ("Meus estudos") — cada aluno só acessa os próprios
-- ---------------------------------------------------------------------
create table if not exists public.assuntos_salvos (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  assunto_id uuid not null references public.assuntos(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, assunto_id)
);

create index if not exists assuntos_salvos_user_idx on public.assuntos_salvos(user_id, created_at desc);

alter table public.assuntos_salvos enable row level security;

drop policy if exists "Aluno le os proprios salvos" on public.assuntos_salvos;
create policy "Aluno le os proprios salvos"
  on public.assuntos_salvos for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Aluno salva para si" on public.assuntos_salvos;
create policy "Aluno salva para si"
  on public.assuntos_salvos for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Aluno remove os proprios salvos" on public.assuntos_salvos;
create policy "Aluno remove os proprios salvos"
  on public.assuntos_salvos for delete
  to authenticated
  using (auth.uid() = user_id);

revoke all on public.assuntos_salvos from anon;
grant select, insert, delete on public.assuntos_salvos to authenticated;

-- ---------------------------------------------------------------------
-- 3. SEED — 6 matérias (IDs fixos para referência)
-- ---------------------------------------------------------------------
insert into public.materias (id, nome, eixo, periodo_sugerido, descricao) values
('a1000000-0000-4000-8000-000000000001', 'Introdução ao Estudo do Direito', 'Propedêuticas', 1,
 'Conceitos fundamentais do Direito: norma jurídica, fontes, interpretação e aplicação da lei no tempo e no espaço.'),
('a1000000-0000-4000-8000-000000000002', 'Direito Constitucional I', 'Direito Público', 2,
 'Teoria da Constituição, direitos e garantias fundamentais, remédios constitucionais e controle de constitucionalidade.'),
('a1000000-0000-4000-8000-000000000003', 'Direito Civil: Parte Geral', 'Direito Privado', 3,
 'Pessoas naturais e jurídicas, bens, fatos e negócios jurídicos, prescrição e decadência.'),
('a1000000-0000-4000-8000-000000000004', 'Direito Penal: Teoria do Crime', 'Direito Público', 4,
 'Conceito analítico de crime: fato típico, ilicitude e culpabilidade; excludentes e erro.'),
('a1000000-0000-4000-8000-000000000005', 'Processo Civil: Petição Inicial e Resposta do Réu', 'Direito Processual', 5,
 'Fase postulatória do procedimento comum no CPC/2015: petição inicial, contestação, reconvenção e revelia.'),
('a1000000-0000-4000-8000-000000000006', 'Direito do Trabalho', 'Direito Social', 7,
 'Relação de emprego, contrato de trabalho, jornada, remuneração e as alterações da Reforma Trabalhista (Lei 13.467/2017).')
on conflict (id) do update set
  nome = excluded.nome, eixo = excluded.eixo,
  periodo_sugerido = excluded.periodo_sugerido, descricao = excluded.descricao;

-- ---------------------------------------------------------------------
-- 4. SEED — 12 assuntos (2 por matéria)
-- Textos em Markdown com dollar-quoting ($$ ... $$), dispensando escape de aspas.
-- Cada assunto: explicação aprofundada + esquema de revisão, base legal,
-- 5 dúvidas frequentes e pegadinhas de prova.
-- ---------------------------------------------------------------------
insert into public.assuntos (id, materia_id, titulo, subtitulo, explicacao_completa, base_legal, duvidas_frequentes, dica_prova) values

-- =====================================================================
-- INTRODUÇÃO AO ESTUDO DO DIREITO (1º)
-- =====================================================================
('b1000000-0000-4000-8000-000000000001', 'a1000000-0000-4000-8000-000000000001',
 'Fontes do Direito',
 'De onde nasce a norma jurídica: lei, costume, analogia, princípios, jurisprudência, doutrina e equidade',
$$## O que são fontes do Direito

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

- Fonte material = fatores que geram a norma; fonte formal = forma como a norma aparece.
- Fonte formal primária = lei; secundárias = analogia, costumes e princípios (art. 4º LINDB).
- Costume = uso reiterado + convicção de obrigatoriedade; contra legem não vale.
- Analogia penal só in bonam partem; analogia tributária não cria tributo.
- Precedentes do art. 927 do CPC são de observância obrigatória; distinguishing e overruling permitem afastá-los com fundamentação.
- Equidade só quando a lei autorizar (art. 140, parágrafo único, CPC).$$,
$$CF/88: art. 5º, II (legalidade) e XXXIX (legalidade penal); art. 59 (espécies normativas); art. 103-A (súmula vinculante).
LINDB (Decreto-Lei 4.657/1942): art. 2º (só lei revoga lei); art. 4º (analogia, costumes e princípios gerais); art. 5º (fins sociais e bem comum).
CPC/2015: art. 140 e parágrafo único (vedação ao non liquet; equidade só quando a lei permitir); arts. 926 e 927 (precedentes); art. 489, §1º, V e VI (fundamentação com precedentes).
Código Civil: art. 113 (usos do lugar); art. 413 e art. 944, parágrafo único (equidade).
CTN, art. 108, §1º (analogia não cria tributo). CP, art. 1º. CLT, art. 8º.
Lei 9.307/1996, art. 2º (arbitragem por equidade).
Súmula 370 do STJ (cheque pré-datado).$$,
$$[
 {"pergunta": "Costume pode revogar lei?", "resposta": "Não. O costume contra legem não revoga norma legal no Direito brasileiro, e o simples desuso também não. A lei só deixa de vigorar quando outra lei a revoga (art. 2º da LINDB), salvo se for temporária. O costume atua secundum legem (quando a lei remete a ele) e praeter legem (para suprir lacunas)."},
 {"pergunta": "Qual a diferença entre analogia e interpretação extensiva?", "resposta": "Na analogia há lacuna: não existe norma para o caso e se aplica uma norma feita para situação semelhante. Na interpretação extensiva existe norma, mas seu texto disse menos do que queria dizer, e o intérprete apenas amplia o alcance das palavras. A distinção importa no Direito Penal: a analogia contra o réu é proibida, enquanto a interpretação extensiva é admitida por parte da doutrina e da jurisprudência."},
 {"pergunta": "Súmula é fonte do Direito?", "resposta": "As súmulas vinculantes do STF (art. 103-A da CF) obrigam o Judiciário e a Administração Pública, por isso a doutrina majoritária as trata como fonte formal. As súmulas comuns do STF e do STJ não têm efeito vinculante pela Constituição, mas o art. 927, IV, do CPC determina que juízes e tribunais as observem, o que reforçou muito sua força normativa."},
 {"pergunta": "O que são distinguishing e overruling?", "resposta": "São técnicas para não aplicar um precedente. No distinguishing, o juiz mostra que o caso concreto tem particularidades que o diferenciam do caso que gerou o precedente. No overruling, o próprio tribunal que criou o precedente o supera, por mudança social, legislativa ou de entendimento. Em ambos os casos a fundamentação é obrigatória (art. 489, §1º, VI, e art. 927, §§2º a 4º, do CPC)."},
 {"pergunta": "Doutrina obriga o juiz?", "resposta": "Não. A doutrina é fonte indireta ou não formal: tem força persuasiva, orienta a interpretação e frequentemente é citada nas decisões, mas o juiz não está vinculado a ela. Os Enunciados das Jornadas de Direito Civil do CJF, por exemplo, são muito usados em provas e decisões, mas não têm força obrigatória."}
]$$::jsonb,
$$**Pegadinha 1:** "Na omissão da lei, o juiz pode decidir livremente por equidade." **Errado!** A equidade não está no art. 4º da LINDB; só cabe quando a lei autorizar (art. 140, parágrafo único, do CPC). Cuidado, porém, com a **CLT**: o art. 8º menciona expressamente a equidade como fonte supletiva no Direito do Trabalho.

**Pegadinha 2:** "O desuso prolongado revoga a lei." **Falso.** O costume contra legem não é aceito no Brasil.

**Macete:** a ordem do art. 4º da LINDB é **A**nalogia, **C**ostumes, **P**rincípios: "**ACP**".$$),

('b1000000-0000-4000-8000-000000000002', 'a1000000-0000-4000-8000-000000000001',
 'LINDB: Vigência e Aplicação da Lei no Tempo',
 'Vacatio legis, revogação, antinomias, repristinação, direito adquirido e a segurança jurídica da Lei 13.655/2018',
$$## O que é a LINDB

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

- Vacatio padrão: 45 dias no Brasil; 3 meses no exterior.
- Republicação antes da vigência reinicia o prazo; depois da vigência, é lei nova.
- Revogação: expressa ou tácita; total (ab-rogação) ou parcial (derrogação).
- Antinomias: hierárquico, cronológico e especialidade.
- Repristinação só expressa; efeito repristinatório decorre da inconstitucionalidade.
- Lei nova respeita ato jurídico perfeito, direito adquirido e coisa julgada.
- Penal: lei benéfica retroage sempre.$$,
$$LINDB (Decreto-Lei 4.657/1942; nome dado pela Lei 12.376/2010):
art. 1º e §§1º, 3º e 4º (vacatio legis e correções);
art. 2º e §§1º a 3º (continuidade, revogação e repristinação);
art. 3º (obrigatoriedade); art. 6º e §§ (ato jurídico perfeito, direito adquirido e coisa julgada);
arts. 7º, 10 e 17 (lei no espaço);
arts. 20 a 30 (segurança jurídica — Lei 13.655/2018).
CF/88: art. 5º, XXXVI (garantias) e XL (retroatividade penal benéfica).
LC 95/1998: art. 8º e §1º (cláusula de vigência e contagem); art. 9º (revogação expressa).
CC: art. 139, III (erro de direito); art. 1.787 (lei da sucessão).
CP: arts. 2º, 3º e 21. Decreto-Lei 3.688/1941 (LCP), art. 8º.
Lei 9.868/1999, art. 11, §2º. Súmula Vinculante 1.$$,
$$[
 {"pergunta": "Uma lei publicada sem cláusula de vigência entra em vigor quando?", "resposta": "Quarenta e cinco dias depois de oficialmente publicada (art. 1º da LINDB). Inclui-se o dia da publicação e o último dia do prazo, e a lei entra em vigor no dia seguinte ao término (LC 95/1998, art. 8º, §1º)."},
 {"pergunta": "Repristinação e efeito repristinatório são a mesma coisa?", "resposta": "Não. A repristinação depende de previsão expressa na nova lei (art. 2º, §3º, LINDB). O efeito repristinatório decorre da declaração de inconstitucionalidade: como a lei inconstitucional é nula, ela nunca revogou validamente a anterior, que volta a valer. Na cautelar em ADI, isso está previsto no art. 11, §2º, da Lei 9.868/1999."},
 {"pergunta": "Lei geral posterior revoga lei especial anterior?", "resposta": "Em regra, não. Pelo art. 2º, §2º, da LINDB, a lei nova que estabelece disposições gerais ou especiais a par das já existentes não revoga nem modifica a anterior. As duas convivem, cada uma em seu campo. Só haverá revogação se a lei geral nova for incompatível com a especial ou regular inteiramente a matéria."},
 {"pergunta": "Lei nova pode atingir contrato assinado antes dela?", "resposta": "O ato jurídico perfeito é protegido (art. 5º, XXXVI, CF e art. 6º LINDB). O STF entende que essa proteção vale inclusive contra normas de ordem pública e que mesmo os efeitos futuros de contratos antigos não podem ser alterados por lei nova (vedação à retroatividade mínima), ressalvadas normas constitucionais originárias."},
 {"pergunta": "Servidor público tem direito adquirido às regras da carreira vigentes quando tomou posse?", "resposta": "Não. Para o STF, não existe direito adquirido a regime jurídico: a lei pode alterar a forma de cálculo de gratificações, adicionais e outras regras estatutárias. O que se garante é a irredutibilidade do valor nominal da remuneração (art. 37, XV, da CF)."}
]$$::jsonb,
$$**Pegadinha 1:** "Revogada a lei revogadora, a lei revogada volta automaticamente a vigorar." **FALSO.** Não existe repristinação tácita no Brasil (art. 2º, §3º).

**Pegadinha 2:** confundir os **45 dias** (território nacional) com os **3 meses** (Estados estrangeiros).

**Pegadinha 3:** "A correção do texto de lei já em vigor reinicia a vacatio legis." **Errado:** depois da vigência, a correção é considerada **lei nova** (art. 1º, §4º). Só a republicação **antes** da vigência reinicia o prazo.$$),

-- =====================================================================
-- DIREITO CONSTITUCIONAL I (2º)
-- =====================================================================
('b1000000-0000-4000-8000-000000000003', 'a1000000-0000-4000-8000-000000000002',
 'Remédios Constitucionais',
 'Habeas corpus, mandado de segurança, mandado de injunção, habeas data e ação popular: cabimento, legitimidade, prazos e súmulas',
$$## O que são remédios constitucionais

São **garantias** fundamentais de natureza processual, previstas na Constituição para proteger direitos quando ameaçados ou violados, em especial pelo Poder Público. A doutrina distingue:

- **Direito:** o bem jurídico protegido (liberdade, intimidade, patrimônio público).
- **Garantia:** o instrumento que assegura esse direito.

Os cinco remédios do art. 5º são **ações constitucionais**: habeas corpus, mandado de segurança, mandado de injunção, habeas data e ação popular. O direito de petição e o direito de certidão (art. 5º, XXXIV) são considerados remédios **administrativos**.

## 1. Habeas corpus (art. 5º, LXVIII)

**Protege:** a **liberdade de locomoção** (ir, vir e permanecer) contra violência ou coação ilegal, atual ou iminente.

**Espécies:**
- **Preventivo:** diante de ameaça; resulta em salvo-conduto.
- **Repressivo ou liberatório:** a restrição já ocorreu; resulta em alvará de soltura.
- **De ofício:** o juiz ou tribunal concede sem pedido, quando verifica a ilegalidade (art. 654, §2º, do CPP).

**Legitimidade ativa:** **qualquer pessoa**, física ou jurídica, nacional ou estrangeira, com ou sem advogado, inclusive o analfabeto (com alguém assinando a seu rogo) e o próprio paciente. Quem impetra é o **impetrante**; quem sofre a coação é o **paciente**. Pessoa jurídica pode impetrar em favor de pessoa física, mas **não pode ser paciente**.

**Legitimidade passiva:** autoridade pública (coator) e, segundo a doutrina e a jurisprudência, também particulares (ex.: hospital que retém paciente por falta de pagamento).

**Gratuidade:** sim (art. 5º, LXXVII).

**Não cabe habeas corpus:**
- quanto ao **mérito** de punições disciplinares militares (art. 142, §2º), mas cabe para examinar a legalidade (competência, cerimonial, pena prevista em lei);
- contra decisão condenatória a **pena de multa**, ou em processo em que ela seja a única cominada (Súmula 693 do STF);
- quando já **extinta** a pena privativa de liberdade (Súmula 695 do STF);
- para discutir afastamento de cargo público ou questões puramente patrimoniais, sem risco à liberdade.

O HC **não admite dilação probatória**: a ilegalidade deve ser demonstrada de plano, por documentos.

## 2. Mandado de segurança (art. 5º, LXIX e LXX; Lei 12.016/2009)

**Protege:** **direito líquido e certo** não amparado por habeas corpus ou habeas data, contra ato ilegal ou abusivo de **autoridade pública** ou de agente de pessoa jurídica no exercício de atribuições do Poder Público (ex.: diretor de universidade privada ao praticar ato de ensino delegado).

**Direito líquido e certo** é aquele cujos **fatos** são comprovados de plano, por **prova pré-constituída**. Não há instrução probatória no MS. A controvérsia sobre matéria **de direito**, por mais complexa, não impede a concessão (Súmula 625 do STF).

**Prazo:** **120 dias**, contados da ciência do ato impugnado (art. 23). É prazo **decadencial**, considerado constitucional pelo STF (Súmula 632). Perdido o prazo, o interessado ainda pode discutir o direito pelas vias ordinárias.

**Partes:** impetrante; autoridade coatora (presta informações em 10 dias); pessoa jurídica a que a autoridade se vincula (é a verdadeira parte passiva e deve ser cientificada); Ministério Público como fiscal da ordem jurídica.

**Não cabe mandado de segurança (art. 5º da Lei 12.016/2009 e súmulas):**
- contra ato do qual caiba **recurso administrativo com efeito suspensivo**, independentemente de caução;
- contra **decisão judicial** da qual caiba **recurso com efeito suspensivo** (Súmula 267 do STF);
- contra decisão judicial **transitada em julgado** (Súmula 268 do STF);
- contra **lei em tese** (Súmula 266 do STF), pois a lei geral e abstrata ainda não lesou ninguém (cabe, porém, contra lei de efeitos concretos);
- como **substituto de ação de cobrança** (Súmula 269 do STF); a concessão não produz efeitos patrimoniais quanto a período anterior à impetração (Súmula 271).

**Outros pontos:** não cabem honorários advocatícios no MS (art. 25 e Súmula 512 do STF); cabe liminar quando houver fundamento relevante e risco de ineficácia da medida (art. 7º, III). O STF declarou inconstitucionais as vedações genéricas de liminar previstas no art. 7º, §2º, e no art. 22, §2º, da lei (ADI 4296).

### Mandado de segurança coletivo (art. 5º, LXX)
Pode ser impetrado por:
- **partido político** com representação no Congresso Nacional;
- **organização sindical, entidade de classe ou associação** legalmente constituída e **em funcionamento há pelo menos 1 ano**, em defesa de seus membros ou associados.

Para o STF, o requisito de 1 ano se aplica **apenas às associações**. A impetração por entidade de classe **independe de autorização** dos associados (Súmula 629 do STF), e cabe ainda que a pretensão interesse só a parte da categoria (Súmula 630).

## 3. Mandado de injunção (art. 5º, LXXI; Lei 13.300/2016)

**Protege:** direitos e liberdades constitucionais e prerrogativas inerentes à nacionalidade, à soberania e à cidadania cujo exercício esteja **inviabilizado pela falta de norma regulamentadora**. Ataca a **omissão** legislativa ou administrativa, total ou parcial.

**Requisitos:** norma constitucional de eficácia limitada que dependa de regulamentação + omissão do poder competente + inviabilidade do exercício do direito.

**Efeitos:** o STF abandonou a posição **não concretista** (apenas comunicar a mora) a partir dos MIs 670, 708 e 712 (greve dos servidores públicos, aplicando-se por analogia a Lei 7.783/1989). A Lei 13.300/2016 adotou a **teoria concretista intermediária**: reconhecida a mora, o tribunal fixa **prazo razoável** para a edição da norma e, se não cumprido, estabelece as condições para o exercício do direito (art. 8º). A decisão tem eficácia **inter partes**, podendo ser estendida **ultra partes ou erga omnes** quando isso for inerente ao direito ou necessário ao seu exercício (art. 9º).

**MI coletivo (art. 12 da lei):** Ministério Público, partido político com representação no Congresso, organização sindical, entidade de classe ou associação (há pelo menos 1 ano) e Defensoria Pública.

## 4. Habeas data (art. 5º, LXXII; Lei 9.507/1997)

**Protege:** o direito de **conhecer** informações relativas à **pessoa do impetrante** constantes de registros ou bancos de dados de entidades governamentais ou de **caráter público** (ex.: SPC e Serasa), e de **retificar** esses dados. A lei acrescenta a **anotação** de contestação ou explicação sobre dado verdadeiro mas justificável (art. 7º, III).

**Requisito:** prova da **recusa administrativa**, ou do decurso de **10 dias** sem decisão (acesso) ou de **15 dias** (retificação) (art. 8º, parágrafo único, da lei e Súmula 2 do STJ). Sem isso, falta interesse de agir.

**Características:** ação **personalíssima** (não serve para dados de terceiros, salvo herdeiros ou cônjuge do falecido, segundo a jurisprudência); **gratuita** (art. 5º, LXXVII); exige advogado.

## 5. Ação popular (art. 5º, LXXIII; Lei 4.717/1965)

**Objetivo:** anular ato **lesivo** ao patrimônio público ou de entidade de que o Estado participe, à **moralidade administrativa**, ao **meio ambiente** e ao patrimônio histórico e cultural.

**Legitimidade ativa:** apenas o **cidadão**, isto é, o eleitor no gozo dos direitos políticos, que prova essa condição com o título de eleitor (art. 1º, §3º). Pessoa jurídica não pode propor (Súmula 365 do STF), nem o Ministério Público como autor, embora atue como fiscal e possa **assumir** a ação se o autor desistir (art. 9º).

**Custas:** o autor é isento de custas e do ônus da sucumbência, **salvo comprovada má-fé**.

**Lesividade:** para o STF, não é necessária a comprovação de prejuízo material aos cofres públicos; a ofensa à moralidade administrativa basta (Tema 836 da repercussão geral).

**Prazo:** prescreve em **5 anos** (art. 21).

**Competência:** é do **juízo de primeiro grau**, mesmo contra o Presidente da República; não há foro por prerrogativa de função em ação popular.

## Quadro-resumo

- **HC:** liberdade de locomoção · qualquer pessoa · gratuito · dispensa advogado.
- **MS:** direito líquido e certo residual · 120 dias · exige advogado · sem honorários.
- **MI:** falta de norma regulamentadora · concretista intermediária.
- **HD:** dados da própria pessoa · exige recusa prévia · gratuito.
- **Ação popular:** cidadão eleitor · patrimônio público, moralidade, meio ambiente · isento salvo má-fé · 5 anos.$$,
$$CF/88, art. 5º:
XXXIII e XXXIV (direito à informação, petição e certidão);
LXVIII (habeas corpus); LXIX e LXX (mandado de segurança individual e coletivo);
LXXI (mandado de injunção); LXXII (habeas data); LXXIII (ação popular);
LXXVII (gratuidade do HC e do HD). Art. 142, §2º (HC e punições militares).
Lei 12.016/2009 (MS): arts. 1º, 5º, 7º, 21, 22, 23 e 25.
Lei 13.300/2016 (MI): arts. 8º, 9º e 12. Lei 9.507/1997 (HD): arts. 7º e 8º.
Lei 4.717/1965 (Ação Popular): arts. 1º, 9º e 21. CPP, arts. 647 a 667 (HC).
Súmulas do STF: 266, 267, 268, 269, 271, 365, 430, 512, 625, 629, 630, 632, 693 e 695. Súmula 2 do STJ.$$,
$$[
 {"pergunta": "Pessoa jurídica pode propor ação popular ou impetrar habeas corpus?", "resposta": "Ação popular, não: só o cidadão eleitor tem legitimidade (Súmula 365 do STF). Habeas corpus, sim: qualquer pessoa pode impetrar, inclusive pessoa jurídica, mas sempre em favor de uma pessoa física, porque a pessoa jurídica não tem liberdade de locomoção e não pode ser paciente."},
 {"pergunta": "Perdi o prazo de 120 dias do mandado de segurança. Perdi o direito?", "resposta": "Não. O prazo é decadencial apenas para a via do mandado de segurança. O direito material continua podendo ser discutido em ação de procedimento comum, na qual inclusive é possível produzir provas. O prazo não se suspende nem se interrompe, e o pedido de reconsideração administrativa não o reabre (Súmula 430 do STF)."},
 {"pergunta": "Qual a diferença entre mandado de injunção e ADO?", "resposta": "Ambos combatem omissão normativa. O MI é controle concreto: é proposto por quem tem o direito inviabilizado, em qualquer tribunal competente, com efeitos em regra inter partes. A ADO é controle abstrato: é proposta pelos legitimados do art. 103 da CF perante o STF e tem efeitos gerais, com ciência ao Poder competente para adotar as providências."},
 {"pergunta": "Posso usar habeas data para conseguir informações sobre um processo administrativo que envolve terceiros?", "resposta": "Não. O habeas data protege apenas informações relativas à pessoa do impetrante. Para documentos de interesse particular, coletivo ou geral, o caminho é o pedido administrativo com base no direito de certidão e na Lei de Acesso à Informação (Lei 12.527/2011); se houver recusa ilegal, cabe mandado de segurança."},
 {"pergunta": "Cabe mandado de segurança contra uma lei?", "resposta": "Contra lei em tese, não (Súmula 266 do STF), porque a lei geral e abstrata ainda não lesou direito concreto de ninguém: para isso existe o controle abstrato de constitucionalidade. Cabe, porém, contra lei de efeitos concretos (que na prática é um ato administrativo em forma de lei) e contra o ato concreto praticado com base na lei, alegando-se a inconstitucionalidade de forma incidental."}
]$$::jsonb,
$$**Pegadinha 1:** "O habeas data pode ser usado para obter certidões de interesse coletivo." **Errado!** O HD protege dados **da pessoa do impetrante**. Para o resto, direito de certidão e, se negado, mandado de segurança.

**Pegadinha 2:** "O mandado de segurança coletivo de sindicato exige 1 ano de funcionamento e autorização expressa dos filiados." **Errado duas vezes:** o requisito de 1 ano é só para **associações**, e a autorização é **dispensada** (Súmula 629 do STF).

**Pegadinha 3:** gratuidade. São gratuitos o **HC** e o **HD**. A ação popular é isenta de custas **salvo má-fé**. O MS não é gratuito, mas não gera honorários.$$),

('b1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000002',
 'Controle de Constitucionalidade',
 'Tipos de inconstitucionalidade, controle difuso e concentrado, ADI, ADC, ADO e ADPF, legitimados, procedimento e efeitos',
$$## Fundamento

O controle de constitucionalidade decorre de dois atributos da Constituição:
- **Supremacia:** a Constituição está no topo do ordenamento; toda norma inferior retira dela seu fundamento de validade.
- **Rigidez:** a Constituição só pode ser alterada por um processo mais difícil que o das leis comuns (art. 60), o que a diferencia delas.

Por isso, uma lei incompatível com a Constituição é **inválida**. No Brasil, prevalece a ideia de que a lei inconstitucional é **nula** (ato nulo, efeitos ex tunc), embora o STF admita modular os efeitos.

## Parâmetro e objeto

- **Parâmetro (norma de referência):** a Constituição, incluindo o ADCT, os princípios implícitos e os **tratados de direitos humanos aprovados pelo rito do art. 5º, §3º** (equivalentes a emendas constitucionais). O preâmbulo **não** serve de parâmetro (STF).
- **Objeto:** a norma questionada (lei, medida provisória, decreto autônomo, emenda constitucional etc.). Normas constitucionais **originárias** não podem ser objeto de controle: no Brasil, não se admite a tese de "normas constitucionais inconstitucionais" (STF, ADI 815).

## Tipos de inconstitucionalidade

### Quanto à conduta
- **Por ação:** o Poder Público edita norma contrária à Constituição.
- **Por omissão:** o Poder Público deixa de editar norma que a Constituição exige. Pode ser total ou parcial.

### Quanto ao vício
- **Formal (nomodinâmica):** vício no **processo** de elaboração.
  - **Orgânica:** órgão incompetente (ex.: lei estadual sobre direito penal, competência privativa da União, art. 22, I).
  - **Propriamente dita, subjetiva:** vício de **iniciativa** (ex.: lei de iniciativa parlamentar sobre regime de servidores, matéria reservada ao Chefe do Executivo, art. 61, §1º). A sanção do Executivo **não convalida** esse vício.
  - **Propriamente dita, objetiva:** vício nas demais fases (ex.: lei complementar aprovada por maioria simples).
  - **Por violação de pressupostos objetivos:** ex.: medida provisória sem relevância e urgência.
- **Material (nomoestática):** o **conteúdo** da norma contraria a Constituição (ex.: lei que institui pena de morte em tempo de paz).

### Quanto à extensão
- **Total** ou **parcial**. O STF pode declarar a inconstitucionalidade de uma **única palavra**, porque, diferentemente do veto, não está limitado a dispositivos inteiros.

### Quanto ao momento
- **Originária:** a norma nasceu depois da Constituição e já nasceu incompatível.
- **Superveniente:** a norma era anterior e se tornou incompatível com a nova Constituição. **O STF não admite inconstitucionalidade superveniente**: a norma anterior incompatível é simplesmente **não recepcionada** (revogada). Por isso não cabe ADI contra norma anterior à CF/88; o instrumento adequado é a **ADPF**.

## Momentos do controle

- **Preventivo:** antes de a norma existir. Exemplos: CCJ do Legislativo; **veto jurídico** do Presidente (art. 66, §1º); e, no Judiciário, **mandado de segurança impetrado por parlamentar** contra a tramitação de PEC que viole cláusula pétrea ou contra projeto que desrespeite o processo legislativo.
- **Repressivo:** depois da norma pronta. Em regra é judicial, mas há exceções: o Congresso pode sustar atos normativos do Executivo que exorbitem do poder regulamentar (art. 49, V) e rejeitar medida provisória inconstitucional (art. 62, §5º).

## Sistemas: o Brasil adota o misto

### Controle difuso (concreto, incidental, por via de exceção)
Origem norte-americana (*Marbury v. Madison*, 1803).

- Feito por **qualquer juiz ou tribunal**, em **qualquer processo**.
- A inconstitucionalidade é **questão prejudicial** (fundamento), não o pedido principal. Ex.: o contribuinte pede a restituição do tributo e alega, como fundamento, que a lei que o criou é inconstitucional.
- Efeitos, em regra, **inter partes** e **ex tunc**.
- Chega ao STF por **recurso extraordinário** (art. 102, III), que exige **repercussão geral** (art. 102, §3º). A tese fixada em repercussão geral passa a orientar todos os tribunais (art. 927, III, CPC).

**Cláusula de reserva de plenário (art. 97):** nos tribunais, a inconstitucionalidade só pode ser declarada pela **maioria absoluta** dos membros do tribunal ou de seu órgão especial. A turma ou câmara deve remeter a questão ao plenário (incidente dos arts. 948 a 950 do CPC). Exceções: quando já houver pronunciamento do próprio plenário ou do STF sobre a questão (art. 949, parágrafo único, CPC). A **Súmula Vinculante 10** impede o "drible": viola a cláusula a decisão de órgão fracionário que, embora não declare expressamente a inconstitucionalidade, **afasta a incidência** da lei.

**Senado Federal (art. 52, X):** compete-lhe suspender a execução de lei declarada inconstitucional por decisão definitiva do STF no controle difuso. No julgamento das ADIs 3406 e 3470 (2017), o STF entendeu que a própria decisão do Plenário já tem efeitos gerais e que a resolução do Senado serve para **dar publicidade** a ela (tendência de "abstrativização" do controle difuso).

### Controle concentrado (abstrato, principal, por via de ação)
Origem austríaca (Hans Kelsen). Exercido pelo **STF**, tendo a CF como parâmetro, e pelos **Tribunais de Justiça**, tendo a Constituição Estadual como parâmetro (art. 125, §2º, vedada a atribuição da legitimidade a um único órgão).

É um **processo objetivo**: não há partes nem lide, mas a defesa da ordem constitucional. Consequências: não cabe desistência (art. 5º da Lei 9.868/1999); não cabe intervenção de terceiros, mas se admite o **amicus curiae** (art. 7º, §2º); não há prazo para propositura; e a decisão é irrecorrível, salvo embargos de declaração, sem cabimento de ação rescisória (art. 26).

## As ações do controle concentrado

1. **ADI (art. 102, I, a):** declara a inconstitucionalidade de lei ou ato normativo **federal ou estadual** (e distrital, quando no exercício de competência estadual) posterior à CF/88.
2. **ADC (art. 102, I, a):** declara a constitucionalidade de lei ou ato normativo **federal**. Exige demonstração de **controvérsia judicial relevante** (art. 14, III, da Lei 9.868/1999), pois a lei já se presume constitucional. ADI e ADC têm **natureza dúplice** (ambivalente): a improcedência de uma equivale à procedência da outra (art. 24).
3. **ADO (art. 103, §2º):** combate a omissão. Declarada a inconstitucionalidade, o STF dá **ciência ao Poder competente**; se a omissão for de órgão administrativo, ele deve agir em **30 dias**.
4. **ADPF (art. 102, §1º; Lei 9.882/1999):** evita ou repara lesão a **preceito fundamental**. Cabe contra atos que não podem ser objeto de ADI: **lei municipal** em face da CF, **norma anterior à CF/88** e até atos não normativos. É **subsidiária**: não cabe se houver outro meio eficaz para sanar a lesividade (art. 4º, §1º).

## Legitimados (art. 103)

1. Presidente da República;
2. Mesa do Senado Federal;
3. Mesa da Câmara dos Deputados;
4. Mesa de Assembleia Legislativa ou da Câmara Legislativa do DF;
5. Governador de Estado ou do DF;
6. Procurador-Geral da República;
7. Conselho Federal da OAB;
8. partido político com representação no Congresso Nacional;
9. confederação sindical ou entidade de classe de âmbito nacional.

- **Universais** (não precisam demonstrar pertinência temática): Presidente, Mesas da Câmara e do Senado, PGR, Conselho Federal da OAB e partido político.
- **Especiais** (precisam demonstrar **pertinência temática**, isto é, relação entre a norma e seus interesses): Mesas de Assembleia e da Câmara Legislativa, Governadores, confederações sindicais e entidades de classe de âmbito nacional.
- **Capacidade postulatória:** partidos, confederações e entidades de classe precisam de **advogado**; os demais podem assinar a petição diretamente.
- A **perda superveniente** de representação do partido no Congresso **não prejudica** a ação já ajuizada (STF).
- **Entidade de âmbito nacional:** por analogia à Lei dos Partidos Políticos, o STF exige presença em pelo menos **9 Estados**.

## Procedimento e quóruns (Lei 9.868/1999)

- O relator pede informações aos órgãos que editaram a norma; ouvem-se o **Advogado-Geral da União** (que defende a norma, art. 103, §3º; segundo o STF, pode deixar de fazê-lo se já houver precedente do STF pela inconstitucionalidade) e o **Procurador-Geral da República** (art. 103, §1º).
- **Quórum de instalação:** 8 ministros (art. 22).
- **Quórum de decisão:** 6 votos, maioria absoluta (art. 23).
- **Medida cautelar em ADI:** concedida por maioria absoluta, com efeitos em regra **ex nunc** e **erga omnes**, tornando aplicável a legislação anterior (art. 11).

## Efeitos da decisão

- **Erga omnes** e **efeito vinculante** em relação aos demais órgãos do Judiciário e à Administração Pública direta e indireta, nas três esferas (art. 102, §2º, CF e art. 28, parágrafo único, da lei). O descumprimento autoriza **reclamação** ao STF (art. 102, I, l).
- O efeito vinculante **não alcança o Legislativo** em sua função de legislar nem o próprio Plenário do STF.
- **Ex tunc**, em regra, mas o STF pode **modular** os efeitos (restringir o alcance ou fixar outro momento de eficácia) por razões de segurança jurídica ou excepcional interesse social, pelo voto de **2/3** dos ministros (art. 27).

### Técnicas de decisão
- **Interpretação conforme a Constituição:** entre as interpretações possíveis da norma, o STF fixa aquela compatível com a Constituição.
- **Declaração parcial de inconstitucionalidade sem redução de texto:** o texto permanece, mas se exclui uma hipótese de aplicação.
- **Declaração de inconstitucionalidade sem pronúncia de nulidade:** reconhece-se o vício, mas a norma é mantida por um tempo para evitar um vazio normativo.

## Esquema de revisão

- Brasil: sistema misto (difuso + concentrado), predominantemente judicial e repressivo.
- Difuso: qualquer juiz, incidental, inter partes; reserva de plenário (art. 97 e SV 10).
- Concentrado: STF e TJs; processo objetivo; erga omnes e vinculante.
- ADI: federal/estadual; ADC: só federal; ADPF: municipal, pré-1988 e subsidiária; ADO: omissão.
- Modulação: 2/3. Decisão de mérito: 6 votos com 8 presentes.$$,
$$CF/88:
art. 5º, §3º (tratados de direitos humanos com status de emenda);
art. 49, V e art. 62, §5º (controle pelo Legislativo);
art. 52, X (Senado e controle difuso);
art. 66, §1º (veto jurídico);
art. 97 (cláusula de reserva de plenário);
art. 102, I, "a" e "l" (ADI, ADC e reclamação), III (recurso extraordinário), §1º (ADPF), §2º (efeitos), §3º (repercussão geral);
art. 103 e §§1º a 3º (legitimados, PGR, ADO e AGU);
art. 125, §2º (controle estadual).
Lei 9.868/1999 (ADI, ADC e ADO): arts. 5º, 7º, 11, 14, 22, 23, 24, 26, 27 e 28.
Lei 9.882/1999 (ADPF): art. 4º, §1º.
CPC/2015: arts. 948 a 950.
Súmula Vinculante 10.$$,
$$[
 {"pergunta": "O efeito vinculante da ADI alcança o Poder Legislativo?", "resposta": "Não na sua função típica de legislar. O art. 102, §2º, vincula os demais órgãos do Judiciário e a Administração Pública. O Legislativo pode editar nova lei com conteúdo semelhante, o que evita a fossilização da Constituição; essa nova lei, porém, poderá ser novamente impugnada. O efeito vinculante também não alcança o próprio Plenário do STF, que pode rever seu entendimento."},
 {"pergunta": "Cabe ADI contra lei municipal perante o STF?", "resposta": "Não. Lei municipal em face da Constituição Federal não pode ser objeto de ADI no STF. As vias são o controle difuso (chegando ao STF por recurso extraordinário), a ADPF ou a ADI estadual no Tribunal de Justiça, tendo como parâmetro a Constituição do Estado, inclusive normas de reprodução obrigatória da CF. Nesse último caso, cabe recurso extraordinário ao STF."},
 {"pergunta": "Por que não cabe ADI contra lei anterior a 1988?", "resposta": "Porque o STF não adota a tese da inconstitucionalidade superveniente. Uma lei anterior à Constituição que seja com ela incompatível não é inconstitucional: ela simplesmente não foi recepcionada, ou seja, foi revogada. A discussão sobre recepção é feita no controle difuso ou por ADPF."},
 {"pergunta": "O que é pertinência temática?", "resposta": "É a demonstração de que a norma impugnada tem relação com os interesses ou finalidades institucionais do autor. É exigida dos legitimados especiais: Mesas de Assembleia Legislativa e da Câmara Legislativa do DF, Governadores e confederações sindicais ou entidades de classe de âmbito nacional. Os legitimados universais (Presidente, Mesas da Câmara e do Senado, PGR, Conselho Federal da OAB e partido político) não precisam demonstrá-la."},
 {"pergunta": "Órgão fracionário de tribunal pode deixar de aplicar uma lei por achá-la inconstitucional?", "resposta": "Não, salvo se já houver pronunciamento do plenário do próprio tribunal ou do STF sobre a questão (art. 949, parágrafo único, do CPC). Fora disso, deve suscitar o incidente e remeter a questão ao plenário ou órgão especial (art. 97 da CF). Afastar a aplicação da lei sem declarar expressamente a inconstitucionalidade também viola a cláusula (Súmula Vinculante 10)."}
]$$::jsonb,
$$**Pegadinha 1:** "A ADC pode ter por objeto lei estadual." **Errado!** A ADC só cabe contra lei ou ato normativo **federal**.

**Pegadinha 2:** "A modulação de efeitos exige maioria absoluta." **Errado:** são **2/3** (8 ministros), art. 27 da Lei 9.868/1999. Maioria absoluta (6 votos) é o quórum para declarar a inconstitucionalidade.

**Pegadinha 3:** "A sanção do Presidente convalida o vício de iniciativa." **Falso.** O STF cancelou a antiga Súmula 5; o vício de iniciativa é insanável.

**Pegadinha 4:** a ADPF é **subsidiária**: se couber ADI, não cabe ADPF.$$),

-- =====================================================================
-- DIREITO CIVIL: PARTE GERAL (3º)
-- =====================================================================
('b1000000-0000-4000-8000-000000000005', 'a1000000-0000-4000-8000-000000000003',
 'Personalidade e Capacidade Civil',
 'Início e fim da personalidade, nascituro, direitos da personalidade, incapacidades após o Estatuto da Pessoa com Deficiência e emancipação',
$$## Personalidade jurídica

Personalidade é a **aptidão genérica para titularizar direitos e contrair deveres** na ordem civil. Toda pessoa a possui (art. 1º do CC). É dela que decorrem os **direitos da personalidade** e a **capacidade de direito**.

O Código Civil reconhece dois tipos de pessoa:
- **Pessoa natural:** o ser humano.
- **Pessoa jurídica:** entes criados pelo Direito (associações, sociedades, fundações etc.).

## Início da personalidade

A personalidade civil da pessoa natural começa do **nascimento com vida**, mas a lei põe a salvo, desde a concepção, os direitos do **nascituro** (art. 2º).

- **Nascimento com vida:** basta a separação do corpo materno e a respiração, ainda que por instantes. Não se exige viabilidade nem forma humana. A prova clássica é o exame de **docimasia hidrostática de Galeno** (o pulmão que respirou flutua na água).
- **Nascituro:** o ser já concebido, ainda no ventre materno.

### Teorias sobre o nascituro
1. **Natalista:** a personalidade só começa com o nascimento com vida; o nascituro tem mera expectativa de direitos. É a leitura literal da primeira parte do art. 2º.
2. **Da personalidade condicional:** o nascituro tem direitos sob **condição suspensiva** do nascimento com vida.
3. **Concepcionista:** o nascituro já é pessoa desde a concepção, ao menos quanto aos direitos da personalidade. Tem crescido na doutrina e no STJ.

Direitos reconhecidos ao nascituro pela lei e pela jurisprudência:
- **alimentos gravídicos** (Lei 11.804/2008);
- receber **doação** (art. 542 do CC) e ser **herdeiro** ou legatário (art. 1.798);
- ter **curador** nomeado (art. 1.779);
- ser **reconhecido** como filho antes do nascimento (art. 1.609, parágrafo único);
- **dano moral** pela morte do pai antes do nascimento (STJ);
- indenização do **seguro DPVAT** pela morte do feto em acidente (STJ, REsp 1.415.727).

O **natimorto** (nascido sem vida) também recebe proteção quanto a nome, imagem e sepultura (Enunciado 1 da I Jornada de Direito Civil do CJF). Quanto aos **embriões excedentários** da fertilização in vitro, o STF considerou constitucional a pesquisa com células-tronco embrionárias nas condições da Lei de Biossegurança (ADI 3510).

## Fim da personalidade

A existência da pessoa natural termina com a **morte** (art. 6º).

1. **Morte real:** comprovada por atestado médico e registrada no Registro Civil. O critério adotado é a **morte encefálica** (Lei 9.434/1997).
2. **Morte presumida com declaração de ausência (art. 6º, parte final, e arts. 22 a 39):** a pessoa desaparece do domicílio sem deixar notícias. O procedimento tem três fases:
   - **curadoria dos bens do ausente** (arts. 22 a 25);
   - **sucessão provisória**, requerida após **1 ano** da arrecadação dos bens, ou **3 anos** se o ausente deixou representante ou procurador (art. 26);
   - **sucessão definitiva**, **10 anos** após o trânsito em julgado da sentença de sucessão provisória (art. 37), ou provando-se que o ausente tem **80 anos** e de **5 anos** datam suas últimas notícias (art. 38). É nesse momento que se presume a morte.
3. **Morte presumida sem declaração de ausência (art. 7º):** quando for **extremamente provável** a morte de quem estava em perigo de vida (ex.: queda de avião no mar) ou quando alguém, desaparecido em campanha ou feito prisioneiro, não for encontrado até **2 anos** após o término da guerra. Exige o esgotamento das buscas, e a sentença fixa a data provável do falecimento.

**Comoriência (art. 8º):** se dois ou mais indivíduos falecerem na mesma ocasião sem que se possa averiguar quem morreu primeiro, presumem-se **simultaneamente mortos**. Consequência prática: um **não herda** do outro.

## Direitos da personalidade (arts. 11 a 21)

São direitos ligados à própria pessoa: vida, integridade física, nome, imagem, honra, privacidade. Características: **intransmissíveis** e **irrenunciáveis**, e seu exercício não pode sofrer limitação voluntária (art. 11), salvo exceções admitidas pela doutrina, como a cessão do uso da imagem em contrato publicitário. Também são **extrapatrimoniais**, **vitalícios** e **imprescritíveis**.

Pontos importantes:
- Pode-se exigir que cesse a ameaça ou a lesão e pedir perdas e danos (art. 12). Se o lesado já tiver morrido, têm legitimidade o cônjuge e os parentes em linha reta ou colateral até o 4º grau.
- Ninguém pode ser constrangido a submeter-se, **com risco de vida**, a tratamento médico ou intervenção cirúrgica (art. 15).
- A divulgação da imagem com **fins econômicos ou comerciais** sem autorização gera dano moral **independentemente de prova do prejuízo** (Súmula 403 do STJ).
- A **pessoa jurídica** pode sofrer dano moral (Súmula 227 do STJ), por ofensa à sua honra objetiva (reputação).
- O STF afastou a exigência de autorização prévia para **biografias** (ADI 4815).

## Capacidade

- **Capacidade de direito (ou de gozo):** aptidão para ser titular de direitos. **Todos** a têm, porque decorre da personalidade.
- **Capacidade de fato (ou de exercício):** aptidão para exercer **pessoalmente** os atos da vida civil. É essa que a lei pode limitar.

Quem tem as duas possui **capacidade plena**. Não confunda capacidade com **legitimação**, que é a aptidão específica para certo ato: um adulto plenamente capaz não pode, por exemplo, vender um bem a um filho sem o consentimento dos demais descendentes e do cônjuge (art. 496).

### Absolutamente incapazes (art. 3º)
Desde a **Lei 13.146/2015** (Estatuto da Pessoa com Deficiência), são absolutamente incapazes **apenas os menores de 16 anos**. Atuam por **representação** (pais ou tutor), e o ato praticado sozinho é **nulo** (art. 166, I).

### Relativamente incapazes (art. 4º)
1. os maiores de 16 e menores de 18 anos;
2. os ébrios habituais e os viciados em tóxico;
3. aqueles que, por causa transitória ou permanente, não puderem exprimir sua vontade;
4. os pródigos (que dilapidam o patrimônio; a curatela só os priva de atos de disposição patrimonial, art. 1.782).

Atuam com **assistência**, e o ato praticado sem assistente é **anulável** (art. 171, I), no prazo decadencial de 4 anos contados de quando cessar a incapacidade (art. 178, III). A capacidade dos **indígenas** é regulada por legislação especial (art. 4º, parágrafo único).

### A deficiência não gera incapacidade
Pelo art. 6º do Estatuto, a deficiência **não afeta a plena capacidade civil**, inclusive para casar, constituir união estável, exercer direitos sexuais e reprodutivos, decidir sobre o número de filhos, conservar a fertilidade e exercer o direito à guarda e à adoção.

- A **curatela** é medida **extraordinária**, proporcional às necessidades do caso e com a menor duração possível (art. 84, §3º). Afeta apenas atos de natureza **patrimonial e negocial**, e não o direito ao próprio corpo, à sexualidade, ao matrimônio, à privacidade, à educação, à saúde, ao trabalho e ao voto (art. 85).
- A **tomada de decisão apoiada** (art. 1.783-A do CC) permite que a pessoa com deficiência escolha ao menos **duas pessoas idôneas** de sua confiança para apoiá-la em decisões da vida civil, sem perder a capacidade.

## Cessação da incapacidade

### Maioridade
A menoridade cessa aos **18 anos completos** (art. 5º, caput).

### Emancipação (art. 5º, parágrafo único)
Antecipa a capacidade plena. É **irrevogável** e deve ser registrada no Registro Civil (art. 9º, II).

1. **Voluntária:** concedida pelos **pais**, ou por um deles na falta do outro, por **instrumento público**, **independentemente de homologação judicial**, se o menor tiver **16 anos completos**.
2. **Judicial:** por **sentença**, ouvido o tutor, se o menor tiver 16 anos completos.
3. **Legal:**
   - pelo **casamento** (a idade núbil é de 16 anos, com autorização dos pais; desde a Lei 13.811/2019, não se admite casamento de menores de 16 anos em nenhuma hipótese, art. 1.520);
   - pelo exercício de **emprego público efetivo**;
   - pela **colação de grau** em curso de ensino superior;
   - pelo **estabelecimento civil ou comercial**, ou pela **relação de emprego**, desde que, em função deles, o menor com 16 anos completos tenha **economia própria**.

A emancipação **voluntária** não exonera os pais da responsabilidade civil pelos danos causados pelo filho, segundo o STJ, para evitar que seja usada como forma de fuga dessa responsabilidade (Enunciado 41 do CJF).

## Esquema de revisão

- Personalidade: nascimento com vida (CC, art. 2º); nascituro tem direitos resguardados.
- Morte: real, presumida com ausência (sucessão definitiva) e presumida sem ausência (art. 7º).
- Comoriência: morte simultânea, sem sucessão entre os comorientes.
- Absolutamente incapaz: só menor de 16 (representação, ato nulo).
- Relativamente incapaz: 16 a 18, ébrios e viciados, sem expressão de vontade, pródigos (assistência, ato anulável).
- Deficiência não é causa de incapacidade; curatela só patrimonial e negocial.
- Emancipação: voluntária (cartório, 16 anos), judicial (tutela) e legal (casamento, emprego público, colação de grau, economia própria).$$,
$$Código Civil (Lei 10.406/2002):
art. 1º (personalidade); art. 2º (início da personalidade e nascituro);
art. 3º (absolutamente incapazes); art. 4º (relativamente incapazes);
art. 5º (maioridade e emancipação); arts. 6º a 8º (morte, morte presumida e comoriência);
art. 9º (registro); arts. 11 a 21 (direitos da personalidade);
arts. 22 a 39 (ausência); arts. 166, I, 171, I, e 178, III (nulidade e anulabilidade);
arts. 496, 542, 1.520, 1.609, 1.779, 1.782, 1.783-A e 1.798.
Lei 13.146/2015 (Estatuto da Pessoa com Deficiência): arts. 6º, 84 e 85.
Lei 11.804/2008 (alimentos gravídicos). Lei 9.434/1997 (morte encefálica).
Súmulas 227 e 403 do STJ. Enunciados 1 e 41 das Jornadas de Direito Civil (CJF).$$,
$$[
 {"pergunta": "Pessoa com deficiência mental é absolutamente incapaz?", "resposta": "Não. Desde a Lei 13.146/2015, só os menores de 16 anos são absolutamente incapazes. A pessoa com deficiência é, em regra, plenamente capaz (art. 6º do Estatuto). Se não puder exprimir sua vontade, poderá ser considerada relativamente incapaz (art. 4º, III, CC) e submetida a curatela, limitada a atos patrimoniais e negociais."},
 {"pergunta": "A emancipação voluntária precisa de juiz?", "resposta": "Não. É feita pelos pais, ou por um deles na falta do outro, por instrumento público em cartório, independentemente de homologação judicial (art. 5º, parágrafo único, I). A emancipação judicial só ocorre quando o menor está sob tutela, caso em que o juiz decide ouvido o tutor."},
 {"pergunta": "O emancipado pode ser preso como adulto ou tirar CNH?", "resposta": "Não. A emancipação gera efeitos apenas civis. A imputabilidade penal continua começando aos 18 anos (art. 27 do CP e art. 228 da CF), a habilitação para dirigir exige 18 anos (art. 140, I, do CTB) e a venda de bebida alcoólica ao emancipado continua proibida pelo ECA."},
 {"pergunta": "O que acontece com a herança quando pai e filho morrem no mesmo acidente?", "resposta": "Se não for possível determinar quem morreu primeiro, aplica-se a comoriência (art. 8º do CC): ambos são considerados mortos ao mesmo tempo e um não herda do outro. A herança de cada um vai diretamente para os seus próprios herdeiros. Se houver prova de quem morreu antes, a sucessão segue a ordem real das mortes."},
 {"pergunta": "Ato praticado por menor de 16 anos sozinho é nulo ou anulável?", "resposta": "É nulo (art. 166, I, do CC), porque o menor de 16 é absolutamente incapaz e deveria ter sido representado. Já o ato praticado por quem tem entre 16 e 18 anos sem assistência é anulável (art. 171, I). Atenção: o menor entre 16 e 18 que ocultou dolosamente a idade não pode invocá-la para se eximir da obrigação (art. 180)."}
]$$::jsonb,
$$**Pegadinha 1:** "São absolutamente incapazes os menores de 16 anos e os que, por enfermidade ou deficiência mental, não tiverem o necessário discernimento." **Errado!** É a redação **antiga** do art. 3º. Hoje, **só os menores de 16 anos**.

**Pegadinha 2:** "A emancipação voluntária depende de homologação judicial." **Errado:** basta **instrumento público** em cartório.

**Pegadinha 3:** "Na comoriência, presume-se que o mais velho morreu primeiro." **Errado:** o Brasil presume a morte **simultânea**. A presunção por idade era do direito francês antigo.$$),

('b1000000-0000-4000-8000-000000000006', 'a1000000-0000-4000-8000-000000000003',
 'Prescrição e Decadência',
 'Perda da pretensão x perda do direito potestativo: termo inicial, prazos, causas impeditivas, suspensivas e interruptivas, prescrição intercorrente',
$$## Por que existem esses institutos

Prescrição e decadência estabilizam as relações sociais: o tempo, somado à **inércia** do titular, consolida situações e impede que alguém fique indefinidamente sujeito a uma cobrança ou a uma ação. O fundamento é a **segurança jurídica** (*dormientibus non succurrit jus*: o Direito não socorre aos que dormem).

## A distinção fundamental

### Prescrição
É a extinção da **pretensão**, isto é, do poder de exigir judicialmente uma prestação, pela inércia do titular durante o prazo legal. **Violado o direito, nasce para o titular a pretensão**, que se extingue pela prescrição (art. 189). O direito em si não desaparece: tanto que quem paga dívida prescrita **não pode pedir de volta** (art. 882).

Está ligada a **direitos subjetivos prestacionais** (dar, fazer, não fazer) e às ações **condenatórias**.

### Decadência
É a perda do **próprio direito potestativo** pelo não exercício no prazo. Direito potestativo é o poder de alterar a esfera jurídica de outra pessoa, que fica em estado de sujeição (ex.: anular um contrato, rescindir, revogar). Está ligada às ações **constitutivas** (positivas ou negativas) com prazo previsto em lei ou contrato.

### Critério de Agnelo Amorim Filho (muito cobrado)
1. Ações **condenatórias** → prescrição.
2. Ações **constitutivas** com prazo fixado → decadência.
3. Ações constitutivas sem prazo e ações **declaratórias** → **imprescritíveis** (perpétuas).

### Macete para identificar no Código
Os prazos **prescricionais** estão concentrados nos **arts. 205 e 206**. Os demais prazos espalhados pelo Código (ex.: arts. 178, 179, 445, 1.649) são, em regra, **decadenciais**.

## Termo inicial: a actio nata

Pela teoria da **actio nata**, o prazo prescricional começa quando nasce a pretensão, ou seja, no momento da **violação do direito** (critério objetivo do art. 189). O STJ, em várias situações, adota a vertente **subjetiva**: o prazo corre a partir da **ciência inequívoca** da lesão e de sua autoria. Exemplos:
- na ação de indenização do segurado por incapacidade, o termo inicial é a data da **ciência inequívoca da incapacidade laboral** (Súmula 278 do STJ);
- nas relações de consumo, o prazo de 5 anos corre do **conhecimento do dano e de sua autoria** (art. 27 do CDC).

Atenção ao **art. 200**: quando a ação se originar de fato que deva ser apurado no juízo **criminal**, a prescrição não corre antes da respectiva sentença definitiva.

## Prazos prescricionais

### Prazo geral: 10 anos (art. 205)
Aplica-se quando a lei não fixar prazo menor.

### Prazos especiais (art. 206), principais hipóteses
- **1 ano (§1º):** pretensão dos hospedeiros pelo pagamento da hospedagem; do segurado contra o segurador e vice-versa (inciso II).
- **2 anos (§2º):** pretensão para haver **prestações alimentares**, a partir da data em que vencerem.
- **3 anos (§3º):** aluguéis de prédios urbanos ou rústicos (I); **enriquecimento sem causa** (IV); **reparação civil** (V); cobrança de títulos de crédito, ressalvadas disposições de lei especial (VIII).
- **4 anos (§4º):** pretensão relativa à tutela, a contar da aprovação das contas.
- **5 anos (§5º):** cobrança de **dívidas líquidas** constantes de instrumento público ou particular (I); honorários de profissionais liberais, contados da conclusão dos serviços (II); pretensão do vencedor para haver do vencido o que despendeu em juízo (III).

### Reparação civil: contratual x extracontratual
O STJ (EREsp 1.280.825) fixou que o prazo de **3 anos** do art. 206, §3º, V, se aplica à responsabilidade **extracontratual**. Na responsabilidade **contratual** (inadimplemento), aplica-se o prazo geral de **10 anos**.

### Fora do Código Civil
- Relação de consumo, fato do produto ou do serviço: **5 anos** (art. 27 do CDC).
- Pretensões contra a Fazenda Pública: **5 anos** (Decreto 20.910/1932).
- Créditos trabalhistas: **5 anos**, até o limite de **2 anos** após a extinção do contrato (art. 7º, XXIX, da CF).

## Pretensões imprescritíveis

- ações **declaratórias** e de **estado** (investigação de paternidade, Súmula 149 do STF, embora a petição de herança prescreva);
- pretensões ligadas a **direitos da personalidade** em si;
- **ressarcimento ao erário** fundado em ato doloso de **improbidade administrativa** (STF, Tema 897);
- indenização por **perseguição política com violação de direitos fundamentais durante o regime militar** (Súmula 647 do STJ).

## Regras gerais da prescrição

- **Inalterabilidade:** os prazos **não podem ser alterados** por acordo das partes (art. 192).
- **Renúncia:** só vale **depois** de consumada a prescrição e sem prejuízo de terceiro; pode ser expressa ou tácita (art. 191).
- **Alegação:** em qualquer grau de jurisdição, pela parte a quem aproveita (art. 193). Nos tribunais superiores, porém, exige-se prequestionamento.
- **Reconhecimento de ofício:** o juiz pode pronunciar a prescrição de ofício (art. 487, II, do CPC), mas deve **ouvir as partes** antes (art. 487, parágrafo único), salvo na improcedência liminar (art. 332, §1º).
- **Sucessão:** a prescrição iniciada contra uma pessoa **continua** a correr contra o seu sucessor (art. 196).
- **Exceção:** a defesa prescreve no mesmo prazo da pretensão (art. 190).

## Causas que impedem ou suspendem (arts. 197 a 201)

O prazo **não começa** (impedimento) ou **para e depois continua de onde parou** (suspensão). Não corre a prescrição:
- entre **cônjuges**, na constância da sociedade conjugal (o STJ estende aos companheiros);
- entre **ascendentes e descendentes**, durante o poder familiar;
- entre **tutelados ou curatelados** e seus tutores ou curadores, durante a tutela ou curatela;
- **contra os absolutamente incapazes** (art. 198, I), ou seja, contra os menores de 16 anos (corre normalmente **a favor** deles);
- contra os ausentes do país em serviço público e os que estiverem servindo nas Forças Armadas em tempo de guerra;
- pendendo **condição suspensiva** e não estando vencido o prazo (art. 199).

## Causas que interrompem (arts. 202 a 204)

A interrupção **zera** o prazo, que recomeça do início. Ela só pode ocorrer **uma única vez** (art. 202, caput). Interrompem a prescrição:
1. o **despacho do juiz que ordenar a citação**, se o interessado a promover no prazo e na forma da lei processual (os efeitos retroagem à data da propositura da ação, art. 240, §1º, do CPC);
2. o **protesto** judicial;
3. o **protesto cambial** (superando a antiga Súmula 153 do STF);
4. a apresentação do título de crédito em **juízo de inventário** ou em concurso de credores;
5. qualquer ato judicial que constitua em **mora** o devedor;
6. qualquer **ato inequívoco**, ainda que extrajudicial, que importe **reconhecimento do direito pelo devedor** (ex.: pedido de parcelamento).

Efeitos pessoais (art. 204): a interrupção feita por um credor não aproveita aos outros, nem a feita contra um codevedor prejudica os demais, **salvo** nas obrigações **solidárias** e indivisíveis.

## Prescrição intercorrente

É a prescrição que ocorre **durante o processo**, pela paralisação causada pela inércia do credor, típica da execução quando não se encontram bens do devedor. A Lei 14.195/2021 incluiu o **art. 206-A** no CC: a prescrição intercorrente observa o **mesmo prazo** de prescrição da pretensão. No CPC (art. 921, §§1º a 4º), a execução fica suspensa por **1 ano** quando não houver bens penhoráveis; depois, começa a correr o prazo da prescrição intercorrente.

## Decadência

- **Legal:** fixada em lei. O juiz deve conhecê-la **de ofício** (art. 210) e ela é **irrenunciável** (art. 209).
- **Convencional:** fixada pelas partes. A parte a quem aproveita pode alegá-la em qualquer grau de jurisdição, mas o juiz **não** pode supri-la de ofício (art. 211).
- **Regra:** não se aplicam à decadência as causas que impedem, suspendem ou interrompem a prescrição, **salvo disposição legal em contrário** (art. 207). Exceções: não corre decadência contra os **absolutamente incapazes** (art. 208 c/c art. 198, I); no CDC, a reclamação do consumidor ao fornecedor **obsta** a decadência (art. 26, §2º).

Prazos decadenciais importantes:
- **4 anos** para anular negócio por **coação** (contados do dia em que ela cessar), **erro, dolo, fraude contra credores, estado de perigo ou lesão** (contados da celebração) e atos de incapazes (de quando cessar a incapacidade) (art. 178);
- **2 anos** para anular quando a lei disser que o ato é anulável sem fixar prazo (art. 179);
- **vícios redibitórios:** 30 dias para móveis e 1 ano para imóveis, contados da entrega (art. 445);
- **CDC, vícios do produto ou serviço:** 30 dias (não duráveis) e 90 dias (duráveis) (art. 26).

## Quadro comparativo

- **Atinge:** prescrição = pretensão; decadência = o próprio direito potestativo.
- **Ação típica:** prescrição = condenatória; decadência = constitutiva.
- **Origem do prazo:** prescrição = só a lei; decadência = lei ou contrato.
- **Alteração por acordo:** prescrição = vedada; decadência convencional = permitida.
- **Renúncia:** prescrição = após consumada; decadência legal = irrenunciável.
- **Impedimento, suspensão, interrupção:** prescrição = sim; decadência = em regra, não.
- **De ofício:** prescrição = sim; decadência legal = sim; convencional = não.$$,
$$Código Civil:
art. 189 (violado o direito, nasce a pretensão); art. 190 (exceção);
arts. 191 a 193 (renúncia, inalterabilidade e alegação); art. 196 (sucessor);
arts. 197 a 201 (impedimento e suspensão); arts. 202 a 204 (interrupção — uma única vez);
art. 205 (prazo geral de 10 anos); art. 206 (prazos especiais); art. 206-A (prescrição intercorrente);
arts. 207 a 211 (decadência); arts. 178, 179 e 445 (prazos decadenciais); art. 882.
CPC/2015: art. 240, §1º; art. 332, §1º; art. 487, II e parágrafo único; art. 921, §§1º a 4º.
CDC: arts. 26 e 27. CF/88, art. 7º, XXIX. Decreto 20.910/1932.
Súmula 149 do STF. Súmulas 278 e 647 do STJ. STF, Tema 897.$$,
$$[
 {"pergunta": "Qual o prazo para pedir indenização por acidente de trânsito?", "resposta": "Por ser responsabilidade civil extracontratual, aplica-se o prazo de 3 anos do art. 206, §3º, V, do CC. Se a relação for de consumo (por exemplo, acidente com ônibus de empresa de transporte coletivo), aplica-se o prazo de 5 anos do art. 27 do CDC, contado do conhecimento do dano e de sua autoria. Se o fato também for apurado na esfera criminal, a prescrição não corre antes da sentença penal definitiva (art. 200)."},
 {"pergunta": "Pode haver interrupção da prescrição mais de uma vez?", "resposta": "Não. O caput do art. 202 é expresso: a interrupção somente poderá ocorrer uma vez. Interrompida, a prescrição volta a correr da data do ato que a interrompeu ou do último ato do processo para a interromper (parágrafo único). Isso impede que o credor prolongue indefinidamente o prazo com sucessivos protestos ou notificações."},
 {"pergunta": "Se eu pagar uma dívida prescrita, posso pedir o dinheiro de volta?", "resposta": "Não. A prescrição extingue a pretensão, mas não o direito em si; a dívida continua existindo como obrigação natural. Por isso, não se pode repetir o que se pagou para solver dívida prescrita (art. 882). O pagamento, inclusive, pode ser visto como renúncia tácita à prescrição (art. 191)."},
 {"pergunta": "O juiz pode reconhecer a decadência de ofício?", "resposta": "Depende. A decadência legal (fixada em lei) deve ser reconhecida de ofício (art. 210). A decadência convencional (fixada pelas partes) só pode ser alegada pela parte a quem aproveita, e o juiz não pode supri-la de ofício (art. 211)."},
 {"pergunta": "A prescrição corre contra um adolescente de 17 anos?", "resposta": "Sim. A causa impeditiva do art. 198, I, protege apenas os absolutamente incapazes, que hoje são somente os menores de 16 anos. Contra o relativamente incapaz a prescrição corre normalmente, mas ele tem ação de regresso contra o assistente que deu causa à prescrição ou não a alegou oportunamente (art. 195)."}
]$$::jsonb,
$$**Pegadinha 1:** "As partes podem, por contrato, ampliar ou reduzir os prazos prescricionais." **Errado!** O art. 192 proíbe. Já a **decadência convencional** pode ser criada pelas partes.

**Pegadinha 2:** "A interrupção da prescrição pode ocorrer quantas vezes for necessário." **Falso:** é **uma única vez** (art. 202).

**Pegadinha 3:** "Não corre prescrição contra os incapazes." Cuidado: a regra protege só os **absolutamente** incapazes (menores de 16).

**Macete:** prazo prescricional está **nos arts. 205 e 206**; prazo no resto do Código, em regra, é **decadencial**.$$),

-- =====================================================================
-- DIREITO PENAL: TEORIA DO CRIME (4º)
-- =====================================================================
('b1000000-0000-4000-8000-000000000007', 'a1000000-0000-4000-8000-000000000004',
 'Conceito Analítico de Crime e Fato Típico',
 'Teoria tripartida, teorias da conduta, resultado, nexo causal e concausas, imputação objetiva, tipicidade, dolo, culpa e erro de tipo',
$$## Conceitos de crime

- **Formal:** crime é a conduta descrita em lei penal sob ameaça de pena.
- **Material:** crime é a conduta que lesa ou expõe a perigo, de forma relevante, um bem jurídico protegido.
- **Analítico:** decompõe o crime em elementos estruturais, para facilitar a análise de cada um.

### Teoria tripartida x bipartida
- **Tripartida (majoritária):** crime é fato **típico**, **ilícito** (antijurídico) e **culpável**. Adotada por Welzel, Bitencourt, Nucci, Greco e pela maioria das bancas.
- **Bipartida:** crime é fato típico e ilícito; a culpabilidade seria apenas **pressuposto de aplicação da pena** (Damásio, Capez, Mirabete). O argumento é que o CP diz "não há crime" nas excludentes de ilicitude (art. 23), mas "é isento de pena" nas de culpabilidade (arts. 26 e 28).

### Crime x contravenção
O Brasil adota o sistema **bipartido** de infrações penais (dicotômico): **crime** (ou delito) e **contravenção** ("crime anão"). A diferença é de grau, definida pela pena: crime tem reclusão ou detenção; contravenção tem prisão simples e/ou multa (art. 1º da Lei de Introdução ao CP).

## Fato típico

Elementos do fato típico:
1. **Conduta**;
2. **Resultado** (nos crimes materiais);
3. **Nexo causal** (nos crimes materiais);
4. **Tipicidade**.

Nos crimes **formais** e de **mera conduta**, bastam conduta e tipicidade.

## 1. Conduta

### Teorias
- **Causalista (clássica, Liszt e Beling):** conduta é o movimento corporal voluntário que causa modificação no mundo exterior. Dolo e culpa ficam na culpabilidade.
- **Neokantista:** mantém a estrutura causal, mas introduz valores no tipo e na culpabilidade.
- **Finalista (Hans Welzel):** conduta é a ação ou omissão humana, **consciente e voluntária**, **dirigida a uma finalidade**. Dolo e culpa migram para o **fato típico**, e a culpabilidade fica puramente normativa. É a teoria que inspirou a **Reforma da Parte Geral de 1984** e a adotada majoritariamente.
- **Social (Jescheck):** conduta é o comportamento socialmente relevante.
- **Funcionalistas:** Roxin (teleológico, a conduta como manifestação da personalidade e o Direito Penal voltado à proteção de bens jurídicos) e Jakobs (sistêmico, o Direito Penal protege a vigência da norma).

### Formas de conduta
- **Ação** (comissiva): fazer o que a norma proíbe.
- **Omissão própria:** o próprio tipo descreve um "não fazer" (ex.: omissão de socorro, art. 135). Basta a abstenção; não se exige resultado.
- **Omissão imprópria (comissiva por omissão):** o agente tinha o **dever jurídico de evitar o resultado** e não o evitou, respondendo como se o tivesse causado (art. 13, §2º).

### Ausência de conduta
Sem voluntariedade não há conduta e, portanto, não há crime:
- **coação física irresistível** (*vis absoluta*);
- **atos reflexos**;
- **estados de inconsciência** (sonambulismo, hipnose, desmaio).

## 2. Resultado

- **Naturalístico:** modificação no mundo exterior (a morte no homicídio). Nem todo crime o exige.
- **Normativo ou jurídico:** lesão ou perigo de lesão ao bem jurídico. **Todo crime** o tem.

Classificação dos crimes pelo resultado naturalístico:
- **Materiais:** o tipo descreve e exige o resultado para a consumação (homicídio, furto).
- **Formais (de consumação antecipada):** o tipo descreve o resultado, mas o crime se consuma independentemente dele (extorsão mediante sequestro; Súmula 96 do STJ sobre a extorsão).
- **De mera conduta:** o tipo descreve só a conduta, sem resultado naturalístico (violação de domicílio, art. 150).

## 3. Nexo causal (art. 13)

### Regra: equivalência dos antecedentes
O CP adota a teoria da **equivalência dos antecedentes causais** (*conditio sine qua non*): considera-se causa a ação ou omissão **sem a qual o resultado não teria ocorrido**. Para identificá-la, usa-se o **procedimento hipotético de eliminação de Thyrén**: elimina-se mentalmente a conduta; se o resultado desaparece, ela é causa.

Para evitar o **regresso ao infinito** (o fabricante da arma "causaria" o homicídio), exige-se, além do nexo físico, **dolo ou culpa** (causalidade psíquica).

### Concausas
São causas que concorrem com a conduta do agente para o resultado.

**Absolutamente independentes:** produzem o resultado sozinhas, sem relação com a conduta. O agente responde **apenas pelos atos praticados** (em regra, tentativa).
- **Preexistente:** A atira em B, que já havia ingerido veneno ministrado por C e morre envenenado.
- **Concomitante:** A atira em B no exato momento em que o teto desaba sobre ele.
- **Superveniente:** A envenena B, que, antes de o veneno agir, morre atingido por um raio.

**Relativamente independentes:** somam-se à conduta do agente.
- **Preexistente:** A causa lesão leve em B, que é hemofílico e morre. Responde pelo resultado (se tinha conhecimento ou previsibilidade da condição).
- **Concomitante:** A atira em B, que se assusta e morre de infarto naquele instante. Responde pelo resultado.
- **Superveniente que, por si só, produz o resultado (art. 13, §1º):** a vítima de lesão leve é levada de ambulância, que sofre acidente, e ela morre. O agente responde **apenas pelos atos anteriores** (lesão). Aqui o CP adota a **causalidade adequada**.
- **Superveniente que não produz o resultado por si só:** ex.: infecção hospitalar ou erro médico no tratamento do ferimento. Segundo o STJ, o agente **responde pelo resultado**, pois o desdobramento está na linha de desdobramento natural da conduta.

### Omissão imprópria: os garantidores (art. 13, §2º)
A omissão é penalmente relevante quando o omitente **devia e podia** agir para evitar o resultado. O dever de agir incumbe a quem:
1. tenha por **lei** obrigação de cuidado, proteção ou vigilância (pais em relação aos filhos, policiais);
2. de outra forma **assumiu a responsabilidade** de impedir o resultado (babá, salva-vidas contratado, guia de montanha);
3. com seu **comportamento anterior**, criou o risco da ocorrência do resultado (ingerência: quem empurra alguém que não sabe nadar na piscina).

### Imputação objetiva (Roxin)
Teoria que **complementa** o nexo físico com critérios normativos. Só se imputa o resultado a quem:
- **criou ou incrementou um risco proibido** (não há imputação no risco permitido, como dirigir dentro das regras);
- esse risco **se realizou no resultado**;
- o resultado está dentro do **alcance do tipo** (não abrange, por exemplo, a autocolocação da vítima em perigo).

## 4. Tipicidade

- **Formal:** adequação do fato à descrição legal (subsunção).
- **Material:** a conduta causa **lesão ou perigo relevante** ao bem jurídico.
- **Conglobante (Zaffaroni):** tipicidade formal + **antinormatividade** (a conduta não pode ser determinada ou fomentada pelo próprio ordenamento) + tipicidade material. Por essa teoria, o estrito cumprimento do dever legal e o exercício regular de direito incentivado excluiriam a própria tipicidade.

### Adequação típica
- **Imediata (direta):** o fato se encaixa diretamente no tipo (A mata B: art. 121).
- **Mediata (indireta):** é preciso uma **norma de extensão**: tentativa (art. 14, II), participação (art. 29) e omissão imprópria (art. 13, §2º).

### Princípio da insignificância
Exclui a **tipicidade material**. O STF exige quatro vetores (HC 84.412):
1. **mínima ofensividade** da conduta;
2. **nenhuma periculosidade social** da ação;
3. **reduzido grau de reprovabilidade** do comportamento;
4. **inexpressividade da lesão** jurídica.

O STJ **não admite** a insignificância:
- em crimes ou contravenções praticados **contra a mulher no âmbito doméstico** (Súmula 589);
- em **crimes contra a Administração Pública** (Súmula 599), embora o STF tenha precedentes admitindo em casos excepcionais;
- em crimes com **violência ou grave ameaça** (roubo).

No **descaminho** e em crimes tributários federais, o STJ e o STF aplicam o parâmetro de **R$ 20.000,00** (STJ, Tema 157).

## Dolo e culpa (art. 18)

### Dolo
Elementos: **cognitivo** (consciência) + **volitivo** (vontade).
- **Dolo direto de 1º grau:** o agente quer o resultado (teoria da **vontade**).
- **Dolo direto de 2º grau (de consequências necessárias):** os efeitos colaterais são certos (explodir um avião para matar um passageiro, sabendo que todos morrerão).
- **Dolo eventual:** o agente prevê o resultado e **assume o risco** de produzi-lo (teoria do **assentimento** ou consentimento).

### Culpa
O agente dá causa ao resultado por:
- **imprudência:** agir com precipitação, de forma afoita (dirigir em alta velocidade);
- **negligência:** deixar de tomar o cuidado devido (não revisar os freios);
- **imperícia:** falta de aptidão técnica em arte, profissão ou ofício.

Elementos do crime culposo: conduta voluntária; violação do **dever objetivo de cuidado**; resultado naturalístico **involuntário**; nexo causal; **previsibilidade objetiva**; e tipicidade (previsão legal da forma culposa).

- **Culpa consciente:** o agente prevê o resultado, mas **acredita sinceramente** que ele não ocorrerá.
- **Culpa inconsciente:** o agente não prevê o que era previsível.
- **Não existe compensação de culpas** no Direito Penal: a culpa da vítima não exclui a do agente, embora possa influir na pena (art. 59).

**Excepcionalidade do crime culposo:** salvo os casos expressos em lei, ninguém pode ser punido por fato previsto como crime senão quando o pratica **dolosamente** (art. 18, parágrafo único).

### Crime preterdoloso (art. 19)
Dolo no antecedente, culpa no consequente. Ex.: lesão corporal seguida de morte (art. 129, §3º). Pelo resultado que agrava a pena só responde o agente que o houver causado **ao menos culposamente**.

## Erro de tipo (art. 20)

É o erro sobre **elemento constitutivo do tipo**: o agente não sabe o que está fazendo (ex.: leva a bolsa de outra pessoa achando que é a sua; atira em um vulto pensando ser um animal).

### Erro de tipo essencial
- **Inevitável (escusável):** exclui **dolo e culpa**. Não há crime.
- **Evitável (inescusável):** exclui o **dolo**, mas o agente responde por **culpa**, se houver previsão da forma culposa.

### Erro de tipo acidental
Não exclui o crime:
- **Sobre a pessoa (*error in persona*, art. 20, §3º):** o agente confunde a vítima. Consideram-se as condições da **vítima pretendida**.
- **Na execução (*aberratio ictus*, art. 73):** por erro no uso dos meios, atinge pessoa diversa. Mesma regra; se atingir as duas, aplica-se o concurso formal.
- **Resultado diverso do pretendido (*aberratio criminis*, art. 74):** atinge bem jurídico diverso; responde por culpa, se previsto.
- **Sobre o objeto (*error in objecto*):** pega açúcar achando que era cocaína; irrelevante, salvo para a pena.

### Descriminantes putativas e erro provocado
- **Descriminante putativa por erro de tipo (art. 20, §1º):** o agente supõe, por erro plenamente justificado, uma situação de fato que tornaria a ação legítima (legítima defesa imaginária). É isento de pena; se o erro deriva de culpa, responde por crime culposo.
- **Erro provocado por terceiro (art. 20, §2º):** responde pelo crime o terceiro que determina o erro.

## Esquema de revisão

- Crime = fato típico + ilícito + culpável (tripartida).
- Fato típico = conduta + resultado + nexo causal + tipicidade.
- Coação física, atos reflexos e inconsciência excluem a conduta.
- Nexo: equivalência dos antecedentes (regra) e causalidade adequada (art. 13, §1º).
- Garantidor: dever legal, assunção de responsabilidade, ingerência.
- Insignificância exclui a tipicidade material.
- Dolo eventual = assume o risco; culpa consciente = confia que não ocorrerá.
- Erro de tipo essencial exclui o dolo; se inevitável, também a culpa.$$,
$$Código Penal (Decreto-Lei 2.848/1940):
art. 13, caput, §1º e §2º (nexo causal, causa superveniente e omissão imprópria);
art. 14 (consumação e tentativa); art. 18, I e II, e parágrafo único (dolo e culpa); art. 19 (preterdolo);
art. 20, caput e §§1º a 3º (erro de tipo, descriminantes putativas, erro provocado e erro sobre a pessoa);
art. 29 (concurso de pessoas); arts. 73 e 74 (aberratio ictus e aberratio criminis).
Decreto-Lei 3.914/1941 (Lei de Introdução ao CP), art. 1º (crime x contravenção).
STF, HC 84.412 (vetores da insignificância). Súmulas 589 e 599 do STJ. STJ, Tema 157.$$,
$$[
 {"pergunta": "Qual a diferença entre dolo eventual e culpa consciente?", "resposta": "Em ambos o agente prevê o resultado. No dolo eventual ele assume o risco e é indiferente à ocorrência do resultado (pensa: se acontecer, tanto faz). Na culpa consciente ele acredita sinceramente que o resultado não ocorrerá, confiando em sua habilidade ou em circunstâncias favoráveis (pensa: tenho certeza de que não vai acontecer). A distinção é feita pelas circunstâncias do caso, pois não se lê a mente do agente."},
 {"pergunta": "O princípio da insignificância exclui o quê?", "resposta": "Exclui a tipicidade material. O fato continua formalmente típico, mas não há lesão relevante ao bem jurídico. O STF exige quatro vetores: mínima ofensividade da conduta, nenhuma periculosidade social da ação, reduzido grau de reprovabilidade do comportamento e inexpressividade da lesão jurídica. A reincidência não impede automaticamente sua aplicação, mas é levada em conta na análise."},
 {"pergunta": "Coação moral irresistível exclui a conduta?", "resposta": "Não. A coação física irresistível (vis absoluta) exclui a conduta, por falta de voluntariedade, e portanto o fato típico. A coação moral irresistível (vis compulsiva) exclui a culpabilidade, por inexigibilidade de conduta diversa (art. 22 do CP), e quem responde é o coator."},
 {"pergunta": "Se a vítima de um tiro morre por infecção hospitalar, o atirador responde por homicídio consumado?", "resposta": "Para o STJ, sim. A infecção hospitalar e o erro médico são causas supervenientes relativamente independentes que não produzem o resultado por si sós: estão na linha de desdobramento natural da conduta de ferir alguém. Diferente é o caso da ambulância que sofre acidente ou do incêndio no hospital, que por si sós produzem o resultado e fazem o agente responder apenas pelos atos anteriores (art. 13, §1º)."},
 {"pergunta": "Quem é garantidor na omissão imprópria?", "resposta": "É quem tem o dever jurídico de evitar o resultado, nas três hipóteses do art. 13, §2º: dever legal de cuidado, proteção ou vigilância (pais, policiais, bombeiros); quem assumiu de outra forma a responsabilidade de impedir o resultado (babá, salva-vidas, enfermeiro contratado); e quem criou o risco com seu comportamento anterior. Além do dever, é preciso que o agente pudesse agir."}
]$$::jsonb,
$$**Pegadinha 1:** confundir **coação física** com **coação moral**. A física exclui a **conduta** (fato típico); a moral irresistível exclui a **culpabilidade** (art. 22).

**Pegadinha 2:** "O CP adota exclusivamente a teoria da equivalência dos antecedentes." **Errado:** o §1º do art. 13 adota a **causalidade adequada** para as causas supervenientes relativamente independentes que, por si sós, produzem o resultado.

**Pegadinha 3:** "No erro sobre a pessoa, consideram-se as condições da vítima efetivamente atingida." **Errado:** consideram-se as da **vítima pretendida** (art. 20, §3º). Quem quer matar o pai e mata um estranho responde com a agravante de crime contra ascendente.$$),

('b1000000-0000-4000-8000-000000000008', 'a1000000-0000-4000-8000-000000000004',
 'Excludentes de Ilicitude',
 'Estado de necessidade, legítima defesa, estrito cumprimento do dever legal, exercício regular de direito, consentimento do ofendido, excesso e efeitos civis',
$$## Ilicitude (antijuridicidade)

Ilicitude é a **contrariedade entre o fato típico e o ordenamento jurídico** como um todo. Fala-se em:
- **ilicitude formal:** mera contrariedade à norma;
- **ilicitude material:** lesão efetiva ou perigo de lesão ao bem jurídico.

### Relação entre tipicidade e ilicitude
- **Autonomia (Beling):** são completamente independentes.
- **Indiciária ou *ratio cognoscendi* (Mayer), majoritária:** o fato típico é **presumidamente ilícito**. A presunção é relativa e cai diante de uma excludente. Por isso cabe à defesa demonstrar a excludente, mas, havendo **dúvida razoável** sobre ela, o réu deve ser absolvido (art. 386, VI, do CPP).
- ***Ratio essendi* (Mezger):** a ilicitude é a essência da tipicidade (tipo total de injusto).
- **Elementos negativos do tipo:** as excludentes seriam elementos negativos do próprio tipo.

## Causas de exclusão (art. 23)

Não há crime quando o agente pratica o fato:
1. em **estado de necessidade**;
2. em **legítima defesa**;
3. em **estrito cumprimento de dever legal** ou no **exercício regular de direito**.

Há ainda excludentes previstas na Parte Especial (ex.: aborto necessário, art. 128, I; violação de domicílio em flagrante, art. 150, §3º) e a causa **supralegal** do consentimento do ofendido.

### Elemento subjetivo
Para a doutrina finalista majoritária, toda excludente exige o **elemento subjetivo**: o agente precisa **saber** que está agindo na situação justificante. Quem atira para matar um desafeto sem saber que ele estava prestes a matar um terceiro **não** age em legítima defesa.

## 1. Estado de necessidade (art. 24)

Age em estado de necessidade quem pratica o fato para salvar de **perigo atual**, que **não provocou por sua vontade**, nem podia de outro modo evitar, **direito próprio ou alheio**, cujo sacrifício, nas circunstâncias, **não era razoável exigir-se**.

### Requisitos
**Situação de necessidade:**
- **perigo atual** (o texto não fala em perigo iminente; a doutrina majoritária admite também o iminente por interpretação, mas na prova objetiva prevalece a letra da lei);
- perigo **não provocado voluntariamente** pelo agente (quem provoca dolosamente não pode invocá-lo; se provocou culposamente, há divergência);
- ameaça a **direito próprio ou alheio** (para direito alheio, não se exige autorização do titular);
- **inexistência de dever legal** de enfrentar o perigo (§1º): bombeiro, policial e salva-vidas não podem fugir do perigo inerente à função enquanto houver possibilidade de enfrentá-lo.

**Fato necessitado:**
- **inevitabilidade** do comportamento lesivo (não havia outro meio, nem a fuga);
- **razoabilidade** do sacrifício (proporcionalidade).

### Teoria unitária x diferenciadora
O CP adota a **teoria unitária**: sacrificar bem de valor **igual ou menor** exclui a ilicitude. Se o bem sacrificado for de valor **maior** que o salvo, não há excludente, mas a pena pode ser **reduzida de 1/3 a 2/3** (§2º). A teoria **diferenciadora** (estado de necessidade justificante e exculpante) é adotada pelo **Código Penal Militar** (arts. 39 e 43).

### Espécies
- **Próprio** (direito do agente) ou **de terceiro**.
- **Agressivo:** o agente sacrifica bem de **terceiro inocente** (arromba o carro de alguém para socorrer um ferido).
- **Defensivo:** sacrifica bem de quem **causou o perigo** (mata o cão bravo do vizinho que avançava sobre ele).
- **Recíproco:** possível (dois náufragos e uma tábua), já que ambos estão em situação lícita.

### Furto famélico
A subtração de alimentos para saciar a fome própria ou da família, em situação de extrema necessidade, sem outro meio, configura estado de necessidade.

## 2. Legítima defesa (art. 25)

Entende-se em legítima defesa quem, usando **moderadamente** dos **meios necessários**, repele **injusta agressão, atual ou iminente**, a **direito seu ou de outrem**.

### Requisitos
1. **Agressão injusta:** conduta **humana** contrária ao Direito (não precisa ser crime; ataque de inimputável também autoriza, embora a doutrina recomende cautela). Ataque **espontâneo de animal** gera estado de necessidade; animal atiçado pelo dono é instrumento de agressão humana e gera legítima defesa.
2. **Atual ou iminente:** está acontecendo ou prestes a acontecer. Agressão **passada** é vingança; agressão **futura** e incerta não autoriza a reação.
3. **Direito próprio ou alheio:** qualquer bem jurídico (vida, patrimônio, honra, liberdade).
4. **Meios necessários:** os menos lesivos entre os disponíveis e eficazes.
5. **Moderação** no uso desses meios.
6. **Elemento subjetivo:** conhecimento da agressão e vontade de defender.

Não se exige o ***commodus discessus*** (fuga cômoda): quem é atacado não é obrigado a fugir.

### Espécies
- **Real:** a agressão existe de fato.
- **Putativa:** o agente **imagina** uma agressão inexistente (descriminante putativa, art. 20, §1º).
- **Sucessiva:** reação contra o **excesso** de quem estava, inicialmente, em legítima defesa.
- **Recíproca:** **não é possível** legítima defesa real contra legítima defesa real, pois uma das agressões seria justa. É possível, porém, legítima defesa real contra legítima defesa **putativa**.
- **Agente de segurança pública (parágrafo único, Lei 13.964/2019):** considera-se também em legítima defesa o agente de segurança pública que repele agressão ou **risco de agressão** a **vítima mantida refém** durante a prática de crimes. A doutrina critica o dispositivo como redundante, pois a hipótese já estava abrangida pelo caput.

### Legítima defesa da honra
O STF declarou **inconstitucional** a tese da "legítima defesa da honra" em casos de **feminicídio**, por violar a dignidade humana, a vedação à discriminação e o direito à vida. Ela não pode ser sustentada pela defesa, pela acusação, pela autoridade policial ou pelo juízo, sob pena de nulidade (ADPF 779).

## 3. Estrito cumprimento do dever legal

O agente cumpre um **dever imposto por lei** (em sentido amplo, incluindo decretos e regulamentos), nos **estritos limites** desse dever. Exemplos: o oficial de justiça que arromba a porta para cumprir mandado; o policial que prende em flagrante (art. 301 do CPP: "deverão"); o carrasco, nos países que adotam pena de morte.

- Exige o elemento subjetivo: **conhecimento** de que age em cumprimento do dever.
- Segundo a doutrina, **não se aplica a crimes culposos**, pois a lei não impõe a ninguém agir com imprudência.
- O policial que mata alguém em confronto **não** age, em regra, em estrito cumprimento de dever (a lei não impõe o dever de matar), mas pode agir em **legítima defesa**.

## 4. Exercício regular de direito

Quem exerce um direito previsto no ordenamento não comete ilícito (*qui iure suo utitur neminem laedit*). Exemplos:
- **prisão em flagrante por particular** (art. 301 do CPP: "qualquer do povo poderá");
- **violência desportiva** dentro das regras do esporte;
- **intervenções médicas e cirúrgicas** consentidas; sem consentimento, só se justificadas por **iminente perigo de vida** (art. 146, §3º, I);
- **ofendículos** (cerca elétrica, cacos de vidro no muro): quando instalados, há exercício regular de direito; quando funcionam, parte da doutrina fala em **legítima defesa preordenada**. Devem ser visíveis e proporcionais.

O direito de **correção dos filhos** foi limitado pela **Lei 13.010/2014** (Lei Menino Bernardo), que proíbe castigos físicos e tratamento cruel ou degradante (art. 18-A do ECA).

## Consentimento do ofendido (causa supralegal)

Requisitos:
- bem jurídico **disponível** (patrimônio, integridade física em lesões leves; a vida é indisponível);
- ofendido **capaz** de consentir;
- consentimento **livre**, sem vício;
- **anterior ou concomitante** à conduta (o consentimento posterior pode gerar outros efeitos, como a renúncia ou o perdão nos crimes de ação privada).

Quando o **dissenso da vítima** é elementar do tipo (ex.: violação de domicílio, "contra a vontade"), o consentimento exclui a própria **tipicidade**.

## Excesso punível (art. 23, parágrafo único)

Em **qualquer** das excludentes, o agente responde pelo excesso **doloso ou culposo**.
- **Doloso:** o agente percebe que a agressão cessou e continua agindo intencionalmente. Responde pelo resultado a título de dolo.
- **Culposo:** decorre de erro evitável na avaliação da situação ou dos meios. Responde por culpa, se houver forma culposa.
- **Exculpante:** decorre de **medo, surpresa ou perturbação de ânimo**. Não está no CP comum (está no CPM, art. 45, parágrafo único), mas a doutrina o admite como causa supralegal de exclusão da culpabilidade.
- **Intensivo:** o agente usa meio ou intensidade desproporcional enquanto a agressão ainda existe.
- **Extensivo:** o agente continua reagindo depois de cessada a agressão.

## Efeitos civis e processuais

- **Coisa julgada no cível:** faz coisa julgada no cível a sentença penal que reconhecer ter sido o ato praticado em estado de necessidade, legítima defesa, estrito cumprimento do dever legal ou exercício regular de direito (art. 65 do CPP). Na mesma linha, o art. 188 do CC diz que esses atos não constituem ilícito civil.
- **Atenção ao terceiro inocente:** mesmo no **estado de necessidade agressivo**, o terceiro lesado que não causou o perigo tem direito à **indenização** (art. 929 do CC), e quem pagou tem **ação regressiva** contra o causador do perigo (art. 930). O mesmo vale para quem é atingido por erro na execução durante legítima defesa.
- **Prisão:** a prisão preventiva não será decretada se o juiz verificar que o agente praticou o fato amparado por excludente de ilicitude (art. 314 do CPP).
- **Absolvição:** o juiz absolverá o réu quando existirem circunstâncias que excluam o crime, ou mesmo se houver **fundada dúvida** sobre sua existência (art. 386, VI, do CPP). No júri, a excludente é apreciada pelos jurados no quesito genérico de absolvição.

## Esquema de revisão

- Excludentes legais (art. 23): estado de necessidade, legítima defesa, estrito cumprimento do dever legal e exercício regular de direito.
- Supralegal: consentimento do ofendido.
- Estado de necessidade: perigo **atual**, teoria unitária, redução de 1/3 a 2/3 se bem maior.
- Legítima defesa: agressão injusta **atual ou iminente**, meios necessários, moderação; sem dever de fuga.
- Não há legítima defesa real contra legítima defesa real.
- Excesso: doloso ou culposo sempre punível.
- Terceiro inocente lesado tem direito a indenização (art. 929 CC).$$,
$$Código Penal:
art. 23, I a III, e parágrafo único (excludentes e excesso punível);
art. 24, caput, §1º e §2º (estado de necessidade);
art. 25, caput e parágrafo único (legítima defesa; agente de segurança pública — Lei 13.964/2019);
art. 20, §1º (descriminantes putativas); art. 128, I; art. 146, §3º, I; art. 150, §3º.
Código de Processo Penal: art. 65 (coisa julgada no cível); art. 301 (prisão em flagrante); art. 314; art. 386, VI.
Código Civil: arts. 188, 929 e 930.
Código Penal Militar: arts. 39, 43 e 45. ECA, art. 18-A (Lei 13.010/2014).
STF, ADPF 779 (legítima defesa da honra).$$,
$$[
 {"pergunta": "Qual a diferença entre estado de necessidade e legítima defesa?", "resposta": "Na legítima defesa há uma agressão humana injusta, atual ou iminente, e o agente reage contra o agressor. No estado de necessidade há um perigo atual de qualquer origem (natureza, animal, acidente) e um conflito entre dois bens jurídicos legítimos, sacrificando-se um para salvar o outro. Na legítima defesa há ataque e reação; no estado de necessidade, ação de salvamento. Exemplo clássico: dois náufragos disputando a mesma tábua estão em estado de necessidade recíproco."},
 {"pergunta": "Cabe legítima defesa contra ataque de cachorro?", "resposta": "Se o animal ataca espontaneamente, há estado de necessidade, pois não existe agressão humana. Mas se o dono atiçou o cachorro contra a vítima, o animal é instrumento da agressão humana, e quem reage está em legítima defesa."},
 {"pergunta": "Quem age em legítima defesa precisa tentar fugir antes de reagir?", "resposta": "Não. O Direito brasileiro não exige o commodus discessus (fuga cômoda): ninguém é obrigado a ser covarde diante de uma agressão injusta. A possibilidade de fuga, porém, pode ser considerada na análise da moderação e da necessidade dos meios. No estado de necessidade é diferente: a inevitabilidade é requisito, e se havia como fugir do perigo sem sacrificar o bem alheio, não há excludente."},
 {"pergunta": "Quem age em estado de necessidade fica livre de indenizar?", "resposta": "Não necessariamente. Embora o ato não seja ilícito (art. 188, II, do CC), o terceiro inocente prejudicado, que não causou o perigo, tem direito à indenização (art. 929). Quem indenizou pode cobrar em regresso o verdadeiro causador do perigo (art. 930). Exemplo: quem desvia o carro para não atropelar uma criança e bate em outro veículo deve indenizar o dono desse veículo e pode cobrar de quem criou a situação."},
 {"pergunta": "O agente que se excede na legítima defesa sempre responde por crime doloso?", "resposta": "Não. O art. 23, parágrafo único, prevê o excesso doloso ou culposo. Se o excesso foi intencional, responde por dolo; se decorreu de erro evitável na avaliação da situação, responde por culpa, se houver forma culposa. A doutrina ainda admite o excesso exculpante, decorrente de medo, surpresa ou perturbação de ânimo, que pode afastar a culpabilidade."}
]$$::jsonb,
$$**Pegadinha 1:** "Na legítima defesa, a agressão deve ser **atual**; no estado de necessidade, o perigo pode ser **atual ou iminente**." Está **invertido**! O art. 25 fala em agressão **atual ou iminente**; o art. 24, em perigo **atual**. Macete: **L**egítima defesa = **L**ista maior.

**Pegadinha 2:** "O Código Penal adota a teoria diferenciadora do estado de necessidade." **Errado:** o CP adota a **unitária**; a diferenciadora está no **CPM**.

**Pegadinha 3:** "Cabe legítima defesa recíproca." **Errado** se ambas forem **reais**. É possível legítima defesa real contra **putativa**, e legítima defesa **sucessiva** contra o excesso.$$),

-- =====================================================================
-- PROCESSO CIVIL: PETIÇÃO INICIAL E RESPOSTA DO RÉU (5º)
-- =====================================================================
('b1000000-0000-4000-8000-000000000009', 'a1000000-0000-4000-8000-000000000005',
 'Petição Inicial no CPC/2015',
 'Elementos da ação, requisitos do art. 319, pedido e cumulação, valor da causa, emenda, indeferimento, improcedência liminar e efeitos da citação',
$$## Papel da petição inicial

A petição inicial é o ato que **instaura o processo** e **delimita a demanda**. Pelo **princípio da inércia** (art. 2º do CPC), a jurisdição só se movimenta por provocação da parte; depois, o processo segue por impulso oficial. Pelo **princípio da congruência** (arts. 141 e 492), o juiz decide nos limites do que foi pedido, sem julgar além (*ultra petita*), fora (*extra petita*) ou aquém (*citra petita*) do pedido.

## Elementos da ação (tria eadem)

1. **Partes:** quem pede (autor) e em face de quem se pede (réu).
2. **Causa de pedir:**
   - **remota:** os **fatos** (o contrato, o acidente);
   - **próxima:** os **fundamentos jurídicos**, isto é, a consequência jurídica que o autor extrai dos fatos (o inadimplemento gera o dever de pagar).
3. **Pedido:**
   - **imediato:** a **providência jurisdicional** (condenação, constituição, declaração);
   - **mediato:** o **bem da vida** pretendido (o dinheiro, o imóvel).

Os três elementos identificam a ação e são usados para verificar litispendência e coisa julgada (art. 337, §2º). O CPC adota a **teoria da substanciação**: os fatos narrados delimitam a demanda, e o juiz pode dar a eles qualificação jurídica diversa da indicada pelo autor (*iura novit curia*), desde que ouça as partes antes (art. 10).

## Requisitos (art. 319)

1. **O juízo a que é dirigida.** Ex.: "Excelentíssimo Senhor Doutor Juiz de Direito da __ Vara Cível da Comarca de __". O endereçamento correto exige saber a competência.
2. **Qualificação das partes:** nomes, prenomes, estado civil, existência de **união estável**, profissão, **CPF ou CNPJ**, **endereço eletrônico**, domicílio e residência do autor e do réu.
3. **O fato e os fundamentos jurídicos do pedido** (causa de pedir).
4. **O pedido com as suas especificações.**
5. **O valor da causa.**
6. **As provas** com que o autor pretende demonstrar a verdade dos fatos alegados.
7. **A opção do autor** pela realização ou não de audiência de conciliação ou de mediação.

Facilidades para o autor:
- se não dispuser dos dados do réu, pode requerer ao juiz **diligências** para obtê-los (§1º);
- a inicial **não será indeferida** se, mesmo faltando informações, for possível a citação do réu (§2º);
- também não será indeferida se a obtenção das informações tornar **impossível ou excessivamente oneroso** o acesso à justiça (§3º).

O advogado que postular em causa própria deve declarar seu endereço e número de inscrição na OAB (art. 106).

## Documentos indispensáveis (art. 320)

A inicial deve ser instruída com os documentos **indispensáveis à propositura** da ação: a **procuração** (art. 287), salvo exceções como a urgência (art. 104); e os documentos que a lei considera substanciais (ex.: a certidão de casamento no divórcio; o título executivo na execução; a prova escrita sem eficácia de título na ação monitória). Também se costuma juntar a declaração de hipossuficiência, se pedida a **gratuidade da justiça** (art. 99, §3º: presume-se verdadeira a alegação de insuficiência feita por pessoa natural).

## O pedido

### Características
- **Certo** (art. 322): expresso, não se admitindo pedido implícito, salvo exceções.
- **Determinado** (art. 324): definido quanto à qualidade e à quantidade.
- **Interpretado** conforme o **conjunto da postulação** e a **boa-fé** (art. 322, §2º).

### Pedidos implícitos (art. 322, §1º, e art. 323)
Compreendem-se no principal, mesmo sem pedido expresso: **juros legais, correção monetária, verbas de sucumbência** (custas e honorários) e as **prestações vincendas** em obrigações de trato sucessivo, enquanto durar a obrigação.

### Pedido genérico (art. 324, §1º)
Admitido nas hipóteses:
1. ações **universais**, se o autor não puder individuar os bens demandados (ex.: petição de herança);
2. quando não for possível determinar, desde logo, as **consequências do ato ou fato** (ex.: tratamento médico ainda em curso);
3. quando a determinação do valor depender de **ato a ser praticado pelo réu** (ex.: ação de exigir contas).

Na **ação de indenização por dano moral**, o valor pretendido deve ser **indicado** na inicial (art. 292, V).

### Cumulação de pedidos (art. 327)
É lícita contra o mesmo réu, ainda que não haja conexão, desde que:
- os pedidos sejam **compatíveis** entre si;
- o **mesmo juízo** seja competente para todos;
- o **procedimento** seja adequado para todos (se forem diferentes, admite-se o procedimento comum, com as técnicas especiais compatíveis, §2º).

Espécies:
- **Simples:** pedidos independentes (danos materiais e morais).
- **Sucessiva:** o segundo depende do acolhimento do primeiro (investigação de paternidade e alimentos).
- **Alternativa (art. 325):** quando, pela natureza da obrigação, o devedor puder cumprir de mais de um modo.
- **Subsidiária ou eventual (art. 326):** o juiz só conhece do pedido posterior se não acolher o anterior (rescisão do contrato ou, subsidiariamente, abatimento do preço).

### Alteração do pedido (art. 329)
- **Até a citação:** o autor pode aditar ou alterar o pedido ou a causa de pedir **independentemente de consentimento** do réu.
- **Até o saneamento:** pode fazê-lo **com o consentimento** do réu, assegurado o contraditório.
- **Depois do saneamento:** não é mais possível (estabilização da demanda).

## Valor da causa (arts. 291 a 293)

A toda causa será atribuído valor certo, **ainda que não tenha conteúdo econômico imediatamente aferível** (art. 291). Ele serve para calcular custas, honorários e multas, e para definir a competência dos Juizados. Critérios do art. 292:
- ação de **cobrança:** a soma do principal, da pena e dos juros vencidos até a propositura;
- ação de **alimentos:** a soma de **12 prestações** mensais;
- ação **indenizatória**, inclusive por dano moral: o **valor pretendido**;
- **cumulação** de pedidos: a **soma** de todos;
- pedidos **alternativos:** o de **maior** valor;
- pedido **subsidiário:** o valor do pedido **principal**;
- prestações vencidas e vincendas: a soma de todas, considerando as vincendas como uma anualidade (§§1º e 2º).

O juiz corrigirá **de ofício** o valor que não corresponder ao conteúdo patrimonial ou ao proveito econômico (§3º). O réu pode impugná-lo em **preliminar de contestação** (art. 293).

## Juízo de admissibilidade: os caminhos possíveis

Recebida a inicial, o juiz pode:
1. **determinar a emenda** (art. 321);
2. **indeferi-la** (art. 330);
3. **julgar liminarmente improcedente** o pedido (art. 332);
4. **recebê-la** e determinar a citação, designando a audiência do art. 334.

### 1. Emenda (art. 321)
Se a inicial não preencher os requisitos dos arts. 319 e 320, ou tiver defeitos e irregularidades capazes de dificultar o julgamento de mérito, o juiz determinará que o autor a emende ou complete em **15 dias**, **indicando com precisão** o que deve ser corrigido. Isso concretiza a **primazia do julgamento de mérito** (art. 4º) e a **cooperação** (art. 6º). Não cumprida a diligência, a inicial é indeferida.

### 2. Indeferimento (art. 330)
A petição inicial será indeferida quando:
- for **inepta**;
- a parte for manifestamente **ilegítima**;
- o autor carecer de **interesse processual**;
- não atendidas as prescrições dos arts. 106 e 321.

**Inépcia (§1º):** quando
1. lhe faltar **pedido ou causa de pedir**;
2. o pedido for **indeterminado**, fora das hipóteses de pedido genérico;
3. da **narração dos fatos não decorrer logicamente a conclusão**;
4. contiver **pedidos incompatíveis** entre si.

**Revisão de contratos bancários (§§2º e 3º):** o autor deve discriminar, na inicial, as obrigações que pretende controverter e quantificar o **valor incontroverso**, que continuará a ser pago.

**Recurso:** o indeferimento é **sentença sem resolução de mérito** (art. 485, I). Cabe **apelação**, e o juiz pode **retratar-se em 5 dias** (art. 331). Se não houver retratação, o réu é **citado** para responder ao recurso (§1º). Se a sentença for reformada, o prazo para contestar começa da intimação do retorno dos autos (§2º).

### 3. Improcedência liminar do pedido (art. 332)
Nas causas que **dispensem a fase instrutória**, o juiz, **independentemente da citação do réu**, julgará liminarmente improcedente o pedido que contrariar:
1. enunciado de **súmula do STF ou do STJ**;
2. acórdão do STF ou do STJ em julgamento de **recursos repetitivos**;
3. entendimento firmado em **IRDR** ou de **assunção de competência**;
4. enunciado de **súmula de Tribunal de Justiça sobre direito local**.

Também poderá julgar liminarmente improcedente se verificar, desde logo, a **prescrição ou a decadência** (§1º).

Características:
- é **sentença de mérito** (art. 487), apta a formar **coisa julgada material**;
- não transitada em julgado, o réu será **intimado** do trânsito (§2º);
- cabe **apelação**, com **retratação em 5 dias** (§3º); mantida a sentença, o réu é citado para contrarrazões (§4º).

### 4. Recebimento e audiência (art. 334)
Estando em ordem a inicial e não sendo caso de improcedência liminar, o juiz designa audiência de conciliação ou de mediação com antecedência mínima de **30 dias**, devendo o réu ser citado com pelo menos **20 dias** de antecedência.

- A audiência só **não** se realiza se **ambas** as partes manifestarem, expressamente, desinteresse na composição consensual, ou quando o direito **não admitir autocomposição** (§4º). O réu manifesta desinteresse por petição apresentada com **10 dias** de antecedência (§5º).
- O **não comparecimento injustificado** é ato atentatório à dignidade da justiça, com multa de até **2%** da vantagem econômica pretendida ou do valor da causa, revertida à União ou ao Estado (§8º).
- As partes devem estar acompanhadas por advogados ou defensores públicos (§9º) e podem constituir representante com poderes para negociar (§10).

## Efeitos da citação válida (art. 240)

A citação válida, ainda que ordenada por juízo incompetente:
- **induz litispendência**;
- torna **litigiosa a coisa**;
- **constitui em mora** o devedor (salvo nas hipóteses dos arts. 397 e 398 do CC, em que a mora já existe).

A **interrupção da prescrição**, operada pelo **despacho que ordena a citação**, ainda que proferido por juízo incompetente, **retroage à data de propositura da ação** (§1º), desde que o autor adote as providências necessárias para viabilizar a citação em **10 dias** (§2º). O autor não é prejudicado pela demora imputável exclusivamente ao serviço judiciário (§3º).

## Estrutura prática de uma petição inicial

1. Endereçamento.
2. Qualificação do autor, nome da ação e qualificação do réu.
3. Dos fatos.
4. Do direito (fundamentos jurídicos, doutrina e jurisprudência).
5. Da tutela provisória (se houver).
6. Dos pedidos (citação, procedência, condenação em custas e honorários).
7. Das provas.
8. Da opção pela audiência de conciliação ou mediação.
9. Do valor da causa.
10. Local, data, assinatura do advogado e número da OAB.

## Esquema de revisão

- Requisitos: art. 319 (7 incisos) + documentos indispensáveis (art. 320).
- Emenda: 15 dias, com indicação precisa do vício.
- Indeferimento: sem mérito, apelação com retratação em 5 dias.
- Improcedência liminar: com mérito, sem citação, mesmas hipóteses de precedentes + prescrição e decadência.
- Audiência do art. 334: só não ocorre se ambas as partes recusarem.
- Citação: litispendência, litigiosidade e mora; prescrição interrompida retroage à propositura.$$,
$$CPC/2015 (Lei 13.105/2015):
arts. 2º, 4º, 6º e 10 (inércia, primazia do mérito, cooperação e não surpresa);
art. 99, §3º (gratuidade); arts. 104, 106 e 287 (procuração e endereço do advogado);
arts. 141 e 492 (congruência);
arts. 240 e §§1º a 3º (efeitos da citação);
arts. 291 a 293 (valor da causa);
arts. 319 e 320 (requisitos e documentos indispensáveis);
art. 321 (emenda em 15 dias);
arts. 322 a 329 (pedido, cumulação e alteração);
arts. 330 e 331 (indeferimento e retratação);
art. 332 (improcedência liminar);
art. 334 (audiência de conciliação ou mediação);
arts. 485, I, e 487 (sentenças sem e com resolução de mérito).$$,
$$[
 {"pergunta": "O juiz pode indeferir a inicial direto, sem mandar emendar?", "resposta": "Em regra, não. O art. 321 impõe ao juiz o dever de oportunizar a emenda em 15 dias, indicando com precisão o que deve ser corrigido, em respeito à primazia do julgamento de mérito (art. 4º) e à vedação de decisão surpresa (art. 10). O indeferimento direto só se justifica quando o vício for insanável, como a manifesta ilegitimidade de parte ou a falta absoluta de interesse."},
 {"pergunta": "Indeferimento da inicial e improcedência liminar são a mesma coisa?", "resposta": "Não. O indeferimento (art. 330) gera sentença sem resolução de mérito (art. 485, I), por vício formal ou falta de legitimidade ou interesse, e o autor pode repropor a ação corrigindo o defeito (art. 486, §1º). A improcedência liminar (art. 332) é sentença de mérito (art. 487), faz coisa julgada material e impede a repropositura da mesma ação."},
 {"pergunta": "A audiência do art. 334 é obrigatória?", "resposta": "Ela é a regra no procedimento comum. Só deixa de ser realizada se ambas as partes manifestarem expressamente desinteresse (o autor na inicial e o réu por petição com 10 dias de antecedência) ou quando o direito não admitir autocomposição. O não comparecimento injustificado é ato atentatório à dignidade da justiça, com multa de até 2% da vantagem econômica pretendida ou do valor da causa (§8º)."},
 {"pergunta": "Posso mudar o pedido depois de ajuizar a ação?", "resposta": "Depende do momento (art. 329). Até a citação, o autor pode aditar ou alterar o pedido ou a causa de pedir livremente. Depois da citação e até o saneamento, só com o consentimento do réu, que terá prazo de 15 dias para se manifestar. Após o saneamento, a demanda está estabilizada e não pode mais ser alterada."},
 {"pergunta": "Preciso pedir expressamente juros, correção e honorários?", "resposta": "Não é obrigatório: juros legais, correção monetária e verbas de sucumbência, inclusive honorários advocatícios, estão compreendidos no pedido principal (art. 322, §1º). O mesmo vale para as prestações vincendas em obrigações periódicas (art. 323). Na prática, porém, recomenda-se pedi-los expressamente para evitar discussões."}
]$$::jsonb,
$$**Pegadinha 1:** "Basta que uma das partes manifeste desinteresse para que a audiência de conciliação não seja realizada." **Errado!** O art. 334, §4º, I, exige que **ambas** as partes manifestem desinteresse.

**Pegadinha 2:** o prazo de emenda é de **15 dias** (não 10, como no CPC/1973), e o juiz deve **indicar com precisão** o que corrigir.

**Pegadinha 3:** "Na improcedência liminar, o réu é citado antes da sentença." **Errado:** ela ocorre **independentemente da citação**. O réu só é **intimado** do trânsito em julgado ou citado para contrarrazões, se houver apelação mantida.

**Pegadinha 4:** na ação por dano moral, o valor da causa é o **valor pretendido** (art. 292, V); o pedido genérico não é mais aceito.$$),

('b1000000-0000-4000-8000-000000000010', 'a1000000-0000-4000-8000-000000000005',
 'Resposta do Réu: Contestação, Reconvenção e Revelia',
 'Prazos, defesas processuais e de mérito, preliminares do art. 337, ilegitimidade, impugnação especificada, reconvenção e revelia no CPC/2015',
$$## Visão geral

No CPC/2015, a defesa do réu foi **concentrada na contestação**. Matérias que no CPC/1973 exigiam peças próprias (exceção de incompetência, impugnação ao valor da causa, impugnação à gratuidade, reconvenção em peça separada) passaram a ser alegadas **dentro da contestação**. Permanecem autônomas a **arguição de impedimento e suspeição** do juiz (art. 146, em petição específica, no prazo de 15 dias do conhecimento do fato) e as **intervenções de terceiros** que o réu provoca (denunciação da lide e chamamento ao processo), embora estas sejam requeridas **na contestação** (arts. 126 e 131).

## Prazo da contestação (art. 335)

O réu tem **15 dias**, contados em **dias úteis** (art. 219), a partir:
1. da **audiência de conciliação ou de mediação**, ou da última sessão, quando qualquer parte não comparecer ou, comparecendo, não houver autocomposição;
2. do **protocolo do pedido de cancelamento** da audiência apresentado pelo réu, quando ambas as partes manifestarem desinteresse;
3. nos demais casos, da forma prevista no **art. 231** (ex.: juntada do aviso de recebimento, data da diligência do oficial, consulta à citação eletrônica).

**Litisconsórcio:** se o autor desistir da ação em relação a réu ainda não citado, o prazo para os demais corre da intimação da decisão que homologar a desistência (art. 335, §2º).

**Prazos em dobro:**
- litisconsortes com **procuradores diferentes**, de **escritórios distintos**, em autos **físicos** (art. 229; não se aplica a autos eletrônicos, §2º);
- **Fazenda Pública** (art. 183), **Ministério Público** (art. 180) e **Defensoria Pública** (art. 186).

## Tipos de defesa

### Defesa processual (preliminares)
Ataca a **regularidade do processo**, não o direito do autor.
- **Peremptória:** se acolhida, **extingue** o processo (litispendência, coisa julgada, perempção, convenção de arbitragem).
- **Dilatória:** se acolhida, apenas **retarda** o processo, sem extingui-lo (incompetência, que gera remessa dos autos; conexão, que gera reunião).

### Defesa de mérito
Ataca o **direito material** alegado pelo autor.
- **Direta:** o réu **nega os fatos** ("não houve contrato") ou nega suas **consequências jurídicas**. O ônus da prova continua com o autor (art. 373, I).
- **Indireta:** o réu admite os fatos, mas alega **fato novo** que impede, modifica ou extingue o direito do autor (pagamento, prescrição, compensação, novação, exceção de contrato não cumprido). O ônus de provar esse fato é do **réu** (art. 373, II), e o autor terá **15 dias para réplica** (art. 350).

## Princípios da contestação

### Eventualidade ou concentração (art. 336)
Incumbe ao réu alegar, na contestação, **toda a matéria de defesa**, expondo as razões de fato e de direito, e especificar as provas que pretende produzir. O que não for alegado fica **precluso**. Por isso o réu pode e deve apresentar **defesas subsidiárias**, ainda que logicamente contraditórias entre si ("não devo; se devo, já paguei; se não paguei, a dívida prescreveu").

Exceções (art. 342): depois da contestação, o réu só pode deduzir novas alegações quando
1. relativas a **direito ou fato superveniente**;
2. competir ao juiz **conhecer delas de ofício**;
3. por expressa autorização legal, puderem ser formuladas em qualquer tempo e grau de jurisdição.

### Impugnação especificada (art. 341)
O réu deve se manifestar **precisamente** sobre as alegações de fato da inicial. Presumem-se **verdadeiras** as não impugnadas, **salvo** se:
1. não for admissível, a seu respeito, a **confissão** (direitos indisponíveis);
2. a inicial não estiver acompanhada de instrumento que a lei considere da **substância do ato** (ex.: escritura pública para compra e venda de imóvel acima de 30 salários mínimos);
3. estiverem em **contradição com a defesa**, considerada em seu conjunto.

**Não se aplica** ao **defensor público**, ao **advogado dativo** e ao **curador especial** (parágrafo único), que podem apresentar **contestação por negativa geral**.

## Preliminares (art. 337)

Incumbe ao réu, **antes de discutir o mérito**, alegar:
1. inexistência ou nulidade da **citação**;
2. **incompetência absoluta e relativa**;
3. incorreção do **valor da causa**;
4. **inépcia** da petição inicial;
5. **perempção** (o autor deu causa, por 3 vezes, à extinção por abandono, art. 486, §3º);
6. **litispendência**;
7. **coisa julgada**;
8. **conexão**;
9. **incapacidade** da parte, **defeito de representação** ou falta de autorização;
10. **convenção de arbitragem**;
11. **ausência de legitimidade ou de interesse** processual;
12. falta de **caução** ou de outra prestação que a lei exige como preliminar;
13. **indevida concessão** do benefício de gratuidade de justiça.

### Litispendência e coisa julgada (§§1º a 4º)
Verificam-se quando se reproduz ação **anteriormente ajuizada**. Uma ação é idêntica a outra quando possui as **mesmas partes, a mesma causa de pedir e o mesmo pedido**. Há **litispendência** quando se repete ação **em curso**; há **coisa julgada** quando se repete ação já decidida por decisão **transitada em julgado**.

### Conhecimento de ofício (§§5º e 6º)
O juiz conhece **de ofício** de todas as matérias do art. 337, **exceto** a **convenção de arbitragem** e a **incompetência relativa**. A ausência de alegação da existência de convenção de arbitragem implica **aceitação da jurisdição estatal** e renúncia ao juízo arbitral. Do mesmo modo, a incompetência relativa não alegada é **prorrogada** (art. 65).

### Incompetência alegada no domicílio do réu (art. 340)
Havendo alegação de incompetência, relativa ou absoluta, a contestação pode ser protocolada no **foro de domicílio do réu**, com comunicação imediata ao juiz da causa, preferencialmente por meio eletrônico. A alegação **suspende** a realização da audiência de conciliação, se já designada.

### Alegação de ilegitimidade passiva (arts. 338 e 339)
- Quando o réu alegar que é **parte ilegítima** ou que **não é o responsável** pelo prejuízo, o juiz facultará ao autor, em **15 dias**, a **alteração da petição inicial** para substituir o réu (art. 338). Feita a substituição, o autor reembolsará as despesas e pagará honorários ao procurador do réu excluído, de **3% a 5%** do valor da causa (ou por apreciação equitativa, se irrisório).
- O réu, ao alegar sua ilegitimidade, **deve indicar** o sujeito passivo da relação discutida sempre que tiver conhecimento, sob pena de arcar com as despesas processuais e de **indenizar o autor** pelos prejuízos decorrentes da falta de indicação (art. 339). O autor pode, em vez de substituir, incluir o indicado como **litisconsorte** passivo (§2º).

## Outras matérias da contestação

- **Impugnação ao valor da causa** (art. 293), sob pena de preclusão.
- **Impugnação à gratuidade** concedida ao autor (art. 100).
- **Arguição de falsidade** de documento juntado com a inicial (art. 430).
- **Denunciação da lide** (art. 126) e **chamamento ao processo** (art. 131).
- **Especificação de provas** (art. 336).

## Reconvenção (art. 343)

É a **ação do réu contra o autor** no mesmo processo. Na contestação, é lícito ao réu propor reconvenção para manifestar pretensão própria, **conexa com a ação principal ou com o fundamento da defesa**.

Características:
- é proposta **na própria contestação**, em tópico destacado, com **valor da causa próprio** (art. 292, caput);
- o autor será intimado, na pessoa de seu advogado, para apresentar **resposta em 15 dias** (§1º);
- é **autônoma**: a desistência da ação ou a ocorrência de causa extintiva que impeça o exame do mérito da ação principal **não obsta** o prosseguimento da reconvenção (§2º);
- pode ser proposta contra o autor **e terceiro** (§3º) ou pelo réu **em litisconsórcio com terceiro** (§4º);
- se o autor for **substituto processual**, o reconvinte deve afirmar ser titular de direito em face do substituído, e a reconvenção será proposta em face do autor, também na qualidade de substituto (§5º);
- o réu pode propor reconvenção **independentemente de oferecer contestação** (§6º).

Não confunda com o **pedido contraposto**, típico dos Juizados Especiais (art. 31 da Lei 9.099/1995) e de algumas ações especiais (ex.: possessórias, art. 556), que é feito na própria contestação, de forma mais simples, e deve se fundar nos **mesmos fatos** da causa.

## Revelia (arts. 344 a 346)

Se o réu **não contestar** a ação, será considerado **revel**.

### Efeitos
1. **Material:** presunção de **veracidade das alegações de fato** formuladas pelo autor (art. 344).
2. **Processual:** os prazos contra o revel que **não tenha patrono nos autos** fluem da data da **publicação** do ato decisório no órgão oficial (art. 346).
3. **Julgamento antecipado do mérito** (art. 355, II), quando ocorrer o efeito material e não houver requerimento de prova pelo revel (art. 349).

### Quando a presunção não ocorre (art. 345)
1. havendo **pluralidade de réus**, algum deles **contestar a ação** (desde que os fatos sejam comuns);
2. o litígio versar sobre **direitos indisponíveis**;
3. a petição inicial não estiver acompanhada de **instrumento** que a lei considere indispensável à prova do ato;
4. as alegações de fato formuladas pelo autor forem **inverossímeis** ou estiverem em **contradição com prova** constante dos autos.

### Direitos do revel
- pode **intervir** no processo em qualquer fase, recebendo-o **no estado em que se encontrar** (art. 346, parágrafo único);
- pode **produzir provas**, contrapostas às alegações do autor, desde que se faça representar nos autos a tempo de praticar os atos processuais indispensáveis a essa produção (art. 349).

### Curador especial
O juiz nomeará **curador especial** ao réu **preso revel** e ao réu revel **citado por edital ou com hora certa**, enquanto não constituído advogado (art. 72, II). A função é exercida pela **Defensoria Pública** (parágrafo único), que pode contestar por negativa geral.

## Esquema de revisão

- Prazo: 15 dias úteis (art. 335); dobro para litisconsortes com advogados distintos em autos físicos, Fazenda, MP e Defensoria.
- Eventualidade: toda a defesa na contestação; novas alegações só nas hipóteses do art. 342.
- Impugnação especificada: fato não impugnado se presume verdadeiro; não vale para defensor, dativo e curador.
- Preliminares do art. 337: o juiz conhece de ofício, exceto arbitragem e incompetência relativa.
- Ilegitimidade: autor pode substituir o réu em 15 dias; réu deve indicar o legitimado.
- Reconvenção: na contestação, autônoma, possível sem contestar.
- Revelia: presunção relativa de veracidade dos fatos, afastada nas hipóteses do art. 345.$$,
$$CPC/2015:
arts. 65 e 72, II (prorrogação de competência e curador especial);
arts. 100, 126, 131 e 146 (gratuidade, intervenção de terceiros e impedimento/suspeição);
arts. 180, 183, 186 e 229 (prazos em dobro); arts. 219 e 231 (dias úteis e termo inicial);
art. 293 (impugnação ao valor da causa);
art. 335 (prazo de 15 dias); art. 336 (eventualidade);
art. 337 e §§ (preliminares; §5º: o que o juiz não conhece de ofício);
arts. 338 a 340 (ilegitimidade e incompetência);
art. 341 (impugnação especificada); art. 342 (novas alegações);
art. 343 (reconvenção); arts. 344 a 346 e 349 (revelia);
arts. 350, 355, II, 373 e 430.
Lei 9.099/1995, art. 31 (pedido contraposto).$$,
$$[
 {"pergunta": "A revelia significa que o autor ganha automaticamente?", "resposta": "Não. A revelia gera presunção relativa de veracidade dos fatos alegados, não das consequências jurídicas pretendidas. O juiz ainda analisa se o direito invocado decorre daqueles fatos e pode julgar improcedente o pedido. Além disso, a presunção é afastada nas hipóteses do art. 345, como direitos indisponíveis, alegações inverossímeis ou contestação apresentada por um dos litisconsortes."},
 {"pergunta": "Onde alego a incompetência relativa no CPC/2015?", "resposta": "Em preliminar de contestação (art. 337, II), e não mais por exceção de incompetência em peça apartada. Se o réu não alegar, ocorre a prorrogação da competência (art. 65). A contestação com essa alegação pode ser protocolada no foro do domicílio do réu, com comunicação imediata ao juízo da causa, o que suspende a audiência de conciliação já designada (art. 340)."},
 {"pergunta": "Posso apresentar reconvenção sem contestar?", "resposta": "Sim. O art. 343, §6º, permite que o réu proponha a reconvenção independentemente de oferecer contestação. Nesse caso, porém, ele poderá ser considerado revel quanto à ação principal, com os efeitos do art. 344, salvo se a reconvenção, por seu conteúdo, contradisser os fatos narrados na inicial."},
 {"pergunta": "O que acontece se eu alegar que sou parte ilegítima?", "resposta": "O juiz dará ao autor 15 dias para, querendo, alterar a petição inicial e substituir o réu (art. 338). Se o autor substituir, terá de reembolsar as despesas e pagar honorários de 3% a 5% do valor da causa ao advogado do réu excluído. Por outro lado, você tem o dever de indicar quem é o verdadeiro responsável, se souber, sob pena de pagar as despesas e indenizar o autor (art. 339)."},
 {"pergunta": "Qual a diferença entre defesa de mérito direta e indireta?", "resposta": "Na defesa direta, o réu nega os fatos constitutivos do direito do autor ou suas consequências jurídicas (por exemplo, nega que o contrato tenha sido celebrado), e o ônus da prova continua com o autor. Na indireta, o réu admite os fatos, mas alega fato impeditivo, modificativo ou extintivo do direito do autor (pagamento, prescrição, compensação). Nesse caso, o ônus de provar é do réu (art. 373, II), e o autor terá 15 dias para réplica (art. 350)."}
]$$::jsonb,
$$**Pegadinha 1:** "O juiz conhece de ofício de todas as matérias do art. 337." **Errado!** Ficam de fora a **convenção de arbitragem** e a **incompetência relativa** (§5º). Macete: o juiz **não** conhece de ofício "**A**rbitragem e **R**elativa" (**AR**).

**Pegadinha 2:** o prazo de 15 dias conta em **dias úteis** (art. 219), e o prazo em dobro dos litisconsortes **não se aplica a autos eletrônicos** (art. 229, §2º).

**Pegadinha 3:** "A reconvenção deve ser apresentada em peça autônoma, no mesmo prazo da contestação." **Errado:** no CPC/2015 ela é proposta **na própria contestação** (art. 343).

**Pegadinha 4:** "Havendo litisconsortes, a contestação de um sempre afasta os efeitos da revelia dos demais." Só quanto aos **fatos comuns**.$$),

-- =====================================================================
-- DIREITO DO TRABALHO (7º)
-- =====================================================================
('b1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000006',
 'Relação de Emprego e seus Requisitos',
 'Princípios, requisitos dos arts. 2º e 3º da CLT, figuras afins, empregador, grupo econômico, terceirização e pejotização',
$$## Relação de trabalho x relação de emprego

- **Relação de trabalho** é o **gênero**: toda prestação de serviço por pessoa física a outrem (autônomo, eventual, avulso, estagiário, voluntário, cooperado, empregado).
- **Relação de emprego** é a **espécie**: aquela em que estão presentes os requisitos dos arts. 2º e 3º da CLT. Só ela atrai a proteção completa da legislação trabalhista (carteira assinada, férias, 13º, FGTS, limites de jornada).

Desde a EC 45/2004, a Justiça do Trabalho é competente para as ações oriundas da **relação de trabalho** em geral (art. 114, I, da CF), mas a CLT só se aplica integralmente à relação de **emprego**.

## Princípios que orientam a análise

1. **Proteção:** o Direito do Trabalho existe para compensar a desigualdade entre as partes. Desdobra-se em:
   - ***in dubio pro operario***: na dúvida sobre o sentido da norma, a interpretação mais favorável ao trabalhador (não se aplica à valoração das provas);
   - **norma mais favorável:** havendo várias normas aplicáveis, prevalece a mais benéfica, independentemente da hierarquia;
   - **condição mais benéfica:** vantagens já conquistadas não podem ser suprimidas; alterações no regulamento só atingem os admitidos depois (Súmula 51, I, do TST).
2. **Primazia da realidade:** os **fatos prevalecem sobre os documentos**. O nome dado ao contrato não importa; importa como o trabalho é efetivamente prestado.
3. **Continuidade:** presume-se que o contrato é por prazo indeterminado. O ônus de provar o término do contrato, quando negados a prestação de serviço e o despedimento, é do **empregador** (Súmula 212 do TST).
4. **Irrenunciabilidade:** o empregado não pode, em regra, renunciar a direitos trabalhistas. São **nulos** os atos praticados com o objetivo de desvirtuar, impedir ou fraudar a aplicação da CLT (art. 9º).

## Requisitos da relação de emprego

O art. 3º da CLT considera empregado toda **pessoa física** que prestar serviços de natureza **não eventual** a empregador, sob a **dependência** deste e mediante **salário**. Somando a **pessoalidade** do art. 2º, chega-se a cinco requisitos (macete **SHOPP**):

### 1. Subordinação
É o requisito mais importante e o que mais diferencia o empregado do autônomo. O empregado se sujeita ao **poder diretivo** do empregador quanto ao **modo** de prestar o serviço (horários, ordens, fiscalização, punições).
- Prevalece a subordinação **jurídica** (decorre do contrato), e não a econômica (dependência financeira) nem a técnica (o empregador pode até saber menos que o empregado).
- **Subordinação estrutural:** a doutrina reconhece o empregado que se insere na **dinâmica e na estrutura** da empresa, mesmo sem receber ordens diretas.
- **Meios telemáticos:** os meios telemáticos e informatizados de comando, controle e supervisão se equiparam, para fins de subordinação, aos meios pessoais e diretos (art. 6º, parágrafo único). Daí o debate sobre a **subordinação algorítmica** dos trabalhadores de plataformas.

### 2. Habitualidade (não eventualidade)
O trabalho se insere nas **necessidades permanentes** da atividade do tomador, com expectativa de **continuidade**. Não significa trabalhar todos os dias: o professor que leciona uma vez por semana, todo semestre, presta trabalho não eventual. Eventual é o trabalhador contratado para um evento específico, esporádico, alheio à rotina do tomador (o eletricista chamado para um conserto pontual).

### 3. Onerosidade
Há **contraprestação** pelo trabalho ou, ao menos, **expectativa** de pagamento (onerosidade subjetiva). O trabalho **voluntário** (Lei 9.608/1998), prestado a entidade pública ou instituição privada sem fins lucrativos, é gratuito por natureza e não gera vínculo.

### 4. Pessoalidade
O contrato é *intuitu personae* em relação ao **empregado**: ele não pode se fazer substituir livremente por outra pessoa. Substituições eventuais, consentidas pelo empregador, não descaracterizam o vínculo. A pessoalidade **não existe em relação ao empregador**: a mudança na propriedade ou na estrutura da empresa não afeta os contratos (arts. 10 e 448).

### 5. Pessoa física
O empregado é sempre **pessoa natural**. A contratação de pessoa jurídica para mascarar uma relação de emprego (**pejotização**) é fraude quando presentes os demais requisitos.

### O que NÃO é requisito
- **Exclusividade:** o empregado pode ter mais de um emprego, havendo compatibilidade de horários.
- **Local de trabalho:** não se distingue entre o trabalho realizado no estabelecimento do empregador, o executado no domicílio do empregado e o realizado a distância (art. 6º).
- **Carteira assinada:** a falta de registro não impede o reconhecimento do vínculo; é exatamente o que se pede na ação de reconhecimento.

## Figuras afins (trabalhadores sem vínculo de emprego)

- **Autônomo:** trabalha por conta própria, assume os riscos e organiza o próprio trabalho, sem subordinação. O **art. 442-B** (Reforma Trabalhista) dispõe que a contratação do autônomo, cumpridas as formalidades legais, com ou sem exclusividade, de forma contínua ou não, afasta a qualidade de empregado. A doutrina majoritária ressalva que, presente a subordinação, prevalece a primazia da realidade.
- **Eventual:** presta serviços esporádicos, alheios à atividade normal do tomador.
- **Avulso:** presta serviços a diversos tomadores com a **intermediação** obrigatória do sindicato ou do órgão gestor de mão de obra (portuários). Não tem vínculo, mas a CF garante **igualdade de direitos** com o empregado (art. 7º, XXXIV).
- **Estagiário:** não tem vínculo se cumpridos os requisitos da **Lei 11.788/2008** (matrícula e frequência regular, termo de compromisso, compatibilidade entre as atividades e o currículo). O descumprimento gera vínculo de emprego (art. 3º, §2º).
- **Cooperado:** qualquer que seja o ramo da cooperativa, não existe vínculo entre ela e seus associados, nem entre estes e os tomadores (art. 442, parágrafo único), salvo fraude.
- **Doméstico:** é empregado, mas regido pela **LC 150/2015**. Exige trabalho para pessoa ou família, no âmbito residencial, **sem finalidade lucrativa**, por **mais de 2 dias por semana**. É vedada a contratação de menor de 18 anos.

### Contratos especiais
- **Aprendiz (art. 428):** contrato especial, por prazo determinado de até **2 anos**, para pessoas de **14 a 24 anos** (o limite máximo não se aplica à pessoa com deficiência), com formação técnico-profissional.
- **Empregado hipersuficiente (art. 444, parágrafo único):** portador de **diploma de nível superior** que receba salário igual ou superior a **2 vezes o teto do RGPS** pode negociar diretamente com o empregador as matérias do art. 611-A, com a mesma eficácia de norma coletiva.

## Trabalho proibido x trabalho ilícito

- **Proibido (irregular):** a lei veda a prestação em certas condições para proteger o trabalhador (ex.: trabalho noturno de menor). O contrato é nulo para o futuro, mas o trabalhador **recebe todos os direitos** do período trabalhado.
- **Ilícito:** o objeto é criminoso (ex.: jogo do bicho). O contrato é **nulo** e não gera efeitos trabalhistas (OJ 199 da SDI-1 do TST).
- **Administração Pública sem concurso:** a contratação é nula (art. 37, II e §2º, da CF), e o trabalhador só tem direito às **horas trabalhadas** (saldo de salário) e aos depósitos do **FGTS** (Súmula 363 do TST).

## Idade mínima (art. 7º, XXXIII, da CF)

- proibido **qualquer trabalho** a menor de **16 anos**, salvo como **aprendiz**, a partir dos **14**;
- proibido trabalho **noturno, perigoso ou insalubre** a menor de **18 anos**.

## O empregador

Considera-se empregador a empresa, individual ou coletiva, que, **assumindo os riscos da atividade econômica**, admite, assalaria e dirige a prestação pessoal de serviço (art. 2º). Daí o **princípio da alteridade**: os riscos do negócio são do empregador, que não pode repassar ao empregado os prejuízos (ex.: descontar do salário a queda nas vendas).

Equiparam-se ao empregador os profissionais liberais, as instituições de beneficência, as associações recreativas e outras instituições sem fins lucrativos que admitirem empregados (art. 2º, §1º).

### Grupo econômico (art. 2º, §§2º e 3º)
As empresas do mesmo grupo econômico são **responsáveis solidárias** pelas obrigações decorrentes da relação de emprego. Desde a Reforma, o grupo pode ser **por subordinação** (há uma empresa líder) ou **por coordenação** (empresas autônomas atuando em conjunto). Porém, a **mera identidade de sócios** não caracteriza grupo: é necessária a demonstração do **interesse integrado**, da **efetiva comunhão de interesses** e da **atuação conjunta**.

### Sucessão de empregadores (arts. 10, 448 e 448-A)
A mudança na propriedade ou na estrutura jurídica da empresa não afeta os contratos nem os direitos adquiridos dos empregados. As obrigações trabalhistas, inclusive as contraídas quando os empregados trabalhavam para a sucedida, são de responsabilidade do **sucessor**. A empresa sucedida responde **solidariamente** com a sucessora quando ficar comprovada **fraude** na transferência.

## Terceirização

A Lei 6.019/1974, alterada pelas Leis 13.429/2017 e 13.467/2017, autoriza a terceirização de **quaisquer atividades**, inclusive a **atividade principal** da contratante (art. 4º-A). O STF confirmou a licitude da terceirização da atividade-fim (ADPF 324 e RE 958.252, Tema 725).

Regras principais:
- não se configura vínculo entre os trabalhadores terceirizados e a contratante (art. 4º-A, §2º), salvo se presentes **pessoalidade e subordinação direta** com o tomador;
- os terceirizados que trabalham nas dependências da contratante têm as mesmas condições de **alimentação em refeitório**, **transporte**, **atendimento médico** e **treinamento** dos empregados dela (art. 4º-C);
- **quarentena:** o empregado demitido não pode prestar serviços à mesma empresa como terceirizado antes de **18 meses** (art. 5º-D); e a pessoa jurídica cujos sócios tenham sido empregados da contratante nos últimos 18 meses não pode ser contratada (art. 5º-C), salvo aposentados;
- a contratante responde **subsidiariamente** pelas obrigações trabalhistas do período da prestação (art. 5º-A, §5º, e Súmula 331, IV, do TST);
- na **Administração Pública**, a responsabilidade subsidiária depende de prova de **culpa na fiscalização** do contrato (Súmula 331, V, do TST; STF, Tema 246 e Tema 1118, que atribuiu ao trabalhador o ônus de comprovar essa falha).

## Temas em aberto no STF

- **Motoristas e entregadores de aplicativo:** o STF reconheceu repercussão geral (Tema 1291, RE 1.446.336). Enquanto não houver tese, a Justiça do Trabalho decide caso a caso, e a 1ª Turma do STF já afastou o vínculo em casos individuais.
- **Pejotização e contratos civis de prestação de serviços:** no Tema 1389 (ARE 1.532.603), o STF determinou a **suspensão nacional** dos processos que discutem a licitude da contratação de autônomos e pessoas jurídicas, a competência da Justiça do Trabalho e o ônus da prova.

Confira sempre o andamento desses temas antes da prova: o resultado pode mudar a forma de analisar os requisitos da relação de emprego.

## Esquema de revisão

- Requisitos: **SHOPP** (Subordinação, Habitualidade, Onerosidade, Pessoalidade, Pessoa física).
- Subordinação jurídica é o principal critério; exclusividade não é requisito.
- Primazia da realidade + art. 9º da CLT: fraudes são nulas.
- Doméstico: mais de 2 dias por semana (LC 150/2015).
- Grupo econômico: solidariedade; mera identidade de sócios não basta.
- Terceirização: lícita em qualquer atividade; tomador responde subsidiariamente.$$,
$$CF/88: art. 7º, XXXIII e XXXIV; art. 37, II e §2º; art. 114, I.
CLT (Decreto-Lei 5.452/1943):
art. 2º e §§1º a 3º (empregador, alteridade e grupo econômico);
art. 3º (conceito de empregado); art. 6º e parágrafo único (trabalho a distância e meios telemáticos);
art. 9º (nulidade de atos fraudulentos); arts. 10, 448 e 448-A (sucessão);
art. 428 (aprendiz); art. 442, parágrafo único (cooperativas); art. 442-B (autônomo);
art. 444, parágrafo único (hipersuficiente).
LC 150/2015 (doméstico), art. 1º. Lei 11.788/2008 (estágio), art. 3º. Lei 9.608/1998 (voluntário).
Lei 6.019/1974: arts. 4º-A, 4º-C, 5º-A, 5º-C e 5º-D (terceirização).
TST: Súmulas 51, 212, 331 e 363; OJ 199 da SDI-1.
STF: ADPF 324; RE 958.252 (Tema 725); Temas 246, 1118, 1291 e 1389.$$,
$$[
 {"pergunta": "Diarista que trabalha dois dias por semana é empregada doméstica?", "resposta": "Não. A LC 150/2015 exige, para o vínculo doméstico, a prestação de serviços por mais de 2 dias por semana (art. 1º). Quem trabalha até 2 dias por semana na mesma residência é diarista, sem vínculo empregatício. Para empregados urbanos comuns, a análise é da não eventualidade, sem esse critério numérico."},
 {"pergunta": "Contrato de PJ impede o reconhecimento de vínculo?", "resposta": "Não por si só. Pelo princípio da primazia da realidade e pelo art. 9º da CLT, se presentes pessoalidade, onerosidade, habitualidade e subordinação, o vínculo de emprego deve ser reconhecido, independentemente do nome dado ao contrato. Atenção, porém: a licitude desses contratos está em discussão no STF (Tema 1389), com suspensão nacional dos processos sobre o tema."},
 {"pergunta": "Exclusividade é requisito da relação de emprego?", "resposta": "Não. O empregado pode ter mais de um emprego, desde que haja compatibilidade de horários. E o art. 442-B deixa claro que a exclusividade, por si só, não transforma o autônomo em empregado. O que define o vínculo é o conjunto dos requisitos, especialmente a subordinação."},
 {"pergunta": "Duas empresas com os mesmos sócios formam grupo econômico?", "resposta": "Não automaticamente. Desde a Reforma Trabalhista, o art. 2º, §3º, da CLT exige a demonstração do interesse integrado, da efetiva comunhão de interesses e da atuação conjunta das empresas. A mera identidade de sócios não basta. Caracterizado o grupo, as empresas respondem solidariamente pelos créditos trabalhistas."},
 {"pergunta": "O estagiário pode ter o vínculo de emprego reconhecido?", "resposta": "Sim, se o estágio for desvirtuado. A Lei 11.788/2008 exige matrícula e frequência regular do estudante, termo de compromisso entre estudante, empresa e instituição de ensino, e compatibilidade entre as atividades e o que está no termo. Se esses requisitos forem descumpridos, ou se o estagiário for usado como mão de obra comum, forma-se vínculo de emprego (art. 3º, §2º)."}
]$$::jsonb,
$$**Pegadinha 1:** "A exclusividade é requisito da relação de emprego." **Falso!** Os requisitos são **SHOPP**.

**Pegadinha 2:** "A subordinação econômica caracteriza a relação de emprego." **Errado:** exige-se a subordinação **jurídica**.

**Pegadinha 3:** "A pessoalidade é exigida de ambas as partes." **Errado:** só do **empregado**. A troca de dono da empresa não afeta o contrato (arts. 10 e 448).

**Pegadinha 4:** "Após a Reforma, a terceirização só é lícita na atividade-meio." **Errado:** é lícita em **qualquer atividade** (art. 4º-A da Lei 6.019/1974 e STF, Tema 725).$$),

('b1000000-0000-4000-8000-000000000012', 'a1000000-0000-4000-8000-000000000006',
 'Jornada de Trabalho e Horas Extras',
 'Tempo à disposição, controle de ponto, horas extras, compensação, banco de horas, 12x36, trabalho noturno, intervalos e negociação coletiva',
$$## Conceitos básicos

- **Jornada de trabalho:** o tempo **diário** em que o empregado presta serviços ou fica à disposição do empregador.
- **Duração do trabalho:** conceito mais amplo, que abrange os limites diário, semanal e mensal.
- **Horário de trabalho:** o momento de início e fim da jornada, com os intervalos.

## Limites constitucionais

O art. 7º, XIII, da CF fixa a duração do trabalho normal em **8 horas diárias e 44 semanais**, facultada a compensação de horários e a redução da jornada mediante **acordo ou convenção coletiva**. Para **turnos ininterruptos de revezamento**, a jornada é de **6 horas**, salvo negociação coletiva (inciso XIV).

### Jornadas especiais (exemplos)
- **Bancários:** 6 horas diárias e 30 semanais (art. 224); os que exercem cargo de confiança com gratificação de pelo menos 1/3 do salário cumprem 8 horas (§2º).
- **Turnos ininterruptos:** se a negociação coletiva fixar jornada de até **8 horas**, a 7ª e a 8ª horas **não** são pagas como extras (Súmula 423 do TST).
- **Tempo parcial (art. 58-A):** até 30 horas semanais sem horas extras, ou até 26 horas com até 6 extras.

### Como calcular a hora normal
Para quem trabalha 44 horas semanais, o divisor mensal é **220**. Exemplo: salário de R$ 2.200,00 ÷ 220 = R$ 10,00 por hora. A hora extra, com adicional mínimo de 50%, vale R$ 15,00.

## Tempo à disposição (art. 4º)

Considera-se de serviço efetivo o período em que o empregado esteja **à disposição do empregador**, aguardando ou executando ordens.

Desde a Reforma Trabalhista, **não** se considera tempo à disposição a permanência do empregado nas dependências da empresa **por escolha própria** (art. 4º, §2º), por exemplo para buscar proteção pessoal em caso de insegurança nas vias públicas ou más condições climáticas, ou para práticas religiosas, descanso, lazer, estudo, alimentação, atividades de relacionamento social, higiene pessoal e **troca de roupa ou uniforme, quando não houver obrigatoriedade** de fazê-la na empresa.

### Horas in itinere
Foram **extintas** pela Reforma: o tempo de deslocamento da residência até a efetiva ocupação do posto de trabalho e de volta, por qualquer meio, **inclusive o fornecido pelo empregador**, **não é computado** na jornada (art. 58, §2º).

### Variações de horário
Não são descontadas nem computadas como jornada extraordinária as variações de horário no registro de ponto **não excedentes de 5 minutos**, observado o limite máximo de **10 minutos diários** (art. 58, §1º). Se ultrapassado o limite, conta-se **todo** o tempo que exceder a jornada normal.

### Sobreaviso e prontidão
- **Sobreaviso:** o empregado permanece **em casa** ou à distância, aguardando chamado, submetido a controle patronal. Recebe **1/3** do salário-hora (art. 244, §2º, aplicado por analogia). O simples uso de celular ou outros instrumentos telemáticos **não caracteriza**, por si só, o sobreaviso; é preciso estar em regime de plantão (Súmula 428 do TST).
- **Prontidão:** o empregado permanece **nas dependências** do empregador aguardando ordens. Recebe **2/3** do salário-hora (art. 244, §3º).

## Controle de jornada (art. 74)

- Estabelecimentos com **mais de 20 trabalhadores** são obrigados a registrar a entrada e a saída, em registro manual, mecânico ou eletrônico (§2º, redação da Lei 13.874/2019).
- Admite-se o **ponto por exceção** (só se anotam as horas extras, faltas etc.) mediante acordo individual escrito, convenção ou acordo coletivo (§4º).
- A não apresentação injustificada dos controles pelo empregador obrigado gera **presunção relativa** de veracidade da jornada alegada pelo empregado. Cartões com **horários de entrada e saída uniformes** ("cartões britânicos") são inválidos como prova (Súmula 338, I e III, do TST).

## Horas extras

- A duração diária pode ser acrescida de horas extras em número **não excedente de 2**, por **acordo individual**, convenção ou acordo coletivo (art. 59).
- **Adicional mínimo de 50%** sobre a hora normal (art. 7º, XVI, da CF e art. 59, §1º). Normas coletivas podem prever percentual maior.
- **Necessidade imperiosa (art. 61):** em caso de **força maior** ou para atender à realização ou conclusão de **serviços inadiáveis**, a duração pode exceder o limite legal ou convencionado, independentemente de norma coletiva. Nos serviços inadiáveis, o limite é de **12 horas** diárias (§2º).
- **Atividades insalubres (art. 60):** a prorrogação exige **licença prévia** da autoridade competente em segurança e saúde do trabalho, **exceto** na jornada 12x36 (parágrafo único).

### Reflexos e supressão
- As horas extras **habituais** integram a remuneração e refletem em **DSR** (Súmula 172 do TST), férias com 1/3, 13º salário, aviso prévio e FGTS.
- A **supressão**, pelo empregador, de horas extras prestadas com habitualidade durante pelo menos **1 ano** assegura ao empregado **indenização** de 1 mês das horas suprimidas para cada ano ou fração igual ou superior a 6 meses (Súmula 291 do TST).

## Compensação de jornada e banco de horas

A compensação permite que o excesso de horas em um dia seja compensado pela diminuição em outro, **sem pagamento de horas extras**.

- **Banco de horas anual:** compensação em até **1 ano**, exige **acordo ou convenção coletiva** (art. 59, §2º).
- **Banco de horas semestral:** compensação em até **6 meses**, pode ser pactuado por **acordo individual escrito** (art. 59, §5º).
- **Compensação no mesmo mês:** pode ser feita por acordo individual, **tácito ou escrito** (art. 59, §6º).
- **Rescisão:** as horas não compensadas são pagas como extras, calculadas sobre o valor da remuneração na data da rescisão (art. 59, §3º).
- **Irregularidade formal (art. 59-B):** o não atendimento das exigências legais para a compensação, se não ultrapassada a duração máxima semanal, gera o pagamento **apenas do adicional** sobre as horas excedentes à jornada diária, e não da hora inteira. A prestação de horas extras habituais **não descaracteriza** o acordo de compensação ou o banco de horas (parágrafo único).

### Escala 12x36 (art. 59-A)
Doze horas seguidas de trabalho por trinta e seis de descanso ininterruptas, estabelecida por **acordo individual escrito**, convenção ou acordo coletivo, observados ou indenizados os intervalos para repouso e alimentação. A remuneração mensal já abrange o descanso semanal remunerado e o descanso em feriados, e são consideradas compensadas as prorrogações em trabalho noturno. O STF declarou constitucional a pactuação por acordo individual (ADI 5994).

## Trabalho noturno

- **Urbano (art. 73):** das **22h às 5h**. A hora noturna é **reduzida** (52 minutos e 30 segundos), e o adicional é de, no mínimo, **20%**.
- **Rural (Lei 5.889/1973, art. 7º):** das **21h às 5h** na **lavoura** e das **20h às 4h** na **pecuária**. Não há hora reduzida, e o adicional é de **25%**.
- Cumprida integralmente a jornada no período noturno e **prorrogada**, também é devido o adicional noturno quanto às horas prorrogadas (Súmula 60, II, do TST e art. 73, §5º).

## Intervalos

### Intrajornada (art. 71)
Dentro da mesma jornada, para repouso e alimentação:
- jornada **acima de 6 horas:** no mínimo **1 hora** e, salvo norma coletiva, no máximo **2 horas**;
- jornada **acima de 4 e até 6 horas:** **15 minutos**;
- os intervalos **não são computados** na duração do trabalho (§2º).

**Supressão (art. 71, §4º):** a não concessão ou a concessão parcial gera o pagamento, de natureza **indenizatória**, **apenas do período suprimido**, com acréscimo de **50%**. A regra superou, para contratos regidos pela nova lei, a **Súmula 437 do TST**, que mandava pagar o intervalo integral com natureza salarial.

**Negociação coletiva:** a convenção ou o acordo coletivo pode reduzir o intervalo intrajornada para no mínimo **30 minutos** em jornadas superiores a 6 horas (art. 611-A, III).

**Outros intervalos:** nos serviços permanentes de mecanografia (datilografia, escrituração, cálculo), há intervalo de **10 minutos a cada 90** trabalhados, computado na jornada (art. 72). O antigo intervalo de 15 minutos para a mulher antes das horas extras (art. 384) foi **revogado** pela Reforma.

### Interjornada (art. 66)
Entre duas jornadas, no mínimo **11 horas consecutivas** de descanso. O desrespeito gera o pagamento das horas subtraídas como **extras**, com o adicional (OJ 355 da SDI-1 do TST). No regime de revezamento, as horas trabalhadas em seguida ao repouso semanal de 24 horas, com prejuízo do intervalo de 11 horas, também são extras (Súmula 110).

### Descanso semanal remunerado (DSR)
Repouso de **24 horas consecutivas**, preferencialmente aos **domingos** (art. 7º, XV, da CF; art. 67 da CLT; Lei 605/1949). O trabalho prestado em domingos e feriados, **não compensado**, é pago **em dobro**, sem prejuízo da remuneração do repouso (Súmula 146 do TST).

## Empregados excluídos do controle de jornada (art. 62)

Não têm direito a horas extras, adicional noturno nem intervalos controlados:
1. empregados que exercem **atividade externa incompatível** com a fixação de horário, anotada na CTPS e no registro de empregados;
2. **gerentes** com cargo de gestão (diretores e chefes de departamento ou filial), desde que recebam gratificação de função de pelo menos **40%** do salário efetivo (parágrafo único);
3. empregados em **teletrabalho** que prestam serviço **por produção ou tarefa** (redação da Lei 14.442/2022). O teletrabalhador contratado **por jornada** tem a jornada controlada normalmente.

Se o empregador **puder controlar** a jornada do trabalhador externo (por GPS, rastreador ou aplicativo), a exceção não se aplica, segundo a jurisprudência do TST.

## Negociado sobre o legislado

A Reforma Trabalhista permitiu que convenções e acordos coletivos **prevaleçam sobre a lei** em matérias como pacto quanto à jornada, banco de horas anual, intervalo intrajornada (mínimo de 30 minutos), troca do dia de feriado e prorrogação em ambientes insalubres (art. 611-A). O art. 611-B lista o que **não** pode ser suprimido ou reduzido, mas seu parágrafo único afirma que as regras sobre **duração do trabalho e intervalos não são** consideradas normas de saúde, higiene e segurança do trabalho para esse fim.

O STF, no **Tema 1046**, fixou que são constitucionais os acordos e convenções coletivos que, considerando a adequação setorial negociada, pactuam limitações ou afastamentos de direitos trabalhistas, independentemente de vantagens compensatórias expressas, **desde que respeitados os direitos absolutamente indisponíveis**.

## Esquema de revisão

- Limites: 8h diárias e 44h semanais; turnos ininterruptos, 6h.
- Horas extras: até 2 por dia; adicional mínimo de 50%; divisor 220 para 44h semanais.
- Banco de horas: anual = negociação coletiva; semestral = acordo individual escrito; mensal = acordo individual tácito ou escrito.
- 12x36: acordo individual escrito, convenção ou acordo coletivo.
- Noturno urbano: 22h às 5h, hora de 52'30" e adicional de 20%. Rural: 25%, sem hora reduzida.
- Intrajornada: 1 a 2 horas (acima de 6h); 15 minutos (4 a 6h); supressão paga só o tempo suprimido, de forma indenizatória.
- Interjornada: 11 horas. DSR: 24 horas.
- Horas in itinere: extintas pela Reforma.$$,
$$CF/88, art. 7º: XIII (8h diárias e 44h semanais), XIV (turnos ininterruptos — 6h), XV (repouso semanal), XVI (adicional mínimo de 50%).
CLT:
art. 4º e §2º (tempo à disposição); art. 58, §§1º e 2º (tolerância e horas in itinere); art. 58-A (tempo parcial);
art. 59 e §§ (horas extras e banco de horas); art. 59-A (12x36); art. 59-B (compensação irregular);
arts. 60 e 61 (insalubridade e necessidade imperiosa); art. 62 (excluídos do controle);
arts. 66 e 67 (interjornada e DSR); arts. 71 e 72 (intervalos); art. 73 (trabalho noturno);
art. 74 (controle de ponto); art. 224 (bancários); art. 244, §§2º e 3º (sobreaviso e prontidão);
arts. 611-A e 611-B (negociação coletiva).
Lei 5.889/1973, art. 7º (rural). Lei 605/1949 (DSR). Lei 14.442/2022 (teletrabalho).
TST: Súmulas 60, 110, 146, 172, 291, 338, 423, 428 e 437; OJ 355 da SDI-1.
STF: Tema 1046; ADI 5994.$$,
$$[
 {"pergunta": "Banco de horas pode ser feito por acordo individual?", "resposta": "Sim, desde a Reforma Trabalhista, se a compensação ocorrer em até 6 meses e o acordo for escrito (art. 59, §5º). Para compensação em até 1 ano, continua sendo necessário acordo ou convenção coletiva (art. 59, §2º). Se a compensação for no mesmo mês, basta acordo individual, tácito ou escrito (§6º)."},
 {"pergunta": "Se o empregado tirou só 30 minutos de almoço, quanto recebe?", "resposta": "Pela redação atual do art. 71, §4º, da CLT, recebe apenas os 30 minutos suprimidos, com acréscimo de 50%, e essa verba tem natureza indenizatória, sem reflexos em outras parcelas. Antes da Reforma, a Súmula 437 do TST mandava pagar a hora inteira, com natureza salarial. Se houver norma coletiva válida reduzindo o intervalo para 30 minutos (art. 611-A, III), não há nada a pagar."},
 {"pergunta": "O tempo de transporte fornecido pela empresa conta como hora de trabalho?", "resposta": "Não mais. A Lei 13.467/2017 deu nova redação ao art. 58, §2º, da CLT: o tempo despendido até a efetiva ocupação do posto de trabalho e para o seu retorno, por qualquer meio de transporte, inclusive o fornecido pelo empregador, não será computado na jornada, por não ser tempo à disposição."},
 {"pergunta": "Ficar com o celular da empresa ligado fora do expediente gera sobreaviso?", "resposta": "Não por si só. A Súmula 428 do TST esclarece que o uso de instrumentos telemáticos ou informatizados não caracteriza, isoladamente, o sobreaviso. Ele existe quando o empregado, à distância e submetido a controle patronal, permanece em regime de plantão ou equivalente, aguardando a qualquer momento o chamado para o serviço. Nesse caso, recebe 1/3 do salário-hora pelas horas de sobreaviso."},
 {"pergunta": "Gerente tem direito a horas extras?", "resposta": "Depende. O art. 62, II, da CLT exclui do controle de jornada os gerentes que exercem cargo de gestão, desde que recebam gratificação de função de pelo menos 40% do salário efetivo. Se faltar o poder de gestão real (o gerente só tem o título) ou a gratificação, ele tem direito às horas extras. No caso dos bancários, a regra é específica: o cargo de confiança do art. 224, §2º, cumpre 8 horas, e só o gerente-geral da agência se enquadra no art. 62 (Súmula 287 do TST)."}
]$$::jsonb,
$$**Pegadinha 1:** "A supressão parcial do intervalo intrajornada gera o pagamento do período integral, com natureza salarial." Era a **Súmula 437 do TST**; após a Lei 13.467/2017, paga-se **apenas o período suprimido**, de forma **indenizatória** (art. 71, §4º).

**Pegadinha 2:** banco de horas **semestral = acordo individual escrito**; **anual = negociação coletiva**.

**Pegadinha 3:** "O trabalhador rural tem hora noturna reduzida." **Errado:** a hora reduzida é do **urbano**; o rural tem adicional maior (**25%**) e horário diferente conforme lavoura ou pecuária.

**Pegadinha 4:** "As horas in itinere são devidas quando o local é de difícil acesso." Essa era a regra antiga (Súmula 90 do TST). Hoje, **não são computadas** em nenhuma hipótese (art. 58, §2º).$$)

on conflict (id) do update set
  materia_id = excluded.materia_id,
  titulo = excluded.titulo,
  subtitulo = excluded.subtitulo,
  explicacao_completa = excluded.explicacao_completa,
  base_legal = excluded.base_legal,
  duvidas_frequentes = excluded.duvidas_frequentes,
  dica_prova = excluded.dica_prova;

-- ---------------------------------------------------------------------
-- 5. SEED — 5 matérias novas e 10 assuntos (mesmo conteúdo de 03_novas_materias.sql)
-- ---------------------------------------------------------------------
insert into public.materias (id, nome, eixo, periodo_sugerido, descricao) values
($md$a1000000-0000-4000-8000-000000000007$md$, $md$Direito Administrativo$md$, $md$Direito Público$md$, 6, $md$Regime jurídico-administrativo, princípios, poderes e atos da Administração Pública, com foco na jurisprudência do STF e do STJ e no Exame de Ordem.$md$),
($md$a1000000-0000-4000-8000-000000000008$md$, $md$Processo Penal I$md$, $md$Direito Processual$md$, 6, $md$Sistema acusatório, investigação preliminar, juiz das garantias, acordo de não persecução penal, prisões e medidas cautelares no CPP após o Pacote Anticrime.$md$),
($md$a1000000-0000-4000-8000-000000000009$md$, $md$Direito Empresarial$md$, $md$Direito Privado$md$, 8, $md$Teoria da empresa, empresário, sociedades, estabelecimento empresarial, desconsideração da personalidade jurídica e títulos de crédito.$md$),
($md$a1000000-0000-4000-8000-000000000010$md$, $md$Direito Tributário$md$, $md$Direito Público$md$, 9, $md$Sistema tributário nacional, limitações constitucionais ao poder de tributar, imunidades, obrigação e crédito tributário, decadência e prescrição, com as mudanças da reforma tributária.$md$),
($md$a1000000-0000-4000-8000-000000000011$md$, $md$Ética Profissional e Estatuto da OAB$md$, $md$Formação Profissional$md$, 10, $md$Estatuto da Advocacia (Lei 8.906/1994), Regulamento Geral e Código de Ética e Disciplina: atividade privativa, inscrição, prerrogativas, honorários, infrações e sanções. Matéria de maior peso na 1ª fase do Exame de Ordem.$md$)
on conflict (id) do update set nome = excluded.nome, eixo = excluded.eixo, periodo_sugerido = excluded.periodo_sugerido, descricao = excluded.descricao;

insert into public.assuntos (id, materia_id, titulo, subtitulo, explicacao_completa, base_legal, duvidas_frequentes, dica_prova) values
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

-- ---------------------------------------------------------------------
-- 6. SEED — Direito Penal II (Teoria da Pena) e demais matérias novas
-- ---------------------------------------------------------------------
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

-- ---------------------------------------------------------------------
-- 7. SEED — 1º Período (Lote 1): IED ampliada e Teoria Geral do Estado
-- ---------------------------------------------------------------------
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

-- =====================================================================
-- CRIAR ALUNOS (sem cadastro público)
-- Supabase > Authentication > Users > "Add user" > "Create new user"
-- (marque "Auto Confirm User"). Em Authentication > Providers > Email,
-- desative "Allow new users to sign up" para bloquear cadastros públicos.
-- =====================================================================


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
