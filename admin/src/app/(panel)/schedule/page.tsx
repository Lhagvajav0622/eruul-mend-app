"use client";

import { useEffect, useState } from "react";
import { api, type Doctor } from "@/lib/api";
import { Icon, Modal, Page, useToast } from "@/components/ui";

type Cell = "booked" | "free" | "closed" | "lunch";
const HOURS = ["09:00", "10:00", "11:00", "12:00", "13:00", "14:00", "15:00", "16:00"];
const DAYS = ["Да", "Мя", "Лх", "Пү", "Ба", "Бя", "Ня"];

/** Жишээ хуваарь: 12:00 цайны цаг, амралтын өдөр хаалттай (backend-д хуваарийн API нэмэгдмэгц солино) */
function demoWeek(): Cell[][] {
  return DAYS.map((_, d) =>
    HOURS.map((h, i): Cell => {
      if (h === "12:00") return d >= 5 ? "closed" : "lunch";
      if (d >= 5 && i > 1) return "closed";
      return (d * 7 + i * 3) % 5 === 0 ? "free" : "booked";
    }),
  );
}

const STYLE: Record<Cell, React.CSSProperties> = {
  booked: { background: "var(--bg-info-subtle)", borderLeft: "3px solid var(--bg-brand)" },
  free: { background: "var(--bg-surface)", border: "1px dashed var(--border-strong)", color: "var(--text-brand)", justifyContent: "center", cursor: "pointer" },
  closed: { background: "var(--bg-muted)", color: "var(--text-tertiary)", justifyContent: "center" },
  lunch: { background: "var(--bg-warning-subtle)", color: "var(--text-warning)", justifyContent: "center" },
};

