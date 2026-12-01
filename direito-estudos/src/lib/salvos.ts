import { createClient } from "@/lib/supabase/client";

/** Salva um ou mais assuntos em "Meus estudos" do aluno logado. */
export async function salvarAssuntos(ids: string[]) {
  if (!ids.length) return;
  const supabase = createClient();
  const { error } = await supabase
    .from("assuntos_salvos")
    .upsert(ids.map((assunto_id) => ({ assunto_id })), {
      onConflict: "user_id,assunto_id",
      ignoreDuplicates: true,
    });
  if (error) throw error;
}

/** Remove um ou mais assuntos de "Meus estudos". */
export async function removerAssuntos(ids: string[]) {
  if (!ids.length) return;
  const supabase = createClient();
  const { error } = await supabase.from("assuntos_salvos").delete().in("assunto_id", ids);
  if (error) throw error;
}
