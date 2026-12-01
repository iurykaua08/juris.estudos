import { Fragment } from "react";
import { parseMarkdown, trechos } from "@/lib/markdown";

function Inline({ texto }: { texto: string }) {
  return (
    <>
      {trechos(texto).map((s, i) =>
        s.b ? <strong key={i} className="font-semibold">{s.t}</strong> : s.i ? <em key={i}>{s.t}</em> : <Fragment key={i}>{s.t}</Fragment>
      )}
    </>
  );
}

export default function Markdown({ texto, claro = false }: { texto: string; claro?: boolean }) {
  const blocos = parseMarkdown(texto);
  const corTitulo = claro ? "text-gold-300" : "text-navy-900";
  return (
    <div className="space-y-3 leading-relaxed">
      {blocos.map((b, i) => {
        switch (b.tipo) {
          case "h2":
            return <h3 key={i} className={`pt-3 font-serif text-xl ${corTitulo}`}><Inline texto={b.texto} /></h3>;
          case "h3":
            return <h4 key={i} className={`pt-1 font-semibold ${corTitulo}`}><Inline texto={b.texto} /></h4>;
          case "quote":
            return (
              <blockquote key={i} className="border-l-2 border-gold-400 pl-4 italic text-slate-600">
                <Inline texto={b.texto} />
              </blockquote>
            );
          case "ul":
            return (
              <ul key={i} className={`list-disc space-y-1.5 marker:text-gold-500 ${b.aninhada ? "-mt-1 pl-11" : "pl-5"}`}>
                {b.itens.map((it, j) => <li key={j}><Inline texto={it} /></li>)}
              </ul>
            );
          case "ol":
            return (
              <ol key={i} start={b.inicio} className={`list-decimal space-y-1.5 marker:text-gold-600 marker:font-semibold ${b.aninhada ? "-mt-1 pl-11" : "pl-5"}`}>
                {b.itens.map((it, j) => <li key={j}><Inline texto={it} /></li>)}
              </ol>
            );
          default:
            return <p key={i}><Inline texto={b.texto} /></p>;
        }
      })}
    </div>
  );
}
