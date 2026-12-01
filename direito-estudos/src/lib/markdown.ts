// Parser de Markdown simples e sem dependências, usado tanto na tela quanto no PDF.
// Suporta: ## / ### títulos, listas "- " e "1. ", citações "> ", parágrafos e **negrito**.

export type Bloco =
  | { tipo: "h2" | "h3" | "p" | "quote"; texto: string }
  | { tipo: "ul" | "ol"; itens: string[]; inicio: number; aninhada: boolean };

export function parseMarkdown(md: string): Bloco[] {
  const linhas = (md || "").replace(/\r\n/g, "\n").split("\n");
  const blocos: Bloco[] = [];
  let paragrafo: string[] = [];
  let lista: { tipo: "ul" | "ol"; itens: string[]; inicio: number; aninhada: boolean } | null = null;

  const fecharParagrafo = () => {
    if (paragrafo.length) {
      blocos.push({ tipo: "p", texto: paragrafo.join(" ") });
      paragrafo = [];
    }
  };
  const fecharLista = () => {
    if (lista) {
      blocos.push(lista);
      lista = null;
    }
  };

  for (const bruta of linhas) {
    const linha = bruta.trim();
    const recuada = /^\s{2,}/.test(bruta);
    if (!linha) {
      fecharParagrafo();
      fecharLista();
      continue;
    }
    let m: RegExpMatchArray | null;
    if ((m = linha.match(/^###\s+(.*)$/))) {
      fecharParagrafo(); fecharLista();
      blocos.push({ tipo: "h3", texto: m[1] });
    } else if ((m = linha.match(/^#{1,2}\s+(.*)$/))) {
      fecharParagrafo(); fecharLista();
      blocos.push({ tipo: "h2", texto: m[1] });
    } else if ((m = linha.match(/^>\s?(.*)$/))) {
      fecharParagrafo(); fecharLista();
      blocos.push({ tipo: "quote", texto: m[1] });
    } else if ((m = linha.match(/^[-*]\s+(.*)$/))) {
      fecharParagrafo();
      if (!lista || lista.tipo !== "ul" || lista.aninhada !== recuada) {
        fecharLista();
        lista = { tipo: "ul", itens: [], inicio: 1, aninhada: recuada };
      }
      lista.itens.push(m[1]);
    } else if ((m = linha.match(/^(\d+)[.)]\s+(.*)$/))) {
      fecharParagrafo();
      if (!lista || lista.tipo !== "ol" || lista.aninhada !== recuada) {
        fecharLista();
        lista = { tipo: "ol", itens: [], inicio: Number(m[1]), aninhada: recuada };
      }
      lista.itens.push(m[2]);
    } else {
      fecharLista();
      paragrafo.push(linha);
    }
  }
  fecharParagrafo();
  fecharLista();
  return blocos;
}

/** Divide um texto em trechos normais, em negrito (**texto**) e em itálico (*texto*). */
export function trechos(texto: string): { t: string; b: boolean; i?: boolean }[] {
  return texto
    .split(/(\*\*(?:[^*]|\*[^*\n]+?\*)+?\*\*|(?<![*\w])\*[^*\n]+?\*(?![*\w]))/g)
    .filter(Boolean)
    .map((s) =>
      s.startsWith("**") && s.endsWith("**")
        ? { t: s.slice(2, -2).replace(/\*/g, ""), b: true }
        : s.length > 2 && s.startsWith("*") && s.endsWith("*")
          ? { t: s.slice(1, -1), b: false, i: true }
          : { t: s, b: false }
    );
}

/** Remove a marcação de negrito (para resumos e PDF simples). */
export function textoPlano(texto: string): string {
  return texto.replace(/\*\*/g, "").replace(/(^|[^*\w])\*([^*\n]+?)\*(?![*\w])/g, "$1$2");
}

/** Normaliza texto para busca: minúsculas e sem acentos. */
export function normalizar(s: string): string {
  return (s || "").normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase();
}
