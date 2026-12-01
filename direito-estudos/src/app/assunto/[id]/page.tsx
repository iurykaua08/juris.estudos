import { notFound, redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import Header from "@/components/Header";
import AssuntoView from "./AssuntoView";
import type { Assunto } from "@/lib/types";

export const dynamic = "force-dynamic";

export default async function AssuntoPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/login");

  if (!/^[0-9a-f-]{36}$/i.test(id)) notFound();

  const [{ data, error }, { data: salvo }] = await Promise.all([
    supabase.from("assuntos").select("*, materias(*)").eq("id", id).maybeSingle(),
    supabase.from("assuntos_salvos").select("assunto_id").eq("assunto_id", id).maybeSingle(),
  ]);

  if (error || !data) notFound();

  return (
    <>
      <Header email={user.email ?? ""} />
      <AssuntoView assunto={data as unknown as Assunto} salvo={!!salvo} />
    </>
  );
}
