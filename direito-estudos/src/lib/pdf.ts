import { jsPDF } from "jspdf";
import type { Assunto } from "./types";
import { parseMarkdown, textoPlano } from "./markdown";

const NAVY: [number, number, number] = [15, 30, 56];
const GOLD: [number, number, number] = [176, 141, 62];
const TEXT: [number, number, number] = [33, 37, 41];
const MUTED: [number, number, number] = [100, 110, 125];

/** Monta o documento e devolve o jsPDF + nome do arquivo (útil para testes). */
export function montarPdfAssunto(assunto: Assunto): { doc: jsPDF; nomeArquivo: string } {
  const doc = new jsPDF({ unit: "mm", format: "a4" });
  const W = doc.internal.pageSize.getWidth();
  const H = doc.internal.pageSize.getHeight();
  const M = 20; // margem
  const largura = W - M * 2;
  let y = 0;

  const materia = assunto.materias;

  const cabecalhoPagina = () => {
    doc.setFillColor(...NAVY);
    doc.rect(0, 0, W, 14, "F");
    doc.setFillColor(...GOLD);
    doc.rect(0, 14, W, 0.8, "F");
    doc.setFont("times", "bold");
    doc.setFontSize(10);
    doc.setTextColor(255, 255, 255);
    doc.text("JURIS ESTUDOS", M, 9);
    doc.setFont("times", "normal");
    doc.setFontSize(9);
    const dir = materia ? `${materia.nome} · ${materia.periodo_sugerido}º período` : "";
    doc.text(dir, W - M, 9, { align: "right" });
    y = 26;
  };

  const novaPaginaSePreciso = (altura: number) => {
    if (y + altura > H - 20) {
      doc.addPage();
      cabecalhoPagina();
    }
  };

  const paragrafo = (
    texto: string,
    opts: { size?: number; style?: "normal" | "bold" | "italic"; color?: [number, number, number]; indent?: number; gap?: number; lh?: number; marcador?: string; recuoMarcador?: number } = {}
  ) => {
    const size = opts.size ?? 11;
    const indent = opts.indent ?? 0;
    const lh = opts.lh ?? size * 0.48;
    doc.setFont("times", opts.style ?? "normal");
    doc.setFontSize(size);
    doc.setTextColor(...(opts.color ?? TEXT));
    const linhas: string[] = doc.splitTextToSize(textoPlano(texto), largura - indent);
    linhas.forEach((l, i) => {
      novaPaginaSePreciso(lh);
      if (i === 0 && opts.marcador) {
        doc.setTextColor(...GOLD);
        doc.text(opts.marcador, M + (opts.recuoMarcador ?? 3), y);
        doc.setTextColor(...(opts.color ?? TEXT));
      }
      doc.text(l, M + indent, y);
      y += lh;
    });
    y += opts.gap ?? 2.5;
  };

  const tituloSecao = (texto: string) => {
    novaPaginaSePreciso(16);
    y += 3;
    doc.setFont("times", "bold");
    doc.setFontSize(13);
    doc.setTextColor(...NAVY);
    doc.text(texto.toUpperCase(), M, y);
    y += 2;
    doc.setDrawColor(...GOLD);
    doc.setLineWidth(0.5);
    doc.line(M, y, M + 30, y);
    y += 6;
  };

  const caixa = (titulo: string, texto: string, fundo: [number, number, number]) => {
    doc.setFont("times", "normal");
    doc.setFontSize(10.5);
    const linhas: string[] = doc.splitTextToSize(textoPlano(texto), largura - 10);
    const lh = 5;
    const altura = 12 + linhas.length * lh;
    if (altura < H - 50) novaPaginaSePreciso(altura + 4);
    const topo = y;
    doc.setFillColor(...fundo);
    doc.setDrawColor(...GOLD);
    doc.setLineWidth(0.4);
    doc.rect(M, topo, largura, Math.min(altura, H - 20 - topo), "FD");
    doc.setFillColor(...GOLD);
    doc.rect(M, topo, 1.5, Math.min(altura, H - 20 - topo), "F");
    y = topo + 7;
    doc.setFont("times", "bold");
    doc.setFontSize(11);
    doc.setTextColor(...NAVY);
    doc.text(titulo, M + 5, y);
    y += 6;
    doc.setFont("times", "normal");
    doc.setFontSize(10.5);
    doc.setTextColor(...TEXT);
    for (const l of linhas) {
      if (y + lh > H - 20) {
        doc.addPage();
        cabecalhoPagina();
      }
      doc.text(l, M + 5, y);
      y += lh;
    }
    y += 6;
  };

  // ---------- Página 1 ----------
  cabecalhoPagina();
  if (materia) {
    paragrafo(`${materia.eixo.toUpperCase()}  ·  ${materia.nome}  ·  ${materia.periodo_sugerido}º PERÍODO`, {
      size: 9, color: GOLD, style: "bold", gap: 3,
    });
  }
  paragrafo(assunto.titulo, { size: 20, style: "bold", color: NAVY, lh: 8.5, gap: 1 });
  if (assunto.subtitulo) paragrafo(assunto.subtitulo, { size: 12, style: "italic", color: MUTED, gap: 4 });

  if (assunto.base_legal) caixa("Base Legal / Artigos Principais", assunto.base_legal, [248, 245, 236]);

  tituloSecao("Explicação Completa");
  for (const b of parseMarkdown(assunto.explicacao_completa)) {
    if (b.tipo === "h2") {
      y += 2;
      paragrafo(b.texto, { size: 13, style: "bold", color: NAVY, gap: 1.5 });
    } else if (b.tipo === "h3") {
      y += 1;
      paragrafo(b.texto, { size: 11.5, style: "bold", color: NAVY, gap: 1 });
    } else if (b.tipo === "p") {
      paragrafo(b.texto);
    } else if (b.tipo === "quote") {
      paragrafo(b.texto, { style: "italic", color: MUTED, indent: 6 });
    } else if (b.tipo === "ul" || b.tipo === "ol") {
      b.itens.forEach((item, i) => {
        const marcador = b.tipo === "ol" ? `${b.inicio + i}.` : b.aninhada ? "–" : "•";
        const extra = b.aninhada ? 8 : 0;
        paragrafo(item, { indent: 9 + extra, gap: 0.8, marcador, recuoMarcador: 3 + extra });
      });
      y += 1.5;
    }
  }

  if (assunto.dica_prova) {
    y += 2;
    caixa("Dica de Prova / Pegadinha Comum", assunto.dica_prova, [252, 247, 230]);
  }

  const duvidas = assunto.duvidas_frequentes ?? [];
  if (duvidas.length) {
    tituloSecao("Possíveis Dúvidas (FAQ)");
    duvidas.forEach((d, i) => {
      paragrafo(`${i + 1}. ${d.pergunta}`, { style: "bold", color: NAVY, gap: 1 });
      paragrafo(d.resposta, { indent: 4, gap: 3.5 });
    });
  }

  // ---------- Rodapé em todas as páginas ----------
  const total = doc.getNumberOfPages();
  const data = new Date().toLocaleDateString("pt-BR");
  for (let p = 1; p <= total; p++) {
    doc.setPage(p);
    doc.setDrawColor(220, 220, 220);
    doc.setLineWidth(0.2);
    doc.line(M, H - 13, W - M, H - 13);
    doc.setFont("times", "normal");
    doc.setFontSize(8.5);
    doc.setTextColor(...MUTED);
    doc.text(`Material de estudo · gerado em ${data}`, M, H - 8);
    doc.text(`Página ${p} de ${total}`, W - M, H - 8, { align: "right" });
  }

  const slug = assunto.titulo
    .normalize("NFD").replace(/[̀-ͯ]/g, "")
    .toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/(^-|-$)/g, "");
  return { doc, nomeArquivo: `${slug || "assunto"}.pdf` };
}

/** Gera e baixa o PDF no navegador. */
export function gerarPdfAssunto(assunto: Assunto) {
  const { doc, nomeArquivo } = montarPdfAssunto(assunto);
  doc.save(nomeArquivo);
}
