"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { Sidebar } from "@/components/Sidebar";
import { api, type Me } from "@/lib/api";

/** Нэвтэрсэн ажилтны хуудсуудын хүрээ: Sidebar + үндсэн хэсэг. Нэвтрээгүй бол /login. */
export default function PanelLayout({ children }: { children: React.ReactNode }) {
  const router = useRouter();
  const [me, setMe] = useState<Me>();

  useEffect(() => {
    api<Me>("/api/me")
      .then((u) => (u.role === "PATIENT" ? router.replace("/login") : setMe(u)))
      .catch(() => router.replace("/login"));
  }, [router]);

  if (!me) return null;
  return (
    <div className="shell">
      <a href="#main" className="skip-link">
        Үндсэн агуулга руу
      </a>
      <Sidebar userName={me.name ?? me.phone} />
      <main id="main" className="main">
        {children}
      </main>
    </div>
  );
}
