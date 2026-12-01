import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import Header from "@/components/Header";
import DashboardClient from "./DashboardClient";
import type { Assunto, Materia } from "@/lib/types";

export const dynamic = "force-dynamic";

export default async function DashboardPage() {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/login");

  const [materiasRes, assuntosRes, salvosRes] = await Promise.all([
    supabase.from("materias").select("*").order("periodo_sugerido").order("nome"),
    supabase
      .from("assuntos")
      .select("id, materia_id, titulo, subtitulo, explicacao_completa, base_legal, dica_prova, duvidas_frequentes, materias(*)")
      .order("titulo"),
    supabase.from("assuntos_salvos").select("assunto_id, created_at"),
  ]);

  const erroDados = materiasRes.error || assuntosRes.error;
  const salvos = (salvosRes.data ?? []).map((s) => ({ id: s.assunto_id as string, em: s.created_at as string }));

  return (
    <>
      <Header email={user.email ?? ""} />
      <main className="mx-auto max-w-6xl px-4 sm:px-6 py-6 sm:py-8">
        {erroDados && (
          <div className="mb-6 rounded-lg border border-red-200 bg-red-50 p-4 text-sm text-red-700">
            Erro ao carregar os dados: {erroDados.message}. Verifique se o SQL foi executado no Supabase.
          </div>
        )}
        {salvosRes.error && (
          <div className="mb-6 rounded-lg border border-amber-200 bg-amber-50 p-4 text-sm text-amber-800">
            A função “Meus estudos” ainda não está ativa: execute o arquivo <code>supabase/02_assuntos_salvos.sql</code> no SQL Editor do Supabase.
          </div>
        )}
        <DashboardClient
          materias={(materiasRes.data ?? []) as Materia[]}
          assuntos={(assuntosRes.data ?? []) as unknown as Assunto[]}
          salvosIniciais={salvos}
        />
      </main>
    </>
  );
}
