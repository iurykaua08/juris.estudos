import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Juris Estudos — Plataforma de Estudos de Direito",
  description: "Resumos, base legal, dicas de prova e FAQ para a graduação em Direito.",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="pt-BR">
      <body className="min-h-screen antialiased">{children}</body>
    </html>
  );
}
