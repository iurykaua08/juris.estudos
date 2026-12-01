"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { Scale, Mail, Lock, Loader2, AlertCircle, Eye, EyeOff } from "lucide-react";
import { createClient } from "@/lib/supabase/client";

export default function LoginPage() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [senha, setSenha] = useState("");
  const [mostrarSenha, setMostrarSenha] = useState(false);
  const [carregando, setCarregando] = useState(false);
  const [erro, setErro] = useState<string | null>(null);

  async function entrar(e: React.FormEvent) {
    e.preventDefault();
    setErro(null);
    setCarregando(true);
    const supabase = createClient();
    const { error } = await supabase.auth.signInWithPassword({ email: email.trim(), password: senha });
    if (error) {
      setErro(
        error.message.toLowerCase().includes("invalid")
          ? "E-mail ou senha incorretos."
          : "Não foi possível entrar. Tente novamente."
      );
      setCarregando(false);
      return;
    }
    router.replace("/dashboard");
    router.refresh();
  }

  return (
    <main className="min-h-screen grid lg:grid-cols-2">
      {/* Painel institucional */}
      <section className="relative hidden lg:flex flex-col justify-between bg-navy-900 text-white p-12 overflow-hidden">
        <div className="absolute inset-0 opacity-[0.06] [background-image:radial-gradient(circle_at_1px_1px,#fff_1px,transparent_0)] [background-size:22px_22px]" />
        <div className="relative flex items-center gap-3">
          <div className="h-10 w-10 rounded-lg border border-gold-500/60 grid place-items-center">
            <Scale className="h-5 w-5 text-gold-400" />
          </div>
          <span className="font-serif text-xl tracking-wide">Juris Estudos</span>
        </div>
        <div className="relative max-w-md">
          <p className="font-serif text-3xl leading-snug">
            “O Direito não socorre aos que dormem.”
          </p>
          <div className="mt-4 h-px w-16 bg-gold-500" />
          <p className="mt-4 text-sm text-slate-300">
            Resumos didáticos, base legal, dicas de prova e dúvidas frequentes — do 1º ao 10º período.
          </p>
        </div>
        <p className="relative text-xs text-slate-400">Acesso exclusivo para alunos cadastrados.</p>
      </section>

      {/* Formulário */}
      <section className="flex items-center justify-center p-6 sm:p-12">
        <div className="w-full max-w-sm">
          <div className="lg:hidden flex items-center gap-3 mb-10">
            <div className="h-10 w-10 rounded-lg bg-navy-900 grid place-items-center">
              <Scale className="h-5 w-5 text-gold-400" />
            </div>
            <span className="font-serif text-xl text-navy-900">Juris Estudos</span>
          </div>

          <h1 className="font-serif text-3xl text-navy-900">Entrar</h1>
          <p className="mt-2 text-sm text-slate-500">Use o e-mail e a senha fornecidos pela coordenação.</p>

          <form onSubmit={entrar} className="mt-8 space-y-5">
            <div>
              <label htmlFor="email" className="block text-sm font-medium text-slate-700 mb-1.5">E-mail</label>
              <div className="relative">
                <Mail className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-slate-400" />
                <input
                  id="email"
                  type="email"
                  required
                  autoComplete="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="aluno@email.com"
                  className="w-full rounded-lg border border-slate-300 bg-white pl-10 pr-3 py-2.5 text-sm outline-none focus:border-navy-700 focus:ring-2 focus:ring-gold-400/40"
                />
              </div>
            </div>

            <div>
              <label htmlFor="senha" className="block text-sm font-medium text-slate-700 mb-1.5">Senha</label>
              <div className="relative">
                <Lock className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-slate-400" />
                <input
                  id="senha"
                  type={mostrarSenha ? "text" : "password"}
                  required
                  autoComplete="current-password"
                  value={senha}
                  onChange={(e) => setSenha(e.target.value)}
                  placeholder="••••••••"
                  className="w-full rounded-lg border border-slate-300 bg-white pl-10 pr-10 py-2.5 text-sm outline-none focus:border-navy-700 focus:ring-2 focus:ring-gold-400/40"
                />
                <button
                  type="button"
                  onClick={() => setMostrarSenha((v) => !v)}
                  className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600"
                  aria-label={mostrarSenha ? "Ocultar senha" : "Mostrar senha"}
                >
                  {mostrarSenha ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
                </button>
              </div>
            </div>

            {erro && (
              <div className="flex items-start gap-2 rounded-lg border border-red-200 bg-red-50 px-3 py-2.5 text-sm text-red-700">
                <AlertCircle className="h-4 w-4 mt-0.5 shrink-0" />
                {erro}
              </div>
            )}

            <button
              type="submit"
              disabled={carregando}
              className="w-full flex items-center justify-center gap-2 rounded-lg bg-navy-900 py-2.5 text-sm font-medium text-white hover:bg-navy-800 disabled:opacity-60 transition border-b-2 border-gold-500"
            >
              {carregando && <Loader2 className="h-4 w-4 animate-spin" />}
              {carregando ? "Entrando..." : "Entrar"}
            </button>
          </form>

          <p className="mt-8 text-center text-xs text-slate-400">
            Não tem acesso? Procure a coordenação do seu curso.
          </p>
        </div>
      </section>
    </main>
  );
}
