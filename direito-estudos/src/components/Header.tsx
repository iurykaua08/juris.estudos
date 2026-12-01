import Link from "next/link";
import { Scale, UserCircle2, LayoutGrid, Bookmark } from "lucide-react";
import LogoutButton from "./LogoutButton";

export default function Header({ email }: { email: string }) {
  return (
    <header className="no-print sticky top-0 z-30 bg-navy-900 border-b-2 border-gold-500">
      <div className="mx-auto max-w-6xl px-4 sm:px-6 h-16 flex items-center justify-between gap-3">
        <Link href="/dashboard" className="flex items-center gap-2.5 text-white shrink-0">
          <div className="h-8 w-8 rounded-md border border-gold-500/60 grid place-items-center">
            <Scale className="h-4 w-4 text-gold-400" />
          </div>
          <span className="font-serif text-lg tracking-wide hidden sm:inline">Juris Estudos</span>
        </Link>

        <nav className="flex items-center gap-1">
          <Link
            href="/dashboard"
            className="inline-flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-sm text-slate-200 hover:bg-white/10"
          >
            <LayoutGrid className="h-4 w-4" />
            <span>Assuntos</span>
          </Link>
          <Link
            href="/dashboard?aba=salvos"
            className="inline-flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-sm text-slate-200 hover:bg-white/10"
          >
            <Bookmark className="h-4 w-4" />
            <span>Meus estudos</span>
          </Link>
        </nav>

        <div className="flex items-center gap-3 min-w-0">
          <span className="hidden lg:flex items-center gap-1.5 text-sm text-slate-300 truncate max-w-[220px]">
            <UserCircle2 className="h-4 w-4 shrink-0" />
            <span className="truncate">{email}</span>
          </span>
          <LogoutButton />
        </div>
      </div>
    </header>
  );
}
