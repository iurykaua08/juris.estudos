"use client";

import { useEffect, useMemo } from "react";
import { Check, X, SlidersHorizontal } from "lucide-react";
import type { Assunto, Materia } from "@/lib/types";

export type Filtros = { materias: string[]; periodos: number[]; eixos: string[] };

type Props = {
  aberto: boolean;
  onFechar: () => void;
  materias: Materia[];
  /** Assuntos da aba atual já filtrados pela busca (base para as contagens). */
  assuntos: Assunto[];
  filtros: Filtros;
  onMudar: (f: Filtros) => void;
  passaFiltros: (a: Assunto, f: Filtros) => boolean;
};

const PERIODOS = Array.from({ length: 10 }, (_, i) => i + 1);

function alternar<T>(lista: T[], valor: T): T[] {
  return lista.includes(valor) ? lista.filter((v) => v !== valor) : [...lista, valor];
}

export default function FiltroPainel({ aberto, onFechar, materias, assuntos, filtros, onMudar, passaFiltros }: Props) {
  // Fecha com Esc e trava o scroll da página enquanto aberto
  useEffect(() => {
    if (!aberto) return;
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && onFechar();
    window.addEventListener("keydown", onKey);
    const overflow = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    return () => {
      window.removeEventListener("keydown", onKey);
      document.body.style.overflow = overflow;
    };
  }, [aberto, onFechar]);

  const eixos = useMemo(() => Array.from(new Set(materias.map((m) => m.eixo))).sort(), [materias]);

  // Contagem de cada opção considerando os OUTROS filtros já escolhidos
  const contar = (f: Filtros) => assuntos.filter((a) => passaFiltros(a, f)).length;
  const contagemMateria = (id: string) => contar({ ...filtros, materias: [id] });
  const contagemPeriodo = (p: number) => contar({ ...filtros, periodos: [p] });
  const contagemEixo = (e: string) => contar({ ...filtros, eixos: [e] });
  const total = contar(filtros);

  const qtd = filtros.materias.length + filtros.periodos.length + filtros.eixos.length;
  const todasMarcadas = materias.length > 0 && filtros.materias.length === materias.length;

  if (!aberto) return null;

  return (
    <div className="fixed inset-0 z-50 flex items-end justify-center sm:items-center" role="dialog" aria-modal="true" aria-label="Filtros">
      <button className="absolute inset-0 bg-navy-950/50" onClick={onFechar} aria-label="Fechar filtros" />

      <div className="relative flex max-h-[88vh] w-full flex-col rounded-t-2xl bg-white shadow-2xl sm:max-w-2xl sm:rounded-2xl">
        {/* Cabeçalho */}
        <div className="flex items-center justify-between border-b border-slate-200 px-5 py-4">
          <h2 className="flex items-center gap-2 font-serif text-xl text-navy-900">
            <SlidersHorizontal className="h-5 w-5 text-gold-600" /> Filtros
          </h2>
          <button onClick={onFechar} className="rounded-lg p-1.5 text-slate-500 hover:bg-slate-100" aria-label="Fechar">
            <X className="h-5 w-5" />
          </button>
        </div>

        <div className="flex-1 space-y-7 overflow-y-auto px-5 py-5">
          {/* Matérias */}
          <section>
            <div className="mb-3 flex items-center justify-between">
              <h3 className="text-sm font-semibold uppercase tracking-wide text-slate-500">
                Matérias <span className="font-normal normal-case text-slate-400">(escolha quantas quiser)</span>
              </h3>
              <button
                onClick={() => onMudar({ ...filtros, materias: todasMarcadas ? [] : materias.map((m) => m.id) })}
                className="text-xs font-medium text-gold-600 hover:underline"
              >
                {todasMarcadas ? "Desmarcar todas" : "Marcar todas"}
              </button>
            </div>
            <ul className="grid grid-cols-[minmax(0,1fr)] gap-2 sm:grid-cols-2">
              {materias.map((m) => {
                const marcado = filtros.materias.includes(m.id);
                const n = contagemMateria(m.id);
                return (
                  <li key={m.id} className="min-w-0">
                    <button
                      onClick={() => onMudar({ ...filtros, materias: alternar(filtros.materias, m.id) })}
                      aria-pressed={marcado}
                      className={`flex w-full items-center gap-3 rounded-lg border px-3 py-2.5 text-left transition ${
                        marcado ? "border-navy-900 bg-navy-900/5" : "border-slate-200 hover:border-slate-400"
                      } ${n === 0 && !marcado ? "opacity-50" : ""}`}
                    >
                      <span
                        className={`grid h-5 w-5 shrink-0 place-items-center rounded border ${
                          marcado ? "border-navy-900 bg-navy-900 text-white" : "border-slate-300 bg-white"
                        }`}
                      >
                        {marcado && <Check className="h-3.5 w-3.5" />}
                      </span>
                      <span className="min-w-0 flex-1">
                        <span className="block truncate text-sm font-medium text-navy-900">{m.nome}</span>
                        <span className="block text-xs text-slate-500">{m.periodo_sugerido}º período · {m.eixo}</span>
                      </span>
                      <span className="text-xs tabular-nums text-slate-400">{n}</span>
                    </button>
                  </li>
                );
              })}
            </ul>
          </section>

          {/* Períodos */}
          <section>
            <h3 className="mb-3 text-sm font-semibold uppercase tracking-wide text-slate-500">Períodos</h3>
            <div className="grid grid-cols-5 gap-2">
              {PERIODOS.map((p) => {
                const marcado = filtros.periodos.includes(p);
                const n = contagemPeriodo(p);
                return (
                  <button
                    key={p}
                    onClick={() => onMudar({ ...filtros, periodos: alternar(filtros.periodos, p) })}
                    aria-pressed={marcado}
                    className={`rounded-lg border py-2 text-sm font-medium transition ${
                      marcado
                        ? "border-navy-900 bg-navy-900 text-white"
                        : n === 0
                          ? "border-slate-200 text-slate-300"
                          : "border-slate-300 text-slate-700 hover:border-navy-700"
                    }`}
                  >
                    {p}º
                  </button>
                );
              })}
            </div>
          </section>

          {/* Ramos */}
          <section>
            <h3 className="mb-3 text-sm font-semibold uppercase tracking-wide text-slate-500">Ramo do Direito</h3>
            <div className="flex flex-wrap gap-2">
              {eixos.map((e) => {
                const marcado = filtros.eixos.includes(e);
                const n = contagemEixo(e);
                return (
                  <button
                    key={e}
                    onClick={() => onMudar({ ...filtros, eixos: alternar(filtros.eixos, e) })}
                    aria-pressed={marcado}
                    className={`inline-flex items-center gap-1.5 rounded-full border px-3 py-1.5 text-sm transition ${
                      marcado ? "border-navy-900 bg-navy-900 text-white" : "border-slate-300 text-slate-700 hover:border-navy-700"
                    } ${n === 0 && !marcado ? "opacity-50" : ""}`}
                  >
                    {marcado && <Check className="h-3.5 w-3.5" />}
                    {e}
                    <span className={marcado ? "text-gold-300" : "text-slate-400"}>{n}</span>
                  </button>
                );
              })}
            </div>
          </section>
        </div>

        {/* Rodapé */}
        <div className="flex items-center gap-3 border-t border-slate-200 px-5 py-4">
          <button
            onClick={() => onMudar({ materias: [], periodos: [], eixos: [] })}
            disabled={qtd === 0}
            className="rounded-lg px-4 py-2.5 text-sm font-medium text-slate-600 hover:bg-slate-100 disabled:opacity-40"
          >
            Limpar tudo
          </button>
          <button
            onClick={onFechar}
            className="flex-1 rounded-lg border-b-2 border-gold-500 bg-navy-900 px-4 py-2.5 text-sm font-medium text-white hover:bg-navy-800"
          >
            Ver {total} {total === 1 ? "assunto" : "assuntos"}
          </button>
        </div>
      </div>
    </div>
  );
}
