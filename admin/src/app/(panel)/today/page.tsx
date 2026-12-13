"use client";

import { useState } from "react";
import { Icon, Page, StatusBadge, Urgency, useToast } from "@/components/ui";
import type { AppointmentStatus, Urgency as U } from "@/lib/api";

type Q = { time: string; name: string; status: AppointmentStatus; urgency: U };
const QUEUE: Q[] = [
  { time: "13:40", name: "Б. Сараа", status: "COMPLETED", urgency: "TODAY" },
  { time: "14:00", name: "Б. Тэмүүжин (4)", status: "ARRIVED", urgency: "TODAY" },
  { time: "14:20", name: "Д. Ганзориг", status: "ARRIVED", urgency: "SOON" },
  { time: "14:40", name: "Ц. Номин", status: "PENDING", urgency: "SELF_CARE" },
  { time: "15:00", name: "А. Тэмүүлэн", status: "CONFIRMED", urgency: "SELF_CARE" },
  { time: "15:20", name: "Г. Мөнхзул", status: "CONFIRMED", urgency: "SOON" },
];

/** A10 Эмч · Өнөөдрийн үзлэг (+ «Үзлэг дуусгах») — Anujin */
export default function Today() {
  const [active, setActive] = useState(1);
  const [queue, setQueue] = useState(QUEUE);
  const [note, setNote] = useState("");
  const [error, setError] = useState<string>();
  const [toast, show] = useToast();
  const p = queue[active];
  const now = new Date();

  function finish() {
    if (!note.trim()) return setError("Заавал бөглөнө");
    setError(undefined);
    setQueue(queue.map((q, i) => (i === active ? { ...q, status: "COMPLETED" } : q)));
    setNote("");
    show("Үзлэг дууслаа");
    setActive(Math.min(active + 1, queue.length - 1));
  }

  return (
    <Page title={`Өнөөдрийн үзлэг · ${now.getMonth() + 1}/${now.getDate()}`}>
      <div style={{ display: "grid", gridTemplateColumns: "300px minmax(0, 1fr)", gap: 20, alignItems: "start" }}>
        <section className="card" aria-labelledby="q">
          <h2 id="q" className="t-heading-h4" style={{ marginBottom: 12 }}>
            Дараалал · {queue.length} өвчтөн
          </h2>
          <ol style={{ listStyle: "none", margin: 0, padding: 0, display: "flex", flexDirection: "column", gap: 8 }}>
            {queue.map((q, i) => (
              <li key={q.time}>
                <button
                  type="button"
                  onClick={() => setActive(i)}
                  aria-current={i === active ? "true" : undefined}
                  style={{
                    width: "100%",
                    textAlign: "left",
                    padding: 12,
                    borderRadius: 12,
                    cursor: "pointer",
                    font: "inherit",
                    background: i === active ? "var(--bg-selected)" : "var(--bg-surface)",
                    border: `${i === active ? 2 : 1}px solid ${i === active ? "var(--border-selected)" : "var(--border-subtle)"}`,
                  }}
                >
                  <div className="row">
                    <strong>{q.time}</strong> {q.name}
                    <span className="spacer" />
                    <StatusBadge status={q.status} />
                  </div>
                  <div style={{ marginTop: 6 }}>
                    <Urgency level={q.urgency} />
                  </div>
                </button>
              </li>
            ))}
          </ol>
        </section>

        <section style={{ display: "flex", flexDirection: "column", gap: 16 }} aria-labelledby="pt">
          <div className="row">
            <div>
              <h2 id="pt" className="t-heading-h3">
                {p.name}
              </h2>
              <span className="muted">УБ21051534 · Харшил: Пенициллин · Ээж: Б. Сараа</span>
            </div>
            <span className="spacer" />
            <StatusBadge status={p.status} />
          </div>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 260px", gap: 16 }}>
            <div className="card" style={{ border: "1.5px solid var(--border-brand)" }}>
              <div className="row">
                <strong>AI анхны үнэлгээ · 09:12</strong>
                <span className="spacer" />
                <Urgency level={p.urgency} />
              </div>
              <ul style={{ margin: "12px 0", paddingLeft: 18, lineHeight: "26px" }}>
                <li>Шөнөөс хойш 38.5 халуун</li>
                <li>Идэх бага зэрэг сулдарсан, ус уудаг</li>
                <li>Ханиалга, хамар битүүрэл · 2 өдөр</li>
                <li>Аюултай шинж илрээгүй</li>
              </ul>
              <button className="btn btn-ghost btn-sm" style={{ color: "var(--text-brand)", padding: 0 }}>
                Бүх хариултыг харах <Icon name="arrowRight" size={16} />
              </button>
            </div>
            <div className="card">
              <strong>Өмнөх үзлэг</strong>
              <p className="muted" style={{ margin: "10px 0 2px", fontSize: 12 }}>
                10/20
              </p>
              <p style={{ margin: 0 }}>Амьсгалын дээд замын халдвар · Парацетамол 5 хоног</p>
              <p className="muted" style={{ margin: "10px 0 2px", fontSize: 12 }}>
                10/02
              </p>
              <p style={{ margin: 0 }}>Урьдчилан сэргийлэх үзлэг</p>
            </div>
          </div>
          <div className="field">
            <label htmlFor="note">Эмчийн тэмдэглэл</label>
            <textarea id="note" value={note} onChange={(e) => setNote(e.target.value)} placeholder="Үзлэгийн тэмдэглэл, онош…" aria-invalid={!!error} />
            <span className={`help${error ? " error" : ""}`}>ⓘ {error ?? "Заавал бөглөнө"}</span>
          </div>
          <div className="card">
            <div className="row" style={{ marginBottom: 12 }}>
              <strong className="t-heading-h4">Жор</strong>
              <span className="spacer" />
              <button className="btn btn-ghost btn-sm">
                <Icon name="plus" size={16} /> Эм нэмэх
              </button>
            </div>
            <div style={{ display: "grid", gridTemplateColumns: "repeat(4, 1fr)", gap: 12 }}>
              {[
                ["Эм", "Парацетамол сироп"],
                ["Тун", "5 мл"],
                ["Давтамж", "Өдөрт 3"],
                ["Хугацаа", "5 хоног"],
              ].map(([l, ph]) => (
                <div key={l} className="field">
                  <label htmlFor={l}>{l}</label>
                  <input id={l} placeholder={ph} />
                </div>
              ))}
            </div>
            <p className="help" style={{ marginTop: 8 }}>
              Жор өвчтөний апп-д эмийн сануулга болж очно.
            </p>
          </div>
          <div className="row" style={{ justifyContent: "flex-end" }}>
            <button className="btn btn-secondary" onClick={() => show("Шинжилгээ захиалагдлаа")}>
              Шинжилгээ захиалах
            </button>
            <button className="btn btn-secondary" onClick={() => show("Давтан үзлэг товлогдлоо")}>
              <Icon name="calendar" size={18} /> Давтан үзлэг товлох
            </button>
            <button className="btn btn-primary" onClick={finish}>
              Үзлэг дуусгах
            </button>
          </div>
        </section>
      </div>
      {toast}
    </Page>
  );
}
