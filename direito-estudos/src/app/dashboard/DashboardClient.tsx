"use client";

import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import Link from "next/link";
import { useSearchParams } from "next/navigation";
import {
  Search, X, BookOpen, SlidersHorizontal, ChevronRight, Bookmark, BookmarkCheck,
  BookmarkPlus, LayoutGrid, Loader2, Check,
} from "lucide-react";
import type { Assunto, Materia } from "@/lib/types";
import { normalizar, textoPlano } from "@/lib/markdown";
import { removerAssuntos, salvarAssuntos } from "@/lib/salvos";
import FiltroPainel, { type Filtros } from "./FiltroPainel";

type Props = {
  materias: Materia[];
  assuntos: Assunto[];
  salvosIniciais: { id: string; em: string }[];
};

const FILTROS_VAZIOS: Filtros = { materias: [], periodos: [], eixos: [] };
const CHAVE_FILTROS = "juris-estudos:filtros";

function resumo(texto: string, max = 140) {
  const limpo = textoPlano(texto)
    .replace(/^#+\s.*$/gm, "")
    .replace(/^\s*([-*>]|\d+[.)])\s+/gm, "")
    .replace(/\s+/g, " ")
    .trim();
  return limpo.length > max ? limpo.slice(0, max).replace(/\s+\S*$/, "") + "…" : limpo;
}

function alternar<T>(lista: T[], valor: T): T[] {
  return lista.includes(valor) ? lista.filter((v) => v !== valor) : [...lista, valor];
}

