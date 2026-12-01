"use client";

import { useState } from "react";
import { Bookmark, BookmarkCheck, Loader2 } from "lucide-react";
import { removerAssuntos, salvarAssuntos } from "@/lib/salvos";

type Props = {
  assuntoId: string;
  inicialSalvo: boolean;
  variante?: "botao" | "icone";
};

export default function SaveButton({ assuntoId, inicialSalvo, variante = "botao" }: Props) {
  const [salvo, setSalvo] = useState(inicialSalvo);
  const [carregando, setCarregando] = useState(false);
  const [erro, setErro] = useState(false);

  async function alternar() {
    const novo = !salvo;
    setSalvo(novo);
    setErro(false);
    setCarregando(true);
    try {
      if (novo) await salvarAssuntos([assuntoId]);
      else await removerAssuntos([assuntoId]);
    } catch {
      setSalvo(!novo);
      setErro(true);
    } finally {
      setCarregando(false);
    }
  }

  const Icone = carregando ? Loader2 : salvo ? BookmarkCheck : Bookmark;
  const rotulo = salvo ? "Salvo em Meus estudos" : "Salvar em Meus estudos";

  if (variante === "icone") {
    return (
      <button
        onClick={alternar}
        disabled={carregando}
        aria-pressed={salvo}
        aria-label={rotulo}
        title={rotulo}
        className={`grid h-9 w-9 place-items-center rounded-lg border transition ${
          salvo ? "border-gold-500 bg-gold-500 text-white" : "border-slate-300 bg-white text-slate-600 hover:border-navy-700"
        }`}
      >
        <Icone className={`h-4 w-4 ${carregando ? "animate-spin" : ""}`} />
      </button>
    );
  }

  return (
    <div className="flex flex-col items-end">
      <button
        onClick={alternar}
        disabled={carregando}
        aria-pressed={salvo}
        className={`inline-flex items-center gap-2 rounded-lg border px-3 py-2 text-sm font-medium transition ${
          salvo
            ? "border-gold-500 bg-gold-500/10 text-gold-600"
            : "border-slate-300 bg-white text-slate-700 hover:border-navy-700"
        }`}
      >
        <Icone className={`h-4 w-4 ${carregando ? "animate-spin" : ""}`} />
        {salvo ? "Salvo" : "Salvar"}
      </button>
      {erro && <span className="mt-1 text-xs text-red-600">Não foi possível salvar. Tente de novo.</span>}
    </div>
  );
}
