"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { api, type AdminAppointment, type Stats } from "@/lib/api";
import { Icon, Page, StatusBadge, Urgency, hhmm, todayIso, useToast } from "@/components/ui";

/** A2 Хянах самбар - Anujin */
export default function Dashboard() {
  const [stats, setStats] = useState<Stats>();
  const [rows, setRows] = useState<AdminAppointment[]>([]);
  const [error, setError] = useState<string>();
  const [toast, show] = useToast();

  const load = () => {
    api<Stats>("/api/admin/stats").then(setStats).catch((e) => setError(e.message));
    api<AdminAppointment[]>(`/api/admin/appointments?date=${todayIso()}`).then(setRows).catch((e) => setError(e.message));
  };
  useEffect(load, []);

  async function arrived(id: string) {
    await api(`/api/admin/appointments/${id}`, { method: "PATCH", json: { status: "ARRIVED" } });
    show("Ирсэн гэж тэмдэглэлээ");
    load();
  }

  const kpis = [
    { label: "Өнөөдрийн захиалга", value: stats?.appointments, note: "+8 өчигдрөөс", tone: "success" },
    { label: "Ирсэн", value: stats?.byStatus.ARRIVED ?? 0, note: "одоо хүлээлгэд 6", tone: "success" },
    { label: "Хүлээгдэж буй", value: stats?.byStatus.PENDING ?? 0, note: "дараагийн нэг цагт 9", tone: "" },
    { label: "Ирээгүй", value: stats?.byStatus.NO_SHOW ?? 0, note: "6.2%", tone: "error" },
    { label: "Цуцалсан", value: stats?.byStatus.CANCELLED ?? 0, note: "2 нь аппаас", tone: "error" },
    { label: "Яаралтай", value: stats?.urgent, note: "AI үнэлгээгээр", tone: "" },
  ];
  const upcoming = rows.filter((r) => r.status === "CONFIRMED" || r.status === "PENDING").slice(0, 6);
  const load_ = [
    ["Др. Бат-Эрдэнэ", 25],
    ["Др. Саруул", 50],
    ["Др. Номин", 75],
    ["Др. Ганболд", 50],
  ] as const;

  return (
    <Page title="Хянах самбар">
      {error && <p className="help error" role="alert">⚠ {error}</p>}
      <section className="grid-kpi" aria-label="Өнөөдрийн үзүүлэлт">
        {kpis.map((k) => (
          <div key={k.label} className="card kpi">
            <div className="label">{k.label}</div>
            <div className="value">{k.value ?? "—"}</div>
            <div style={{ fontSize: 12, color: k.tone ? `var(--text-${k.tone})` : "var(--text-secondary)" }}>{k.note}</div>
          </div>
        ))}
      </section>

      <div style={{ display: "grid", gridTemplateColumns: "minmax(0, 1fr) 340px", gap: 20, alignItems: "start" }}>
        <section aria-labelledby="up" style={{ minWidth: 0, overflowX: "auto" }}>
          <div className="row" style={{ marginBottom: 12 }}>
            <h2 id="up" className="t-heading-h4">Удахгүй болох үзлэг</h2>
            <span className="spacer" />
            <Link href="/appointments" className="btn btn-ghost btn-sm">
              Бүгд <Icon name="arrowRight" size={16} />
            </Link>
          </div>
          <table className="data">
            <thead>
              <tr>
                <th scope="col">Цаг</th>
                <th scope="col">Өвчтөн</th>
                <th scope="col">Эмч</th>
                <th scope="col">AI үнэлгээ</th>
                <th scope="col">Төлөв</th>
                <th scope="col">Үйлдэл</th>
              </tr>
            </thead>
            <tbody>
              {upcoming.map((r) => (
                <tr key={r.id}>
                  <td>{hhmm(r.startsAt)}</td>
                  <td>
                    <strong>{r.patient.name ?? r.patient.phone}</strong>
                    <span className="sub">{r.patient.registerNo}</span>
                  </td>
                  <td>
                    {r.doctor.department.nameMn} · {r.doctor.name}
                  </td>
                  <td>
                    <Urgency level={r.assessment?.urgency} />
                  </td>
                  <td>
                    <StatusBadge status={r.status} />
                  </td>
                  <td>
                    <button className="btn btn-secondary btn-sm" onClick={() => arrived(r.id)}>
                      Ирсэн
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </section>

        <div style={{ display: "flex", flexDirection: "column", gap: 20 }}>
          <section className="card" aria-labelledby="att">
            <div className="row" style={{ marginBottom: 12 }}>
              <h2 id="att" className="t-heading-h4">Анхаарах</h2>
              <span className="spacer" />
              <span className="badge" style={{ background: "var(--bg-error-subtle)", color: "var(--text-error)" }}>3</span>
            </div>
            {[
              ["alert", "var(--bg-error-subtle)", "Яаралтай түвшинтэй өвчтөн", "10:42-д AI 103 зөвлөсөн. Холбогдох уу?"],
              ["swap", "var(--bg-warning-subtle)", "Др. Ганбат 15:00-аас ирэхгүй", "3 захиалгыг шилжүүлэх шаардлагатай"],
              ["info", "var(--bg-subtle)", "Төлбөр амжилтгүй · 2", "10 минутын дараа цаг чөлөөлөгдөнө"],
            ].map(([icon, bg, title, sub]) => (
              <div key={title} className="row" style={{ background: bg, padding: 14, borderRadius: 12, marginBottom: 10, alignItems: "flex-start" }}>
                <Icon name={icon} />
                <div>
                  <strong>{title}</strong>
                  <div className="muted" style={{ fontSize: 13 }}>
                    {sub}
                  </div>
                </div>
              </div>
            ))}
          </section>

          <section className="card" aria-labelledby="load">
            <h2 id="load" className="t-heading-h4" style={{ marginBottom: 12 }}>
              Эмч нарын ачаалал
            </h2>
            {load_.map(([name, pct]) => (
              <div key={name} style={{ marginBottom: 12 }}>
                <div className="row">
                  <span>{name}</span>
                  <span className="spacer" />
                  <strong>{pct}%</strong>
                </div>
                <div role="progressbar" aria-label={name} aria-valuenow={pct} aria-valuemin={0} aria-valuemax={100} style={{ height: 8, borderRadius: 4, background: "var(--bg-muted)", marginTop: 6 }}>
                  <div style={{ width: `${pct}%`, height: "100%", borderRadius: 4, background: "var(--bg-brand)" }} />
                </div>
              </div>
            ))}
          </section>
        </div>
      </div>
      {toast}
    </Page>
  );
}
