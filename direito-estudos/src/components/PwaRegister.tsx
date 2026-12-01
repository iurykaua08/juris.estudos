"use client";

import { useEffect, useState } from "react";
import { WifiOff } from "lucide-react";

export default function PwaRegister() {
  const [offline, setOffline] = useState(false);

  useEffect(() => {
    if ("serviceWorker" in navigator) {
      navigator.serviceWorker.register("/sw.js").catch(() => {});
    }
    const atualizar = () => setOffline(!navigator.onLine);
    atualizar();
    window.addEventListener("online", atualizar);
    window.addEventListener("offline", atualizar);
    return () => {
      window.removeEventListener("online", atualizar);
      window.removeEventListener("offline", atualizar);
    };
  }, []);

  if (!offline) return null;
  return (
    <div
      role="status"
      className="no-print fixed inset-x-0 bottom-0 z-50 flex items-center justify-center gap-2 bg-navy-900 px-4 py-2.5 text-sm text-white border-t-2 border-gold-500"
    >
      <WifiOff className="h-4 w-4 text-gold-400" />
      <span>Sem conexão. Você vê as páginas que já abriu neste aparelho.</span>
    </div>
  );
}
