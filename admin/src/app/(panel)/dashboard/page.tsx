"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { api, type AdminAppointment, type Stats } from "@/lib/api";
import { Icon, Page, StatusBadge, Urgency, hhmm, mmdd, todayIso, useToast } from "@/components/ui";

/** A2 Хянах самбар - Anujin */
export default function Dashboard() {
  const [stats, setStats] = useState<Stats>();
  const [rows, setRows] = useState<AdminAppointment[]>([]);
  const [later, setLater] = useState<AdminAppointment[]>([]);
  const [error, setError] = useState<string>();
  const [toast, show] = useToast();

  const load = () => {
    api<Stats>("/api/admin/stats").then(setStats).catch((e) => setError(e.message));
    api<AdminAppointment[]>(`/api/admin/appointments?date=${todayIso()}`).then(setRows).catch((e) => setError(e.message));
    api<AdminAppointment[]>(`/api/admin/appointments?from=${todayIso()}`).then(setLater).catch(() => setLater([]));
  };
  useEffect(load, []);

  async function arrived(id: string) {
    await api(`/api/admin/appointments/${id}`, { method: "PATCH", json: { status: "ARRIVED" } });
    show("Ирсэн гэж тэмдэглэлээ");
    load();
  }

  const total = stats?.appointments ?? 0;
  const share = (n: number) => (total ? `${((n / total) * 100).toFixed(1)}%` : "0%");
  const nowMs = Date.now();
  const nextHour = rows.filter((r) => {
    const t = new Date(r.startsAt).getTime();
    return t >= nowMs && t < nowMs + 3600_000 && r.status !== "CANCELLED";
  }).length;
  const kpis = [
    { label: "Өнөөдрийн захиалга", value: stats?.appointments, note: `${stats?.activeDoctors ?? 0} эмч ажиллаж байна`, tone: "" },
    { label: "Ирсэн", value: stats?.byStatus.ARRIVED ?? 0, note: `${share(stats?.byStatus.ARRIVED ?? 0)} нь`, tone: "success" },
    { label: "Хүлээгдэж буй", value: (stats?.byStatus.PENDING ?? 0) + (stats?.byStatus.CONFIRMED ?? 0), note: `дараагийн нэг цагт ${nextHour}`, tone: "" },
    { label: "Ирээгүй", value: stats?.byStatus.NO_SHOW ?? 0, note: share(stats?.byStatus.NO_SHOW ?? 0), tone: "error" },
    { label: "Цуцалсан", value: stats?.byStatus.CANCELLED ?? 0, note: share(stats?.byStatus.CANCELLED ?? 0), tone: "error" },
    { label: "Яаралтай", value: stats?.urgent, note: "AI үнэлгээгээр", tone: "" },
    { label: "Сул цаг", value: stats?.freeSlots, note: "өнөөдөр үлдсэн", tone: "" },
  ];
  // Өнөөдрийн үлдсэн үзлэг, дутвал дараагийн өдрүүдийнхээр нөхнө
  const open = (r: AdminAppointment) => r.status === "CONFIRMED" || r.status === "PENDING";
  const today = rows.filter(open);
  const seen = new Set(today.map((r) => r.id));
  const upcoming = [...today, ...later.filter((r) => open(r) && !seen.has(r.id))].slice(0, 6);
  const isToday = (iso: string) => mmdd(iso) === mmdd(new Date().toISOString());
  // Эмч бүрийн өнөөдрийн ачаалал: 09-17 цагт 20 минутын 24 цагаас хэд нь захиалагдсан
  const perDoctor = new Map<string, number>();
  for (const r of rows) if (r.status !== "CANCELLED") perDoctor.set(r.doctor.name, (perDoctor.get(r.doctor.name) ?? 0) + 1);
  const load_ = [...perDoctor.entries()]
    .map(([name, n]) => [name, Math.min(100, Math.round((n / 24) * 100))] as const)
    .sort((a, b) => b[1] - a[1])
    .slice(0, 6);
  const urgentRows = rows.filter((r) => r.assessment?.urgency === "EMERGENCY" && r.status !== "CANCELLED" && r.status !== "COMPLETED");
  const alerts: [string, string, string, string][] = [
    ...urgentRows.map((r) => ["alert", "var(--bg-error-subtle)", `Яаралтай: ${r.patient.name ?? r.patient.phone}`, `${hhmm(r.startsAt)} · ${r.doctor.name}. AI 103 зөвлөсөн, холбогдоно уу.`] as [string, string, string, string]),
    // Цаг нь 10 минутаас илүү өнгөрсөн ч ирсэн гэж тэмдэглэгдээгүй
    ...rows
      .filter((r) => r.status === "CONFIRMED" && new Date(r.startsAt).getTime() < nowMs - 10 * 60_000)
      .slice(0, 3)
      .map((r) => ["alert", "var(--bg-warning-subtle)", `Хоцорч байна: ${r.patient.name ?? r.patient.phone}`, `${hhmm(r.startsAt)} · ${r.doctor.name}`] as [string, string, string, string]),
    ...rows
      .filter((r) => r.status === "PENDING")
      .slice(0, 3)
      .map((r) => ["info", "var(--bg-subtle)", `Төлбөр төлөгдөөгүй: ${r.patient.name ?? r.patient.phone}`, `${hhmm(r.startsAt)} · ${r.doctor.name}`] as [string, string, string, string]),
  ];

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
                  <td>
                    {hhmm(r.startsAt)}
                    {!isToday(r.startsAt) && <span className="sub">{mmdd(r.startsAt)}</span>}
                  </td>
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
                    {isToday(r.startsAt) && (
                      <button className="btn btn-secondary btn-sm" onClick={() => arrived(r.id)}>
                        Ирсэн
                      </button>
                    )}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
          {!upcoming.length && <p className="muted" style={{ marginTop: 12 }}>Удахгүй болох үзлэг алга</p>}
        </section>

        <div style={{ display: "flex", flexDirection: "column", gap: 20 }}>
          <section className="card" aria-labelledby="att">
            <div className="row" style={{ marginBottom: 12 }}>
              <h2 id="att" className="t-heading-h4">Анхаарах</h2>
              <span className="spacer" />
              <span className="badge" style={{ background: "var(--bg-error-subtle)", color: "var(--text-error)" }}>{alerts.length}</span>
            </div>
            {!alerts.length && <p className="muted">Анхаарах зүйл алга</p>}
            {alerts.map(([icon, bg, title, sub]) => (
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
            {!load_.length && <p className="muted">Өнөөдөр захиалга алга</p>}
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