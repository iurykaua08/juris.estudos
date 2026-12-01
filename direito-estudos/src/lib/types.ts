export type Materia = {
  id: string;
  nome: string;
  eixo: string;
  periodo_sugerido: number;
  descricao: string | null;
};

export type Duvida = { pergunta: string; resposta: string };

export type Assunto = {
  id: string;
  materia_id: string;
  titulo: string;
  subtitulo: string | null;
  explicacao_completa: string;
  base_legal: string | null;
  duvidas_frequentes: Duvida[] | null;
  dica_prova: string | null;
  materias?: Materia | null;
};
