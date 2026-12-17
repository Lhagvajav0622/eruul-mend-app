"use client";

import { useEffect, useState } from "react";
import { api, type Report } from "@/lib/api";
import { Icon, Page } from "@/components/ui";

const RANGES = { "7": "7 хоног", "30": "30 хоног", "90": "3 сар" } as const;
type Range = keyof typeof RANGES;
const pct = (n: number, d: number) => (d ? `${((n / d) * 100).toFixed(1)}%` : "0%");
const WEEKDAYS = ["Ням", "Даваа", "Мягмар", "Лхагва", "Пүрэв", "Баасан", "Бямба"];

function download(name: string, text: string, type: string) {
  const a = document.createElement("a");
  a.href = URL.createObjectURL(new Blob([text], { type }));
  a.download = name;
  a.click();
  URL.revokeObjectURL(a.href);
}

/** A11 Тайлан - Anujin */
export default function Reports() {
  const [range, setRange] = useState<Range>("30");
  const [r, setR] = useState<Report>();
  const [error, setError] = useState<string>();

  useEffect(() => {
    setR(undefined);
    api<Report>(`/api/admin/reports?days=${range}`)
      .then(setR)
      .catch((e) => setError(e.message));
  }, [range]);

  const total = r?.total ?? 0;
  const done = r?.byStatus.COMPLETED ?? 0;
  const noShow = r?.byStatus.NO_SHOW ?? 0;
  const cancelled = r?.byStatus.CANCELLED ?? 0;
  const change = r && r.previousTotal ? Math.round(((total - r.previousTotal) / r.previousTotal) * 100) : null;

  // Өдөр бүрийн багана (хоосон өдрийг 0-ээр бөглөнө)
  const days = Number(range);
  const map = new Map(r?.perDay.map((d) => [d.date, d.n]));
  const bars = Array.from({ length: days }, (_, i) => {
    const date = new Date(Date.now() + 8 * 3600_000 - (days - 1 - i) * 86_400_000).toISOString().slice(0, 10);
    return { date, n: map.get(date) ?? 0 };
  });
  const max = Math.max(1, ...bars.map((b) => b.n));
  const avg = total / days;
  const byWeekday = bars.reduce<number[]>((acc, b) => ((acc[new Date(`${b.date}T00:00:00Z`).getUTCDay()] += b.n), acc), Array(7).fill(0));
  const busiest = WEEKDAYS[byWeekday.indexOf(Math.max(...byWeekday))];

  const kpis: [string, string, string, string][] = [
    ["Нийт захиалга", total.toLocaleString("en-US"), change === null ? "өмнөх хугацаатай харьцуулах өгөгдөл алга" : `өмнөх хугацаанаас ${change >= 0 ? "+" : ""}${change}%`, change !== null && change >= 0 ? "success" : ""],
    ["AI үнэлгээтэй", pct(r?.withTriage ?? 0, total), "AI-аар чиглүүлсэн захиалга", ""],
    ["Ирээгүй", pct(noShow, total), `${noShow} захиалга`, "error"],
    ["Цуцалсан", pct(cancelled, total), `${cancelled} захиалга`, ""],
  ];

  function csv() {
    if (!r) return;
    const lines = [
      ["Тасаг", "Захиалга", "Үзлэг дууссан", "Ирээгүй", "Цуцалсан"].join(","),
      ...r.byDepartment.map((d) => [d.department, d.total, d.completed, d.noShow, d.cancelled].join(",")),
      "",
      ["Огноо", "Захиалга"].join(","),
      ...bars.map((b) => `${b.date},${b.n}`),
    ];
    download(`tailan-${range}-honog.csv`, "\uFEFF" + lines.join("\n"), "text/csv;charset=utf-8");
  }

  return (
    <Page title="Тайлан">
      <div className="row">
        <label className="filter">
          <span>Хугацаа:</span>
          <select value={range} onChange={(e) => setRange(e.target.value as Range)}>
            {Object.entries(RANGES).map(([k, v]) => (
              <option key={k} value={k}>
                Сүүлийн {v}
              </option>
            ))}
          </select>
        </label>
        <span className="spacer" />
        <button className="btn btn-secondary" onClick={() => window.print()}>
          <Icon name="download" size={18} /> PDF хэвлэх
        </button>
        <button className="btn btn-secondary" onClick={csv} disabled={!r}>
          <Icon name="download" size={18} /> Excel (CSV) татах
        </button>
      </div>
      {error && <p className="help error" role="alert">⚠ {error}</p>}
      <section className="grid-kpi" aria-label="Үзүүлэлт">
        {kpis.map(([l, v, n, tone]) => (
          <div key={l} className="card kpi">
            <div className="label">{l}</div>
            <div className="value">{r ? v : "…"}</div>
            <div style={{ fontSize: 12, color: tone ? `var(--text-${tone})` : "var(--text-secondary)" }}>{r ? n : ""}</div>
          </div>
        ))}
      </section>
      <section className="card" aria-labelledby="chart">
        <div className="row" style={{ alignItems: "flex-start" }}>
          <div>
            <h2 id="chart" className="t-heading-h4">
              Өдөр тутмын захиалга
            </h2>
            <span className="muted">
              Өдөрт дунджаар {avg.toFixed(1)} захиалга{total ? ` · Хамгийн ачаалалтай: ${busiest}` : ""}
            </span>
          </div>
          <span className="spacer" />
          <div className="segment" role="group" aria-label="Хугацаа">
            {(Object.keys(RANGES) as Range[]).map((k) => (
              <button key={k} aria-pressed={range === k} onClick={() => setRange(k)}>
                {RANGES[k]}
              </button>
            ))}
          </div>
        </div>
        <div role="img" aria-label={`Өдөр тутмын захиалга, хамгийн их ${max}`} style={{ display: "flex", alignItems: "flex-end", gap: days > 30 ? 2 : 6, height: 160, marginTop: 20 }}>
          {bars.map((b, i) => (
            <div
              key={b.date}
              title={`${b.date}: ${b.n}`}
              style={{ flex: 1, minHeight: 2, height: `${(b.n / max) * 100}%`, borderRadius: "4px 4px 0 0", background: i === bars.length - 1 ? "var(--bg-brand)" : "var(--chart-2)" }}
            />
          ))}
        </div>
      </section>
      <table className="data">
        <thead>
          <tr>
            <th scope="col">Тасаг</th>
            <th scope="col">Захиалга</th>
            <th scope="col">Үзлэг дууссан</th>
            <th scope="col">Ирээгүй</th>
            <th scope="col">Цуцалсан</th>
            <th scope="col">Ачаалал</th>
          </tr>
        </thead>
        <tbody>
          {r?.byDepartment.length === 0 && (
            <tr>
              <td colSpan={6} className="muted">Энэ хугацаанд захиалга алга</td>
            </tr>
          )}
          {r?.byDepartment.map((d) => {
            const high = d.total >= Math.max(...r.byDepartment.map((x) => x.total)) * 0.8 && d.total > 0;
            return (
              <tr key={d.department}>
                <td>
                  <strong>{d.department}</strong>
                </td>
                <td>{d.total}</td>
                <td>{pct(d.completed, d.total)}</td>
                <td>{pct(d.noShow, d.total)}</td>
                <td>{pct(d.cancelled, d.total)}</td>
                <td>
                  <span
                    className="badge"
                    style={high ? { background: "var(--bg-warning-subtle)", color: "var(--text-warning)" } : { background: "var(--bg-success-subtle)", color: "var(--text-success)" }}
                  >
                    ● {high ? "Өндөр" : "Хэвийн"}
                  </span>
                </td>
              </tr>
            );
          })}
        </tbody>
      </table>
    </Page>
  );
}
