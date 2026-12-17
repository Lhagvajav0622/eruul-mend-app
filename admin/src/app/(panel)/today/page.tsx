"use client";

import { useEffect, useState } from "react";
import { api, type AdminAppointment, type PatientDetail } from "@/lib/api";
import { Icon, Page, StatusBadge, Urgency, hhmm, mmdd, todayIso, useToast } from "@/components/ui";

const FREQ: Record<string, string[]> = { "1": ["08:00"], "2": ["08:00", "20:00"], "3": ["08:00", "14:00", "20:00"] };
const EMPTY_RX = { name: "", strength: "", freq: "2", days: "5" };

/** A10 Эмч · Өнөөдрийн үзлэг (+ "Үзлэг дуусгах") - Anujin */
export default function Today() {
  const [queue, setQueue] = useState<AdminAppointment[]>();
  const [activeId, setActiveId] = useState<string>();
  const [history, setHistory] = useState<PatientDetail>();
  const [note, setNote] = useState("");
  const [rx, setRx] = useState(EMPTY_RX);
  const [error, setError] = useState<string>();
  const [loadError, setLoadError] = useState<string>();
  const [busy, setBusy] = useState(false);
  const [toast, show] = useToast();
  const now = new Date();

  const load = () =>
    api<AdminAppointment[]>(`/api/admin/appointments?date=${todayIso()}`)
      .then((rows) => {
        const q = rows.filter((r) => r.status !== "CANCELLED");
        setQueue(q);
        setActiveId((cur) => cur ?? (q.find((r) => r.status === "ARRIVED") ?? q.find((r) => r.status !== "COMPLETED") ?? q[0])?.id);
      })
      .catch((e) => setLoadError(e.message));
  useEffect(() => void load(), []);

  const p = queue?.find((q) => q.id === activeId);

  useEffect(() => {
    setHistory(undefined);
    setNote(p?.doctorNote ?? "");
    setRx(EMPTY_RX);
    setError(undefined);
    if (p) api<PatientDetail>(`/api/admin/patients/${p.patient.id}`).then(setHistory).catch(() => undefined);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [activeId]);

  async function setStatus(status: AdminAppointment["status"], msg: string) {
    if (!p) return;
    await api(`/api/admin/appointments/${p.id}`, { method: "PATCH", json: { status } });
    show(msg);
    load();
  }

  async function finish() {
    if (!p) return;
    if (!note.trim()) return setError("Заавал бөглөнө");
    setError(undefined);
    setBusy(true);
    try {
      if (rx.name.trim()) {
        const endDate = new Date(Date.now() + Number(rx.days || 1) * 86_400_000).toISOString();
        await api(`/api/admin/patients/${p.patient.id}/medications`, {
          method: "POST",
          json: { name: rx.name.trim(), form: "TABLET", strength: rx.strength.trim() || undefined, times: FREQ[rx.freq], endDate },
        });
      }
      await api(`/api/admin/appointments/${p.id}`, { method: "PATCH", json: { status: "COMPLETED", doctorNote: note.trim() } });
      show(rx.name.trim() ? "Үзлэг дууслаа, жор илгээгдлээ" : "Үзлэг дууслаа");
      const next = queue?.find((q) => q.id !== p.id && q.status !== "COMPLETED" && q.status !== "NO_SHOW");
      setActiveId(next?.id ?? p.id);
      load();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Алдаа гарлаа");
    } finally {
      setBusy(false);
    }
  }

  const past = history?.visits.filter((v) => v.id !== p?.id && v.status === "COMPLETED").slice(0, 3) ?? [];
  const sub = p
    ? [
        p.patient.registerNo,
        p.patient.allergies?.length ? `Харшил: ${p.patient.allergies.join(", ")}` : null,
        p.familyMember ? `${p.familyMember.relation}: ${p.familyMember.name}` : null,
        p.patient.phone,
      ]
        .filter(Boolean)
        .join(" · ")
    : "";

  return (
    <Page title={`Өнөөдрийн үзлэг · ${now.getMonth() + 1}/${now.getDate()}`}>
      {loadError && <p className="help error" role="alert">⚠ {loadError}</p>}
      <div style={{ display: "grid", gridTemplateColumns: "300px minmax(0, 1fr)", gap: 20, alignItems: "start" }}>
        <section className="card" aria-labelledby="q">
          <h2 id="q" className="t-heading-h4" style={{ marginBottom: 12 }}>
            Дараалал · {queue?.length ?? 0} өвчтөн
          </h2>
          {queue?.length === 0 && <p className="muted">Өнөөдөр захиалга алга</p>}
          <ol style={{ listStyle: "none", margin: 0, padding: 0, display: "flex", flexDirection: "column", gap: 8 }}>
            {queue?.map((q) => (
              <li key={q.id}>
                <button
                  type="button"
                  onClick={() => setActiveId(q.id)}
                  aria-current={q.id === activeId ? "true" : undefined}
                  style={{
                    width: "100%",
                    textAlign: "left",
                    padding: 12,
                    borderRadius: 12,
                    cursor: "pointer",
                    font: "inherit",
                    background: q.id === activeId ? "var(--bg-selected)" : "var(--bg-surface)",
                    border: `${q.id === activeId ? 2 : 1}px solid ${q.id === activeId ? "var(--border-selected)" : "var(--border-subtle)"}`,
                  }}
                >
                  <div className="row">
                    <strong>{hhmm(q.startsAt)}</strong> {q.familyMember?.name ?? q.patient.name ?? q.patient.phone}
                    <span className="spacer" />
                    <StatusBadge status={q.status} />
                  </div>
                  <div style={{ marginTop: 6 }}>
                    <Urgency level={q.assessment?.urgency} />
                  </div>
                </button>
              </li>
            ))}
          </ol>
        </section>

        {p ? (
          <section style={{ display: "flex", flexDirection: "column", gap: 16 }} aria-labelledby="pt">
            <div className="row">
              <div>
                <h2 id="pt" className="t-heading-h3">
                  {p.familyMember?.name ?? p.patient.name ?? p.patient.phone}
                </h2>
                <span className="muted">{sub}</span>
              </div>
              <span className="spacer" />
              {(p.status === "CONFIRMED" || p.status === "PENDING") && (
                <>
                  <button className="btn btn-secondary btn-sm" onClick={() => setStatus("NO_SHOW", "Ирээгүй гэж тэмдэглэлээ")}>
                    Ирээгүй
                  </button>
                  <button className="btn btn-secondary btn-sm" onClick={() => setStatus("ARRIVED", "Ирсэн гэж тэмдэглэлээ")}>
                    Ирсэн
                  </button>
                </>
              )}
              <StatusBadge status={p.status} />
            </div>
            <div style={{ display: "grid", gridTemplateColumns: "1fr 260px", gap: 16 }}>
              <div className="card" style={{ border: "1.5px solid var(--border-brand)" }}>
                <div className="row">
                  <strong>{p.assessment ? "AI анхны үнэлгээ" : "Ирсэн шалтгаан"}</strong>
                  <span className="spacer" />
                  <Urgency level={p.assessment?.urgency} />
                </div>
                {p.assessment?.ai?.summary && <p style={{ margin: "12px 0 0" }}>{p.assessment.ai.summary}</p>}
                <ul style={{ margin: "12px 0 0", paddingLeft: 18, lineHeight: "26px" }}>
                  {p.reason && <li>{p.reason}</li>}
                  {p.assessment?.reasons?.map((r) => <li key={r}>{r}</li>)}
                  {!p.reason && !p.assessment?.reasons?.length && <li className="muted">Мэдээлэл алга</li>}
                </ul>
              </div>
              <div className="card">
                <strong>Өмнөх үзлэг</strong>
                {!past.length && <p className="muted">Өмнө үзүүлээгүй</p>}
                {past.map((v) => (
                  <div key={v.id}>
                    <p className="muted" style={{ margin: "10px 0 2px", fontSize: 12 }}>
                      {mmdd(v.startsAt)} · {v.doctor.department.nameMn}
                    </p>
                    <p style={{ margin: 0 }}>{v.doctorNote ?? v.reason ?? "—"}</p>
                  </div>
                ))}
              </div>
            </div>
            <div className="field">
              <label htmlFor="note">Эмчийн тэмдэглэл</label>
              <textarea id="note" value={note} onChange={(e) => setNote(e.target.value)} placeholder="Үзлэгийн тэмдэглэл, онош…" aria-invalid={!!error} />
              <span className={`help${error ? " error" : ""}`}>ⓘ {error ?? "Заавал бөглөнө"}</span>
            </div>
            <div className="card">
              <strong className="t-heading-h4">Жор</strong>
              <div style={{ display: "grid", gridTemplateColumns: "2fr 1fr 1fr 1fr", gap: 12, marginTop: 12 }}>
                <div className="field">
                  <label htmlFor="rx-name">Эм</label>
                  <input id="rx-name" value={rx.name} onChange={(e) => setRx({ ...rx, name: e.target.value })} placeholder="Парацетамол" />
                </div>
                <div className="field">
                  <label htmlFor="rx-dose">Тун</label>
                  <input id="rx-dose" value={rx.strength} onChange={(e) => setRx({ ...rx, strength: e.target.value })} placeholder="500 мг" />
                </div>
                <div className="field">
                  <label htmlFor="rx-freq">Давтамж</label>
                  <select id="rx-freq" value={rx.freq} onChange={(e) => setRx({ ...rx, freq: e.target.value })}>
                    <option value="1">Өдөрт 1</option>
                    <option value="2">Өдөрт 2</option>
                    <option value="3">Өдөрт 3</option>
                  </select>
                </div>
                <div className="field">
                  <label htmlFor="rx-days">Хоног</label>
                  <input id="rx-days" type="number" min={1} max={90} value={rx.days} onChange={(e) => setRx({ ...rx, days: e.target.value })} />
                </div>
              </div>
              <p className="help" style={{ marginTop: 8 }}>
                Жор өвчтөний апп-д эмийн сануулга болж очно. Хоосон орхивол жор бичихгүй.
              </p>
            </div>
            <div className="row" style={{ justifyContent: "flex-end" }}>
              <button className="btn btn-primary" onClick={finish} disabled={busy || p.status === "COMPLETED"}>
                {p.status === "COMPLETED" ? "Үзлэг дууссан" : "Үзлэг дуусгах"}
              </button>
            </div>
          </section>
        ) : (
          <section className="card muted">{queue ? "Өвчтөн сонгоно уу" : "Ачаалж байна…"}</section>
        )}
      </div>
      {toast}
    </Page>
  );
}
