"use client";

import { useState } from "react";
import { api } from "@/lib/api";
import { Modal, hhmm } from "@/components/ui";

/** Сул цаг дээр дарж ресепшнээс цаг авах */
export function BookSlot({
  doctorId,
  doctorName,
  startsAt,
  onClose,
  onDone,
}: {
  doctorId: string;
  doctorName: string;
  startsAt: string;
  onClose: () => void;
  onDone: () => void;
}) {
  const [f, setF] = useState({ phone: "", name: "", reason: "" });
  const [error, setError] = useState<string>();
  const date = new Date(new Date(startsAt).getTime() + 8 * 3600_000).toISOString().slice(0, 10);
  async function save() {
    try {
      await api("/api/admin/appointments", {
        method: "POST",
        json: { doctorId, date, time: hhmm(startsAt), phone: f.phone, name: f.name || undefined, reason: f.reason || undefined },
      });
      onDone();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Алдаа гарлаа");
    }
  }
  return (
    <Modal
      title={`Цаг авах · ${doctorName} · ${date.slice(5).replace("-", "/")} ${hhmm(startsAt)}`}
      onClose={onClose}
      footer={
        <>
          <span className="spacer" />
          <button className="btn btn-ghost" onClick={onClose}>
            Болих
          </button>
          <button className="btn btn-primary" onClick={save}>
            Хадгалах
          </button>
        </>
      }
    >
      {error && <p className="help error" role="alert">⚠ {error}</p>}
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 16 }}>
        <div className="field">
          <label htmlFor="bp">Утасны дугаар</label>
          <input id="bp" inputMode="tel" value={f.phone} onChange={(e) => setF({ ...f, phone: e.target.value })} placeholder="8811 2233" />
        </div>
        <div className="field">
          <label htmlFor="bn">Нэр (шинэ өвчтөн бол)</label>
          <input id="bn" value={f.name} onChange={(e) => setF({ ...f, name: e.target.value })} />
        </div>
      </div>
      <div className="field">
        <label htmlFor="br">Шалтгаан</label>
        <textarea id="br" value={f.reason} onChange={(e) => setF({ ...f, reason: e.target.value })} placeholder="Халуурах, толгой өвдөх…" />
      </div>
    </Modal>
  );
}
