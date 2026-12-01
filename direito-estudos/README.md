# Juris Estudos

Web app de estudos para a graduação em Direito: Next.js 15 (App Router) + TypeScript + Tailwind CSS v4 + Supabase (Auth + Postgres) + jsPDF.

## 1. Comandos de terminal

**Opção A: usar este projeto pronto (recomendado)**

```bash
cd direito-estudos
npm install
cp .env.local.example .env.local   # preencha URL e ANON KEY
npm run dev                        # http://localhost:3000
```

**Opção B: recriar do zero e copiar a pasta `src/` e os arquivos de configuração**

```bash
npx create-next-app@15 direito-estudos --ts --tailwind --app --src-dir --eslint --import-alias "@/*" --use-npm
cd direito-estudos
npm install @supabase/supabase-js @supabase/ssr jspdf lucide-react
```

## 2. Supabase

1. Crie um projeto em supabase.com.
2. Abra **SQL Editor**, cole todo o conteúdo de `supabase/schema.sql` e clique em **Run**. Isso cria as tabelas, o RLS, a tabela de assuntos salvos ("Meus estudos") e o seed (6 matérias e 12 assuntos). O script pode ser executado de novo sem duplicar dados.
   - Se você já tinha rodado uma versão anterior do `schema.sql`, basta rodar `supabase/02_assuntos_salvos.sql` para ativar "Meus estudos".
3. **Authentication > Providers > Email:** desative *Allow new users to sign up* (o acesso é só para alunos cadastrados).
4. **Authentication > Users > Add user > Create new user:** crie os alunos com e-mail e senha e marque *Auto Confirm User*.
5. **Project Settings > API:** copie a *Project URL* e a *anon public key* para o `.env.local`.

## 3. Deploy na Vercel

1. Suba o projeto para um repositório no GitHub.
2. Na Vercel: **Add New > Project**, importe o repositório.
3. Em **Environment Variables**, adicione `NEXT_PUBLIC_SUPABASE_URL` e `NEXT_PUBLIC_SUPABASE_ANON_KEY`.
4. Clique em **Deploy**.
5. No Supabase, em **Authentication > URL Configuration**, coloque a URL da Vercel em *Site URL*.

## Estrutura

```
supabase/schema.sql                  Tabelas + RLS + seed
src/middleware.ts                    Proteção de rotas (sem login → /login)
src/lib/supabase/{client,server,middleware}.ts
src/lib/markdown.ts                  Parser de Markdown (tela e PDF)
src/lib/pdf.ts                       Geração do PDF com jsPDF
src/app/login/page.tsx               Tela de login
src/app/dashboard/                   Painel: busca, abas Todos/Meus estudos, filtro múltiplo
src/lib/salvos.ts                    Salvar/remover assuntos (tabela assuntos_salvos)
src/app/assunto/[id]/                Página de estudo + botão de PDF
src/components/                      Header, Sair, renderizador de Markdown
```

## Como adicionar conteúdo

Insira linhas nas tabelas pelo **Table Editor** do Supabase. O campo `explicacao_completa` aceita Markdown simples: `## título`, `### subtítulo`, listas com `-` ou `1.`, citações com `>` e **negrito** com `**texto**`. O campo `duvidas_frequentes` é um array JSON: `[{"pergunta": "...", "resposta": "..."}]`.

## Usando o painel

- **Busca:** digite qualquer termo (título, conteúdo ou artigo). No computador, a tecla `/` leva direto à busca.
- **Filtro múltiplo:** toque nas matérias logo abaixo da busca para combinar várias, ou abra **Filtros** para escolher matérias, períodos e ramos ao mesmo tempo. Cada opção mostra quantos assuntos ela retorna.
- **Meus estudos:** toque no marcador de um card (ou em **Salvar** na página do assunto). Os salvos ficam na aba **Meus estudos**, vinculados à conta do aluno, em qualquer aparelho.
- **Salvar vários:** com uma busca ou filtro ativo, o botão **Salvar todos** guarda de uma vez todos os assuntos encontrados.
