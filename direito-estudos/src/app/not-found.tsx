import Link from "next/link";

export default function NotFound() {
  return (
    <main className="min-h-screen grid place-items-center p-6 text-center">
      <div>
        <p className="font-serif text-5xl text-navy-900">404</p>
        <p className="mt-2 text-slate-600">Assunto ou página não encontrada.</p>
        <Link href="/dashboard" className="mt-4 inline-block text-sm text-gold-600 hover:underline">Voltar ao painel</Link>
      </div>
    </main>
  );
}
