"use client";

import { useEffect, useState } from "react";
import { api, type Stats } from "@/lib/api";
import { STATUS_LABEL } from "@/lib/i18n";
import { Page } from "@/components/ui";

/** A2 Хянах самбар - ажилладаг ЖИШЭЭ хуудас (API -> KPI). TODO(Anujin): Figma A2-ийн "Удахгүй болох үзлэг", "Анхаарах", "Эмч нарын ачаалал". */
export default function Dashboard() {
  const [stats, setStats] = useState<Stats>();
  const [error, setError] = useState<string>();

  useEffect(() => {
    api<Stats>("/api/admin/stats").then(setStats).catch((e) => setError(e.message));
  }, []);

  const kpis = [
    { label: "Өнөөдрийн захиалга", value: stats?.appointments },
    { label: "Яаралтай / өнөөдөр", value: stats?.urgent },
    { label: STATUS_LABEL.ARRIVED, value: stats?.byStatus.ARRIVED ?? 0 },
    { label: "Идэвхтэй эмч", value: stats?.activeDoctors },
  ];

  return (
    <Page title="Хянах самбар">
      {error && <p className="help error" role="alert">⚠ {error}</p>}
      <section className="grid-kpi" aria-label="Өнөөдрийн үзүүлэлт">
        {kpis.map((k) => (
          <div key={k.label} className="card kpi">
            <div className="label">{k.label}</div>
            <div className="value">{k.value ?? "—"}</div>
          </div>
        ))}
      </section>
    </Page>
  );
}
