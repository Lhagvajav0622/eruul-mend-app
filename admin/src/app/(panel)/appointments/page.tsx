"use client";

import { useCallback, useEffect, useState } from "react";
import { api, type AdminAppointment, type AppointmentStatus } from "@/lib/api";
import { STATUS_LABEL, URGENCY_LABEL } from "@/lib/i18n";

const today = () => new Date(Date.now() + 8 * 3600_000).toISOString().slice(0, 10);
const time = (iso: string) => new Date(iso).toLocaleTimeString("mn-MN", { hour: "2-digit", minute: "2-digit", timeZone: "Asia/Ulaanbaatar" });

/** A3 Цаг захиалгууд — ажилладаг ЖИШЭЭ (шүүлтүүр + хүснэгт + төлөв солих). TODO(Anujin): Figma A3-ийн дагуу шүүлтүүр, drawer (A4). */
export default function Appointments() {
  const [date, setDate] = useState(today());
  const [status, setStatus] = useState("");
  const [rows, setRows] = useState<AdminAppointment[]>([]);
  const [error, setError] = useState<string>();

  const load = useCallback(() => {
    const q = new URLSearchParams({ date, ...(status ? { status } : {}) });
    api<AdminAppointment[]>(`/api/admin/appointments?${q}`).then(setRows).catch((e) => setError(e.message));
  }, [date, status]);

  useEffect(load, [load]);

  async function setRowStatus(id: string, s: AppointmentStatus) {
    await api(`/api/admin/appointments/${id}`, { method: "PATCH", json: { status: s } });
    load();
  }

  return (
    <>
      <h1 className="page-title t-heading-h2">Цаг захиалгууд</h1>
      <div style={{ display: "flex", gap: 12, marginBottom: 16 }}>
        <div className="field">
          <label htmlFor="date">Огноо</label>
          <input id="date" type="date" value={date} onChange={(e) => setDate(e.target.value)} />
        </div>
        <div className="field">
          <label htmlFor="status">Төлөв</label>
          <select id="status" value={status} onChange={(e) => setStatus(e.target.value)}>
            <option value="">Бүгд</option>
            {Object.entries(STATUS_LABEL).map(([v, l]) => (
              <option key={v} value={v}>
                {l}
              </option>
            ))}
          </select>
        </div>
      </div>
      {error && <p className="help error" role="alert">⚠ {error}</p>}
      <table className="data">
        <caption className="muted" style={{ textAlign: "left", padding: 8 }}>
          {rows.length} захиалга
        </caption>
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
          {rows.map((r) => (
            <tr key={r.id}>
              <td>{time(r.startsAt)}</td>
              <td title={r.patient.name ?? ""}>
                <strong>{r.patient.name ?? r.patient.phone}</strong>
                <div className="muted">{r.patient.registerNo}</div>
              </td>
              <td title={r.doctor.name}>
                {r.doctor.department.nameMn} · {r.doctor.name}
              </td>
              <td>{r.assessment?.urgency ? URGENCY_LABEL[r.assessment.urgency] : "—"}</td>
              <td>
                <span className="badge" style={{ background: "var(--status-confirmed-bg)", color: "var(--status-confirmed-text)" }}>
                  {STATUS_LABEL[r.status]}
                </span>
              </td>
              <td>
                {r.status === "CONFIRMED" && (
                  <button className="btn btn-secondary" onClick={() => setRowStatus(r.id, "ARRIVED")}>
                    Ирсэн
                  </button>
                )}
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </>
  );
}
