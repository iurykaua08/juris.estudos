"use client";

import { useState } from "react";
import Link from "next/link";
import { ArrowLeft, Download, Gavel, Lightbulb, HelpCircle, ChevronDown, BookOpenText, Loader2, Printer } from "lucide-react";
import type { Assunto } from "@/lib/types";
import Markdown from "@/components/Markdown";
import SaveButton from "@/components/SaveButton";

export default function AssuntoView({ assunto, salvo }: { assunto: Assunto; salvo: boolean }) {
  const [gerando, setGerando] = useState(false);
  const m = assunto.materias;
  const duvidas = assunto.duvidas_frequentes ?? [];

  async function baixarPdf() {
    setGerando(true);
    try {
      const { gerarPdfAssunto } = await import("@/lib/pdf");
      gerarPdfAssunto(assunto);
    } finally {
      setGerando(false);
    }
  }

  return (
    <main className="mx-auto max-w-3xl px-4 sm:px-6 py-8">
      <div className="no-print flex items-center justify-between gap-3 mb-6">
        <Link href="/dashboard" className="inline-flex items-center gap-1.5 text-sm text-slate-600 hover:text-navy-900">
          <ArrowLeft className="h-4 w-4" /> Voltar ao painel
        </Link>
        <div className="flex items-start gap-2">
          <SaveButton assuntoId={assunto.id} inicialSalvo={salvo} />
          <button
            onClick={() => window.print()}
            className="hidden sm:inline-flex items-center gap-2 rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-700 hover:border-navy-700"
            title="Imprimir"
          >
            <Printer className="h-4 w-4" />
          </button>
          <button
            onClick={baixarPdf}
            disabled={gerando}
            className="inline-flex items-center gap-2 rounded-lg bg-navy-900 px-4 py-2 text-sm font-medium text-white hover:bg-navy-800 border-b-2 border-gold-500 disabled:opacity-60"
          >
            {gerando ? <Loader2 className="h-4 w-4 animate-spin" /> : <Download className="h-4 w-4" />}
            <span className="hidden sm:inline">Baixar PDF do Assunto</span>
            <span className="sm:hidden">PDF</span>
          </button>
        </div>
      </div>

      <article className="rounded-2xl border border-slate-200 bg-white p-6 sm:p-10 shadow-sm">
        {/* Cabeçalho */}
        <div className="flex flex-wrap items-center gap-2 text-[11px] font-semibold uppercase tracking-wider">
          {m && <span className="text-gold-600">{m.eixo}</span>}
          {m && <span className="text-slate-300">•</span>}
          {m && <span className="text-slate-600">{m.nome}</span>}
          {m && <span className="rounded-full bg-navy-900 px-2 py-0.5 text-white normal-case tracking-normal">{m.periodo_sugerido}º período</span>}
        </div>
        <h1 className="mt-3 font-serif text-3xl sm:text-4xl leading-tight text-navy-900">{assunto.titulo}</h1>
        {assunto.subtitulo && <p className="mt-2 text-lg italic text-slate-500">{assunto.subtitulo}</p>}
        <div className="mt-5 h-px w-20 bg-gold-500" />

        {/* Base legal */}
        {assunto.base_legal && (
          <section className="print-break-avoid mt-8 rounded-xl border border-gold-300 bg-[#faf7ee] p-5 border-l-4 border-l-gold-500">
            <h2 className="flex items-center gap-2 font-serif text-lg text-navy-900">
              <Gavel className="h-5 w-5 text-gold-600" /> Base Legal / Artigos Principais
            </h2>
            <div className="mt-3 space-y-1.5 text-[15px] leading-relaxed text-slate-700">
              {assunto.base_legal
                .split(/\n+/)
                .filter((l) => l.trim())
                .map((l, i) => (
                  <Markdown key={i} texto={l.trim()} />
                ))}
            </div>
          </section>
        )}

        {/* Explicação */}
        <section className="mt-10">
          <h2 className="flex items-center gap-2 font-serif text-2xl text-navy-900">
            <BookOpenText className="h-6 w-6 text-gold-600" /> Explicação Completa
          </h2>
          <div className="mt-4">
            <Markdown texto={assunto.explicacao_completa} />
          </div>
        </section>

        {/* Dica de prova */}
        {assunto.dica_prova && (
          <section className="print-break-avoid mt-10 rounded-xl bg-navy-900 p-5 text-white">
            <h2 className="flex items-center gap-2 font-serif text-lg text-gold-300">
              <Lightbulb className="h-5 w-5" /> Dica de Prova / Pegadinha Comum
            </h2>
            <div className="mt-3 text-[15px] text-slate-100 [&_strong]:text-gold-300">
              <Markdown texto={assunto.dica_prova} claro />
            </div>
          </section>
        )}

        {/* FAQ */}
        {duvidas.length > 0 && (
          <section className="mt-10">
            <h2 className="flex items-center gap-2 font-serif text-2xl text-navy-900">
              <HelpCircle className="h-6 w-6 text-gold-600" /> Possíveis Dúvidas
            </h2>
            <div className="mt-4 divide-y divide-slate-200 rounded-xl border border-slate-200">
              {duvidas.map((d, i) => (
                <details key={i} className="group print-break-avoid" open={i === 0}>
                  <summary className="flex cursor-pointer list-none items-start justify-between gap-4 p-4 font-medium text-navy-900 hover:bg-slate-50 [&::-webkit-details-marker]:hidden">
                    <span>{d.pergunta}</span>
                    <ChevronDown className="no-print h-5 w-5 shrink-0 text-slate-400 transition group-open:rotate-180" />
                  </summary>
                  <div className="px-4 pb-4 text-[15px] leading-relaxed text-slate-700">
                    <Markdown texto={d.resposta} />
                  </div>
                </details>
              ))}
            </div>
          </section>
        )}
      </article>
    </main>
  );
}
