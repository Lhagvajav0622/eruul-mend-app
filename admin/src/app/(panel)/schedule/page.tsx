"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import { api, type Doctor, type Schedule, type ScheduleSlot } from "@/lib/api";
import { Icon, Modal, Page, hhmm, todayIso, useToast } from "@/components/ui";
import { BookSlot } from "@/components/BookSlot";

type Cell = ScheduleSlot["state"] | "off";
const DAYS = ["Да", "Мя", "Лх", "Пү", "Ба", "Бя", "Ня"];

const STYLE: Record<Cell, React.CSSProperties> = {
  booked: { background: "var(--bg-info-subtle)", borderLeft: "3px solid var(--bg-brand)" },
  free: { background: "var(--bg-surface)", border: "1px dashed var(--border-strong)", color: "var(--text-brand)", justifyContent: "center", cursor: "pointer" },
  blocked: { background: "var(--bg-warning-subtle)", color: "var(--text-warning)", justifyContent: "center", cursor: "pointer" },
  past: { background: "var(--bg-subtle)", color: "var(--text-tertiary)", justifyContent: "center" },
  off: { background: "var(--bg-muted)", color: "var(--text-tertiary)", justifyContent: "center" },
};

const addDays = (iso: string, n: number) => {
  const d = new Date(`${iso}T12:00:00+08:00`);
  d.setUTCDate(d.getUTCDate() + n);
  return d.toISOString().slice(0, 10);
};