/** A5 Эмчийн хуваарь (+ "Цаг хаах" цонх) - Anujin */
export default function Schedule() {
  const [doctors, setDoctors] = useState<Doctor[]>([]);
  const [doctor, setDoctor] = useState("");
  const [week, setWeek] = useState<Cell[][]>(demoWeek);
  const [closing, setClosing] = useState(false);
  const [toast, show] = useToast();

  useEffect(() => {
    api<Doctor[]>("/api/doctors")
      .then((d) => {
        setDoctors(d);
        setDoctor(d[0]?.id ?? "");
      })
      .catch(() => undefined);
  }, []);

  const monday = new Date();
  monday.setDate(monday.getDate() - ((monday.getDay() + 6) % 7));
  const dates = DAYS.map((_, i) => new Date(monday.getFullYear(), monday.getMonth(), monday.getDate() + i));
  const today = new Date().toDateString();
  const flat = week.flat();
  const doctorName = doctors.find((d) => d.id === doctor)?.name ?? "";

  function toggle(d: number, h: number) {
    setWeek((w) => w.map((col, i) => (i !== d ? col : col.map((c, j) => (j !== h ? c : c === "free" ? "booked" : c)))));
    show("Захиалга нэмэгдлээ");
  }

  return (
    <Page title="Эмчийн хуваарь">
      <div className="row">
        <label className="filter">
          <span>Эмч:</span>
          <select value={doctor} onChange={(e) => setDoctor(e.target.value)}>
            {doctors.map((d) => (
              <option key={d.id} value={d.id}>
                {d.name}
              </option>
            ))}
          </select>
        </label>
        <span className="filter">
          <span>7 хоног:</span>
          <strong>
            {dates[0].getMonth() + 1}/{dates[0].getDate()} – {dates[6].getMonth() + 1}/{dates[6].getDate()}
          </strong>
        </span>
        <span className="spacer" />
        <button className="btn btn-secondary" onClick={() => setClosing(true)}>
          <Icon name="lock" size={18} /> Цаг хаах
        </button>
        <button className="btn btn-primary" onClick={() => show("Цаг нэмэгдлээ")}>
          <Icon name="plus" size={18} /> Цаг нэмэх
        </button>
      </div>

      <div className="card" style={{ padding: 0, overflow: "auto" }}>
        <table style={{ width: "100%", borderCollapse: "separate", borderSpacing: 6 }} aria-label={`${doctorName} — 7 хоногийн хуваарь`}>
          <thead>
            <tr>
              <th scope="col" />
              {dates.map((d, i) => (
                <th key={i} scope="col" style={{ padding: 8, fontWeight: 500 }}>
                  {DAYS[i]}{" "}
                  <span
                    style={
                      d.toDateString() === today
                        ? { background: "var(--bg-brand)", color: "var(--text-on-brand)", borderRadius: 999, padding: "2px 8px" }
                        : { fontWeight: 700 }
                    }
                  >
                    {d.getDate()}
                  </span>
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {HOURS.map((h, hi) => (
              <tr key={h}>
                <th scope="row" className="muted" style={{ fontWeight: 400, padding: "0 8px" }}>
                  {h}
                </th>
                {week.map((col, di) => {
                  const c = col[hi];
                  return (
                    <td key={di} style={{ padding: 0 }}>
                      <button
                        type="button"
                        disabled={c !== "free"}
                        onClick={() => toggle(di, hi)}
                        style={{ display: "flex", alignItems: "center", gap: 6, width: "100%", minHeight: 48, padding: "6px 8px", borderRadius: 8, border: 0, textAlign: "left", font: "inherit", ...STYLE[c] }}
                      >
                        {c === "booked" && (
                          <span>
                            <strong style={{ display: "block", fontSize: 12 }}>Ц. Номин</strong>
                            <span style={{ fontSize: 12 }}>Захиалгатай</span>
                          </span>
                        )}
                        {c === "free" && (
                          <>
                            <Icon name="plus" size={14} /> Сул
                          </>
                        )}
                        {c === "closed" && "Хаалттай"}
                        {c === "lunch" && "Цайны цаг"}
                      </button>
                    </td>
                  );
                })}
              </tr>
            ))}
          </tbody>
        </table>
        <div className="row" style={{ padding: "12px 16px", borderTop: "1px solid var(--border-subtle)", fontSize: 12 }}>
          {(["booked", "free", "closed", "lunch"] as Cell[]).map((c) => (
            <span key={c} className="row" style={{ gap: 6 }}>
              <i style={{ width: 14, height: 14, borderRadius: 4, display: "inline-block", ...STYLE[c], borderLeft: undefined }} />
              {{ booked: "Захиалгатай", free: "Сул (апп-д харагдана)", closed: "Хаалттай / амралт", lunch: "Цайны цаг" }[c]}
            </span>
          ))}
          <span className="spacer" />
          <span className="muted">
            Нийт {flat.filter((c) => c !== "closed" && c !== "lunch").length} цаг · {flat.filter((c) => c === "booked").length} захиалгатай · {flat.filter((c) => c === "free").length} сул
          </span>
        </div>
      </div>

      {closing && (
        <Modal
          title="Цаг хаах"
          onClose={() => setClosing(false)}
          footer={
            <>
              <span className="spacer" />
              <button className="btn btn-ghost" onClick={() => setClosing(false)}>
                Болих
              </button>
              <button
                className="btn btn-primary"
                onClick={() => {
                  setClosing(false);
                  show("Цаг хаагдлаа");
                }}
              >
                Хаах
              </button>
            </>
          }
        >
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 16 }}>
            <div className="field">
              <label htmlFor="cd">Огноо</label>
              <input id="cd" type="date" />
            </div>
            <div className="field">
              <label htmlFor="cf">Эхлэх</label>
              <input id="cf" type="time" defaultValue="15:00" />
            </div>
            <div className="field">
              <label htmlFor="ct">Дуусах</label>
              <input id="ct" type="time" defaultValue="17:00" />
            </div>
          </div>
          <div className="field">
            <label htmlFor="cr">Шалтгаан</label>
            <input id="cr" placeholder="Сургалт, чөлөө…" />
          </div>
          <p className="help">ⓘ Энэ хугацаанд захиалга байвал өвчтөнд SMS очно.</p>
        </Modal>
      )}
      {toast}
    </Page>
  );
}