export default function DashboardClient({ materias, assuntos, salvosIniciais }: Props) {
  const searchParams = useSearchParams();
  const aba = searchParams.get("aba") === "salvos" ? "salvos" : "todos";

  const [busca, setBusca] = useState("");
  const [filtros, setFiltros] = useState<Filtros>(FILTROS_VAZIOS);
  const [painelAberto, setPainelAberto] = useState(false);
  const [salvos, setSalvos] = useState<Map<string, string>>(
    () => new Map(salvosIniciais.map((s) => [s.id, s.em]))
  );
  const [pendentes, setPendentes] = useState<Set<string>>(new Set());
  const [aviso, setAviso] = useState<{ tipo: "ok" | "erro"; texto: string } | null>(null);
  const buscaRef = useRef<HTMLInputElement>(null);

  // Restaura os filtros usados na última visita (só neste navegador)
  useEffect(() => {
    try {
      const salvo = localStorage.getItem(CHAVE_FILTROS);
      if (salvo) setFiltros({ ...FILTROS_VAZIOS, ...JSON.parse(salvo) });
    } catch { /* armazenamento indisponível */ }
  }, []);
  useEffect(() => {
    try { localStorage.setItem(CHAVE_FILTROS, JSON.stringify(filtros)); } catch { /* ignora */ }
  }, [filtros]);

  // Atalho: tecla "/" foca a busca
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      const alvo = e.target as HTMLElement;
      if (e.key === "/" && !["INPUT", "TEXTAREA", "SELECT"].includes(alvo.tagName)) {
        e.preventDefault();
        buscaRef.current?.focus();
      }
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, []);

  useEffect(() => {
    if (!aviso) return;
    const t = setTimeout(() => setAviso(null), 3000);
    return () => clearTimeout(t);
  }, [aviso]);

  const mudarAba = (nova: "todos" | "salvos") => {
    window.history.replaceState(null, "", nova === "salvos" ? "/dashboard?aba=salvos" : "/dashboard");
  };

  // Índice de busca pré-normalizado
  const indice = useMemo(
    () =>
      assuntos.map((a) => ({
        a,
        texto: normalizar(
          [a.titulo, a.subtitulo, a.explicacao_completa, a.base_legal, a.dica_prova, a.materias?.nome].join(" ")
        ),
      })),
    [assuntos]
  );

  const termos = useMemo(() => normalizar(busca).split(/\s+/).filter(Boolean), [busca]);

  const passaFiltros = useCallback(
    (a: Assunto, f: Filtros) =>
      (!f.materias.length || f.materias.includes(a.materia_id)) &&
      (!f.periodos.length || f.periodos.includes(a.materias?.periodo_sugerido ?? -1)) &&
      (!f.eixos.length || f.eixos.includes(a.materias?.eixo ?? "")),
    []
  );

  // Base de cada aba (antes dos filtros)
  const base = useMemo(
    () => (aba === "salvos" ? indice.filter(({ a }) => salvos.has(a.id)) : indice),
    [indice, aba, salvos]
  );

  // Base + busca (usada também para as contagens do painel de filtros)
  const baseBusca = useMemo(
    () => base.filter(({ texto }) => termos.every((t) => texto.includes(t))).map(({ a }) => a),
    [base, termos]
  );

  const resultados = useMemo(() => {
    const lista = baseBusca.filter((a) => passaFiltros(a, filtros));
    if (aba === "salvos") {
      return lista.sort((x, y) => (salvos.get(y.id) ?? "").localeCompare(salvos.get(x.id) ?? ""));
    }
    return lista.sort(
      (x, y) =>
        (x.materias?.periodo_sugerido ?? 0) - (y.materias?.periodo_sugerido ?? 0) ||
        (x.materias?.nome ?? "").localeCompare(y.materias?.nome ?? "", "pt-BR") ||
        x.titulo.localeCompare(y.titulo, "pt-BR")
    );
  }, [baseBusca, filtros, passaFiltros, aba, salvos]);

  const totalFiltros = filtros.materias.length + filtros.periodos.length + filtros.eixos.length;
  const temFiltro = totalFiltros > 0 || termos.length > 0;
  const naoSalvosNosResultados = resultados.filter((a) => !salvos.has(a.id)).map((a) => a.id);

  const materiaPorId = useMemo(() => new Map(materias.map((m) => [m.id, m])), [materias]);

  const limparTudo = () => { setBusca(""); setFiltros(FILTROS_VAZIOS); };

  // ----- Salvar / remover (atualização otimista) -----
  async function alternarSalvo(id: string) {
    const estavaSalvo = salvos.has(id);
    setPendentes((p) => new Set(p).add(id));
    setSalvos((s) => {
      const n = new Map(s);
      if (estavaSalvo) n.delete(id); else n.set(id, new Date().toISOString());
      return n;
    });
    try {
      if (estavaSalvo) await removerAssuntos([id]); else await salvarAssuntos([id]);
    } catch {
      setSalvos((s) => {
        const n = new Map(s);
        if (estavaSalvo) n.set(id, salvos.get(id) ?? new Date().toISOString()); else n.delete(id);
        return n;
      });
      setAviso({ tipo: "erro", texto: "Não foi possível atualizar. Verifique sua conexão." });
    } finally {
      setPendentes((p) => { const n = new Set(p); n.delete(id); return n; });
    }
  }

  async function salvarTodos() {
    const ids = naoSalvosNosResultados;
    if (!ids.length) return;
    const agora = new Date().toISOString();
    setPendentes((p) => new Set([...p, ...ids]));
    setSalvos((s) => { const n = new Map(s); ids.forEach((id) => n.set(id, agora)); return n; });
    try {
      await salvarAssuntos(ids);
      setAviso({ tipo: "ok", texto: `${ids.length} ${ids.length === 1 ? "assunto salvo" : "assuntos salvos"} em Meus estudos.` });
    } catch {
      setSalvos((s) => { const n = new Map(s); ids.forEach((id) => n.delete(id)); return n; });
      setAviso({ tipo: "erro", texto: "Não foi possível salvar os assuntos." });
    } finally {
      setPendentes((p) => { const n = new Set(p); ids.forEach((id) => n.delete(id)); return n; });
    }
  }

  // Chips rápidos de matéria: só as que têm assuntos na aba atual
  const materiasDaAba = useMemo(() => {
    const ids = new Set(base.map(({ a }) => a.materia_id));
    return materias.filter((m) => ids.has(m.id));
  }, [base, materias]);

  return (
    <div>
      {/* Título + abas */}
      <div className="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <h1 className="font-serif text-3xl text-navy-900">
            {aba === "salvos" ? "Meus estudos" : "Assuntos"}
          </h1>
          <p className="mt-1 text-sm text-slate-500">
            {aba === "salvos"
              ? "Os assuntos que você salvou, do mais recente para o mais antigo."
              : `${assuntos.length} assuntos em ${materias.length} matérias.`}
          </p>
        </div>
        <div role="tablist" className="inline-flex self-start rounded-xl border border-slate-200 bg-white p-1 shadow-sm">
          <button
            role="tab"
            aria-selected={aba === "todos"}
            onClick={() => mudarAba("todos")}
            className={`inline-flex items-center gap-2 rounded-lg px-4 py-2 text-sm font-medium transition ${
              aba === "todos" ? "bg-navy-900 text-white" : "text-slate-600 hover:bg-slate-50"
            }`}
          >
            <LayoutGrid className="h-4 w-4" /> Todos
          </button>
          <button
            role="tab"
            aria-selected={aba === "salvos"}
            onClick={() => mudarAba("salvos")}
            className={`inline-flex items-center gap-2 rounded-lg px-4 py-2 text-sm font-medium transition ${
              aba === "salvos" ? "bg-navy-900 text-white" : "text-slate-600 hover:bg-slate-50"
            }`}
          >
            <Bookmark className="h-4 w-4" /> Meus estudos
            <span className={`rounded-full px-1.5 text-xs ${aba === "salvos" ? "bg-gold-500 text-white" : "bg-slate-100 text-slate-600"}`}>
              {salvos.size}
            </span>
          </button>
        </div>
      </div>

      {/* Busca + botão de filtros */}
      <div className="sticky top-16 z-20 -mx-4 mt-5 bg-paper/95 px-4 py-3 backdrop-blur sm:-mx-6 sm:px-6">
        <div className="flex gap-2">
          <div className="relative flex-1">
            <Search className="pointer-events-none absolute left-4 top-1/2 h-5 w-5 -translate-y-1/2 text-slate-400" />
            <input
              ref={buscaRef}
              value={busca}
              onChange={(e) => setBusca(e.target.value)}
              type="search"
              placeholder="Pesquisar assunto, conteúdo ou artigo (ex.: art. 319)"
              className="w-full rounded-xl border border-slate-300 bg-white py-3 pl-12 pr-16 text-[15px] shadow-sm outline-none focus:border-navy-700 focus:ring-2 focus:ring-gold-400/40 [&::-webkit-search-cancel-button]:hidden"
            />
            {busca ? (
              <button onClick={() => setBusca("")} className="absolute right-3 top-1/2 -translate-y-1/2 rounded p-1 text-slate-400 hover:text-slate-600" aria-label="Limpar busca">
                <X className="h-5 w-5" />
              </button>
            ) : (
              <kbd className="absolute right-3 top-1/2 hidden -translate-y-1/2 rounded border border-slate-200 bg-slate-50 px-1.5 text-xs text-slate-400 sm:block">/</kbd>
            )}
          </div>
          <button
            onClick={() => setPainelAberto(true)}
            className={`relative inline-flex items-center gap-2 rounded-xl border px-4 text-sm font-medium shadow-sm transition ${
              totalFiltros ? "border-navy-900 bg-navy-900 text-white" : "border-slate-300 bg-white text-slate-700 hover:border-navy-700"
            }`}
            aria-label="Abrir filtros"
          >
            <SlidersHorizontal className="h-4 w-4" />
            <span className="hidden sm:inline">Filtros</span>
            {totalFiltros > 0 && (
              <span className="grid h-5 min-w-5 place-items-center rounded-full bg-gold-500 px-1 text-xs text-white">{totalFiltros}</span>
            )}
          </button>
        </div>

        {/* Seleção rápida de matérias (múltipla) */}
        {materiasDaAba.length > 1 && (
          <div className="mt-3 flex gap-2 overflow-x-auto pb-1 [scrollbar-width:none]">
            {materiasDaAba.map((m) => {
              const ativo = filtros.materias.includes(m.id);
              return (
                <button
                  key={m.id}
                  onClick={() => setFiltros((f) => ({ ...f, materias: alternar(f.materias, m.id) }))}
                  aria-pressed={ativo}
                  className={`inline-flex shrink-0 items-center gap-1.5 rounded-full border px-3 py-1.5 text-xs font-medium transition ${
                    ativo ? "border-navy-900 bg-navy-900 text-white" : "border-slate-300 bg-white text-slate-600 hover:border-navy-700"
                  }`}
                >
                  {ativo && <Check className="h-3.5 w-3.5" />}
                  {m.nome}
                  <span className={ativo ? "text-gold-300" : "text-slate-400"}>{m.periodo_sugerido}º</span>
                </button>
              );
            })}
          </div>
        )}
      </div>

      {/* Filtros ativos */}
      {totalFiltros > 0 && (
        <div className="mt-2 flex flex-wrap items-center gap-2">
          <span className="text-xs font-medium uppercase tracking-wide text-slate-400">Filtrando por:</span>
          {filtros.materias.map((id) => (
            <ChipAtivo key={id} texto={materiaPorId.get(id)?.nome ?? "Matéria"} onRemover={() => setFiltros((f) => ({ ...f, materias: f.materias.filter((v) => v !== id) }))} />
          ))}
          {filtros.periodos.map((p) => (
            <ChipAtivo key={p} texto={`${p}º período`} onRemover={() => setFiltros((f) => ({ ...f, periodos: f.periodos.filter((v) => v !== p) }))} />
          ))}
          {filtros.eixos.map((e) => (
            <ChipAtivo key={e} texto={e} onRemover={() => setFiltros((f) => ({ ...f, eixos: f.eixos.filter((v) => v !== e) }))} />
          ))}
          <button onClick={() => setFiltros(FILTROS_VAZIOS)} className="text-xs font-medium text-gold-600 hover:underline">
            Limpar filtros
          </button>
        </div>
      )}

      {/* Barra de resultados */}
      <div className="mt-5 mb-3 flex flex-wrap items-center justify-between gap-3">
        <p className="text-sm text-slate-500">
          {resultados.length} {resultados.length === 1 ? "assunto" : "assuntos"}
          {temFiltro ? " encontrados" : ""}
        </p>
        {aba === "todos" && temFiltro && naoSalvosNosResultados.length > 0 && (
          <button
            onClick={salvarTodos}
            className="inline-flex items-center gap-2 rounded-lg border border-gold-500 bg-white px-3 py-1.5 text-sm font-medium text-gold-600 hover:bg-gold-500/10"
          >
            <BookmarkPlus className="h-4 w-4" />
            Salvar {naoSalvosNosResultados.length === resultados.length ? "todos" : `os ${naoSalvosNosResultados.length} não salvos`}
          </button>
        )}
      </div>

      {/* Lista */}
      {resultados.length === 0 ? (
        aba === "salvos" && salvos.size === 0 ? (
          <div className="rounded-xl border border-dashed border-slate-300 bg-white p-10 text-center">
            <Bookmark className="mx-auto h-8 w-8 text-gold-500" />
            <p className="mt-3 font-medium text-navy-900">Você ainda não salvou nenhum assunto</p>
            <p className="mt-1 text-sm text-slate-500">
              Toque no marcador <Bookmark className="inline h-4 w-4 align-text-bottom" /> de um assunto para guardá-lo aqui.
            </p>
            <button onClick={() => mudarAba("todos")} className="mt-4 inline-flex items-center gap-1 rounded-lg bg-navy-900 px-4 py-2 text-sm font-medium text-white hover:bg-navy-800">
              Ver todos os assuntos <ChevronRight className="h-4 w-4" />
            </button>
          </div>
        ) : (
          <div className="rounded-xl border border-dashed border-slate-300 bg-white p-10 text-center">
            <BookOpen className="mx-auto h-8 w-8 text-slate-300" />
            <p className="mt-3 text-slate-600">Nenhum assunto corresponde à sua busca.</p>
            <button onClick={limparTudo} className="mt-2 text-sm font-medium text-gold-600 hover:underline">Limpar busca e filtros</button>
          </div>
        )
      ) : (
        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {resultados.map((a) => {
            const salvo = salvos.has(a.id);
            const pendente = pendentes.has(a.id);
            const Icone = pendente ? Loader2 : salvo ? BookmarkCheck : Bookmark;
            return (
              <article
                key={a.id}
                className="group relative flex flex-col rounded-xl border border-slate-200 bg-white p-5 shadow-sm transition hover:border-gold-400 hover:shadow-md"
              >
                <div className="flex items-start justify-between gap-3 pr-10">
                  <span className="text-[11px] font-semibold uppercase tracking-wider text-gold-600">
                    {a.materias?.nome}
                  </span>
                </div>
                <button
                  onClick={() => alternarSalvo(a.id)}
                  disabled={pendente}
                  aria-pressed={salvo}
                  aria-label={salvo ? "Remover de Meus estudos" : "Salvar em Meus estudos"}
                  title={salvo ? "Remover de Meus estudos" : "Salvar em Meus estudos"}
                  className={`absolute right-3 top-3 z-10 grid h-9 w-9 place-items-center rounded-lg border transition ${
                    salvo ? "border-gold-500 bg-gold-500 text-white" : "border-slate-200 bg-white text-slate-500 hover:border-navy-700 hover:text-navy-900"
                  }`}
                >
                  <Icone className={`h-4 w-4 ${pendente ? "animate-spin" : ""}`} />
                </button>

                <h2 className="mt-2 font-serif text-lg leading-snug text-navy-900">
                  <Link href={`/assunto/${a.id}`} className="after:absolute after:inset-0 after:rounded-xl focus:outline-none">
                    {a.titulo}
                  </Link>
                </h2>
                {a.subtitulo && <p className="mt-1 line-clamp-2 text-xs text-slate-500">{a.subtitulo}</p>}
                <p className="mt-3 flex-1 text-sm leading-relaxed text-slate-600">{resumo(a.explicacao_completa)}</p>
                <div className="mt-4 flex items-center justify-between">
                  <span className="rounded-full bg-navy-900/5 px-2 py-0.5 text-[11px] font-medium text-navy-800">
                    {a.materias?.periodo_sugerido}º período · {a.materias?.eixo}
                  </span>
                  <span className="inline-flex items-center gap-1 text-sm font-medium text-navy-800">
                    Estudar <ChevronRight className="h-4 w-4 transition group-hover:translate-x-0.5" />
                  </span>
                </div>
              </article>
            );
          })}
        </div>
      )}

      <FiltroPainel
        aberto={painelAberto}
        onFechar={() => setPainelAberto(false)}
        materias={materias}
        assuntos={baseBusca}
        filtros={filtros}
        onMudar={setFiltros}
        passaFiltros={passaFiltros}
      />

      {aviso && (
        <div
          role="status"
          className={`fixed bottom-5 left-1/2 z-50 -translate-x-1/2 rounded-lg px-4 py-2.5 text-sm font-medium shadow-lg ${
            aviso.tipo === "ok" ? "bg-navy-900 text-white" : "bg-red-600 text-white"
          }`}
        >
          {aviso.texto}
        </div>
      )}
    </div>
  );
}

function ChipAtivo({ texto, onRemover }: { texto: string; onRemover: () => void }) {
  return (
    <span className="inline-flex items-center gap-1 rounded-full bg-gold-500/15 py-1 pl-3 pr-1.5 text-xs font-medium text-navy-900">
      {texto}
      <button onClick={onRemover} className="rounded-full p-0.5 hover:bg-gold-500/30" aria-label={`Remover filtro ${texto}`}>
        <X className="h-3.5 w-3.5" />
      </button>
    </span>
  );
}
