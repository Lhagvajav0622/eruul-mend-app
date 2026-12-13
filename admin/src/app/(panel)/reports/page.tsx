"use client";

import { useState } from "react";
import { Icon, Page, useToast } from "@/components/ui";

const RANGES = { "7": 7, "30": 30, "90": 90 } as const;

/** A11 Тайлан — Anujin. Жишээ өгөгдөл: backend-д тайлангийн API нэмэгдмэгц солино. */
export default function Reports() {
  const [range, setRange] = useState<keyof typeof RANGES>("30");
  const [toast, show] = useToast();
  const days = RANGES[range];
  const bars = Array.from({ length: Math.min(days, 30) }, (_, i) => 25 + ((i * 37) % 30) + (i % 7 === 0 ? 20 : 0));
  const max = Math.max(...bars);

  const kpis = [
    ["Нийт захиалга", "1,284", "өмнөх сараас +14%", "success"],
    ["Апп-аас захиалсан", "78%", "утсаар 15%, биеэр 7%", ""],
    ["Ирээгүй", "5.8%", "сануулгын дараа -3%", "error"],
    ["Цуцалсан", "4.1%", "ихэнх нь 2 цагаас өмнө", ""],
  ];
  const deps = [
    ["Дотрын", 412, "93%", "4.1%", "14 мин", "Өндөр"],
    ["Хүүхэд", 298, "95%", "3.2%", "9 мин", "Хэвийн"],
    ["Чих хамар хоолой", 201, "91%", "6.0%", "11 мин", "Хэвийн"],
    ["Мэдрэл", 189, "88%", "8.4%", "16 мин", "Өндөр"],
  ] as const;

  return (
    <Page title="Тайлан">
      <div className="row">
        <label className="filter">
          <span>Хугацаа:</span>
          <select value={range} onChange={(e) => setRange(e.target.value as keyof typeof RANGES)}>
            <option value="7">Сүүлийн 7 хоног</option>
            <option value="30">Сүүлийн 30 хоног</option>
            <option value="90">Сүүлийн 3 сар</option>
          </select>
        </label>
        <span className="spacer" />
        <button className="btn btn-secondary" onClick={() => show("PDF татагдлаа")}>
          <Icon name="download" size={18} /> PDF татах
        </button>
        <button className="btn btn-secondary" onClick={() => show("Excel татагдлаа")}>
          <Icon name="download" size={18} /> Excel татах
        </button>
      </div>
      <section className="grid-kpi" aria-label="Үзүүлэлт">
        {kpis.map(([l, v, n, tone]) => (
          <div key={l} className="card kpi">
            <div className="label">{l}</div>
            <div className="value">{v}</div>
            <div style={{ fontSize: 12, color: tone ? `var(--text-${tone})` : "var(--text-secondary)" }}>{n}</div>
          </div>
        ))}
      </section>
      <section className="card" aria-labelledby="chart">
        <div className="row" style={{ alignItems: "flex-start" }}>
          <div>
            <h2 id="chart" className="t-heading-h4">
              Өдөр тутмын захиалга
            </h2>
            <span className="muted">Өдөрт дунджаар 43 захиалга · Хамгийн ачаалалтай: Даваа</span>
          </div>
          <span className="spacer" />
          <div className="segment" role="group" aria-label="Хугацаа">
            {(["7", "30", "90"] as const).map((r) => (
              <button key={r} aria-pressed={range === r} onClick={() => setRange(r)}>
                {r === "90" ? "3 сар" : `${r} хоног`}
              </button>
            ))}
          </div>
        </div>
        <div role="img" aria-label={`Өдөр тутмын захиалга, хамгийн их ${max}`} style={{ display: "flex", alignItems: "flex-end", gap: 6, height: 160, marginTop: 20 }}>
          {bars.map((b, i) => (
            <div key={i} style={{ flex: 1, height: `${(b / max) * 100}%`, borderRadius: "4px 4px 0 0", background: i === bars.length - 1 ? "var(--bg-brand)" : "var(--chart-2)" }} />
          ))}
        </div>
      </section>
      <table className="data">
        <thead>
          <tr>
            <th scope="col">Тасаг</th>
            <th scope="col">Захиалга</th>
            <th scope="col">Ирсэн</th>
            <th scope="col">Ирээгүй</th>
            <th scope="col">Дундаж хүлээлт</th>
            <th scope="col">Ачаалал</th>
          </tr>
        </thead>
        <tbody>
          {deps.map(([d, n, a, ns, w, load]) => (
            <tr key={d}>
              <td>
                <strong>{d}</strong>
              </td>
              <td>{n}</td>
              <td>{a}</td>
              <td>{ns}</td>
              <td>{w}</td>
              <td>
                <span
                  className="badge"
                  style={load === "Өндөр" ? { background: "var(--bg-warning-subtle)", color: "var(--text-warning)" } : { background: "var(--bg-success-subtle)", color: "var(--text-success)" }}
                >
                  ● {load}
                </span>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
      {toast}
    </Page>
  );
}
