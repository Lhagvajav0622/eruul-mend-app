"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { Sidebar } from "@/components/Sidebar";
import { api, type Me } from "@/lib/api";

/** Нэвтэрсэн ажилтны хуудсуудын хүрээ: Sidebar + хуудас (хуудас бүр <Page title>-аар дээд мөрөө зурна). */
export default function PanelLayout({ children }: { children: React.ReactNode }) {
  const router = useRouter();
  const [me, setMe] = useState<Me>();

  useEffect(() => {
    api<Me>("/api/me")
      .then((u) => (u.role === "PATIENT" ? router.replace("/login") : setMe(u)))
      .catch(() => router.replace("/login"));
  }, [router]);

  async function logout() {
    await api("/api/auth/logout", { method: "POST" }).catch(() => undefined);
    router.replace("/login");
  }

  if (!me) return null;
  return (
    <div className="shell">
      <a href="#main" className="skip-link">
        Үндсэн агуулга руу
      </a>
      <Sidebar userName={me.name ?? me.phone} role={me.role} onLogout={logout} />
      <div className="content">{children}</div>
    </div>
  );
}