/** A5 Эмчийн хуваарь (+ "Цаг хаах", ресепшнээс цаг авах) - Anujin */
export default function Schedule() {
  const [doctors, setDoctors] = useState<Doctor[]>([]);
  const [doctor, setDoctor] = useState("");
  const [from, setFrom] = useState(todayIso());
  const [data, setData] = useState<Schedule>();
  const [closing, setClosing] = useState(false);
  const [booking, setBooking] = useState<string>();
  const [error, setError] = useState<string>();
  const [toast, show] = useToast();

  useEffect(() => {
    api<{ doctors: Doctor[] }>("/api/admin/doctors")
      .then((d) => {
        setDoctors(d.doctors);
        setDoctor(d.doctors[0]?.id ?? "");
      })
      .catch((e) => setError(e.message));
  }, []);

  const load = useCallback(() => {
    if (!doctor) return;
    api<Schedule>(`/api/admin/schedule?doctorId=${doctor}&from=${from}`)
      .then((s) => {
        setData(s);
        setError(undefined);
      })
      .catch((e) => setError(e.message));
  }, [doctor, from]);
  useEffect(load, [load]);

  // Мөр: тухайн эмчийн өдрийн цагууд (ажилладаг өдрүүдийн хамгийн урт жагсаалтаас)
  const times = useMemo(() => {
    const longest = data?.days.reduce((a, d) => (d.slots.length > a.length ? d.slots : a), [] as ScheduleSlot[]) ?? [];
    return longest.map((s) => hhmm(s.startsAt));
  }, [data]);

  const all = data?.days.flatMap((d) => d.slots) ?? [];
  const today = todayIso();

  async function unblock(id: string) {
    await api(`/api/admin/schedule-blocks/${id}`, { method: "DELETE" });
    show("Цаг нээгдлээ");
    load();
  }

  return (
    <Page title="Эмчийн хуваарь">
      <div className="row" style={{ flexWrap: "wrap" }}>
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
        <div className="row" style={{ gap: 4 }}>
          <button className="btn btn-ghost btn-sm" aria-label="Өмнөх 7 хоног" onClick={() => setFrom(addDays(data?.from ?? from, -7))}>
            ‹
          </button>
          <strong>
            {data ? `${data.from.slice(5).replace("-", "/")} – ${addDays(data.from, 6).slice(5).replace("-", "/")}` : "…"}
          </strong>
          <button className="btn btn-ghost btn-sm" aria-label="Дараагийн 7 хоног" onClick={() => setFrom(addDays(data?.from ?? from, 7))}>
            ›
          </button>
          <button className="btn btn-ghost btn-sm" onClick={() => setFrom(todayIso())}>
            Энэ 7 хоног
          </button>
        </div>
        <span className="spacer" />
        <button className="btn btn-secondary" onClick={() => setClosing(true)} disabled={!doctor}>
          <Icon name="lock" size={18} /> Цаг хаах
        </button>
      </div>
      {error && <p className="help error" role="alert">⚠ {error}</p>}

      <div className="card" style={{ padding: 0, overflow: "auto" }}>
        <table style={{ width: "100%", borderCollapse: "separate", borderSpacing: 6 }} aria-label={`${data?.doctor.name ?? ""} - 7 хоногийн хуваарь`}>
          <thead>
            <tr>
              <th scope="col" />
              {data?.days.map((d, i) => (
                <th key={d.date} scope="col" style={{ padding: 8, fontWeight: 500 }}>
                  {DAYS[i]}{" "}
                  <span
                    style={
                      d.date === today
                        ? { background: "var(--bg-brand)", color: "var(--text-on-brand)", borderRadius: 999, padding: "2px 8px" }
                        : { fontWeight: 700 }
                    }
                  >
                    {Number(d.date.slice(8))}
                  </span>
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {times.map((t, ti) => (
              <tr key={t}>
                <th scope="row" className="muted" style={{ fontWeight: 400, padding: "0 8px" }}>
                  {t}
                </th>
                {data?.days.map((d) => {
                  const s = d.slots.find((x) => hhmm(x.startsAt) === t);
                  const c: Cell = s?.state ?? "off";
                  return (
                    <td key={d.date + ti} style={{ padding: 0 }}>
                      <button
                        type="button"
                        disabled={c !== "free" && c !== "blocked"}
                        title={c === "blocked" ? "Дарж буцааж нээнэ" : c === "free" ? "Дарж цаг авна" : undefined}
                        onClick={() => {
                          if (c === "free" && s) setBooking(s.startsAt);
                          if (c === "blocked" && s?.blockId) unblock(s.blockId);
                        }}
                        style={{ display: "flex", alignItems: "center", gap: 6, width: "100%", minHeight: 44, padding: "6px 8px", borderRadius: 8, border: 0, textAlign: "left", font: "inherit", ...STYLE[c] }}
                      >
                        {c === "booked" && (
                          <span>
                            <strong style={{ display: "block", fontSize: 12 }}>{s?.patient ?? "Өвчтөн"}</strong>
                            <span style={{ fontSize: 12 }}>Захиалгатай</span>
                          </span>
                        )}
                        {c === "free" && (
                          <>
                            <Icon name="plus" size={14} /> Сул
                          </>
                        )}
                        {c === "blocked" && "Хаасан"}
                        {c === "past" && "—"}
                        {c === "off" && (d.working ? "" : "Амралт")}
                      </button>
                    </td>
                  );
                })}
              </tr>
            ))}
            {data && !times.length && (
              <tr>
                <td colSpan={8} className="muted" style={{ padding: 16 }}>
                  Энэ эмчид ажлын цаг тохируулаагүй байна
                </td>
              </tr>
            )}
          </tbody>
        </table>
        <div className="row" style={{ padding: "12px 16px", borderTop: "1px solid var(--border-subtle)", fontSize: 12, flexWrap: "wrap" }}>
          {(["booked", "free", "blocked", "off"] as Cell[]).map((c) => (
            <span key={c} className="row" style={{ gap: 6 }}>
              <i style={{ width: 14, height: 14, borderRadius: 4, display: "inline-block", ...STYLE[c], borderLeft: undefined }} />
              {{ booked: "Захиалгатай", free: "Сул (апп-д харагдана)", blocked: "Хаасан (дарж нээнэ)", off: "Амралт", past: "" }[c]}
            </span>
          ))}
          <span className="spacer" />
          <span className="muted">
            Нийт {all.filter((s) => s.state !== "past").length} цаг · {all.filter((s) => s.state === "booked").length} захиалгатай · {all.filter((s) => s.state === "free").length} сул
          </span>
        </div>
      </div>

      {closing && data && (
        <CloseSlots
          doctorId={data.doctor.id}
          defaultDate={from < today ? today : from}
          onClose={() => setClosing(false)}
          onDone={() => {
            setClosing(false);
            show("Цаг хаагдлаа. Энэ хугацаанд апп-д сул цаг харагдахгүй");
            load();
          }}
        />
      )}
      {booking && data && (
        <BookSlot
          doctorId={data.doctor.id}
          doctorName={data.doctor.name}
          startsAt={booking}
          onClose={() => setBooking(undefined)}
          onDone={() => {
            setBooking(undefined);
            show("Захиалга нэмэгдлээ");
            load();
          }}
        />
      )}
      {toast}
    </Page>
  );
}

function CloseSlots({ doctorId, defaultDate, onClose, onDone }: { doctorId: string; defaultDate: string; onClose: () => void; onDone: () => void }) {
  const [f, setF] = useState({ date: defaultDate, from: "15:00", to: "17:00", reason: "" });
  const [error, setError] = useState<string>();
  async function save() {
    try {
      await api("/api/admin/schedule-blocks", { method: "POST", json: { doctorId, ...f, reason: f.reason || undefined } });
      onDone();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Алдаа гарлаа");
    }
  }
  return (
    <Modal
      title="Цаг хаах"
      onClose={onClose}
      footer={
        <>
          <span className="spacer" />
          <button className="btn btn-ghost" onClick={onClose}>
            Болих
          </button>
          <button className="btn btn-primary" onClick={save}>
            Хаах
          </button>
        </>
      }
    >
      {error && <p className="help error" role="alert">⚠ {error}</p>}
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 16 }}>
        <div className="field">
          <label htmlFor="cd">Огноо</label>
          <input id="cd" type="date" value={f.date} onChange={(e) => setF({ ...f, date: e.target.value })} />
        </div>
        <div className="field">
          <label htmlFor="cf">Эхлэх</label>
          <input id="cf" type="time" value={f.from} onChange={(e) => setF({ ...f, from: e.target.value })} />
        </div>
        <div className="field">
          <label htmlFor="ct">Дуусах</label>
          <input id="ct" type="time" value={f.to} onChange={(e) => setF({ ...f, to: e.target.value })} />
        </div>
      </div>
      <div className="field">
        <label htmlFor="cr">Шалтгаан</label>
        <input id="cr" value={f.reason} onChange={(e) => setF({ ...f, reason: e.target.value })} placeholder="Сургалт, чөлөө…" />
      </div>
      <p className="help">ⓘ Энэ хугацаанд аль хэдийн авсан захиалга хэвээр үлдэнэ. Шаардлагатай бол "Цаг захиалгууд" хэсгээс шилжүүлнэ үү.</p>
    </Modal>
  );
}
