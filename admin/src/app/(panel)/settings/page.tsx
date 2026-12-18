"use client";

import { useCallback, useEffect, useState } from "react";
import { api, type Staff } from "@/lib/api";
import { Avatar, Icon, Modal, Page, mmdd, useToast } from "@/components/ui";

const ROLE: Record<Staff["role"], string> = { ADMIN: "Админ / Ресепшн", DOCTOR: "Эмч" };
// ✓ = эрхтэй, - = эрхгүй
const RIGHTS = [
  ["Захиалга харах, ирсэн гэж тэмдэглэх", "✓", "✓"],
  ["Захиалга нэмэх, цуцлах, шилжүүлэх", "✓", "✓"],
  ["Хуваарь харах, цаг хаах", "✓", "✓"],
  ["Өвчтөн, AI үнэлгээ, жор", "✓", "✓"],
  ["Эмч нэмэх, засах", "✓", "—"],
  ["Ажилтан нэмэх, хасах", "✓", "—"],
  ["Тайлан харах", "✓", "—"],
];

/** A12 Тохиргоо: ажилтан ба эрх - Anujin */
export default function Settings() {
  const [staff, setStaff] = useState<Staff[]>();
  const [inviting, setInviting] = useState(false);
  const [error, setError] = useState<string>();
  const [toast, show] = useToast();

  const load = useCallback(() => {
    api<Staff[]>("/api/admin/staff")
      .then(setStaff)
      .catch((e) => setError(e.message));
  }, []);
  useEffect(load, [load]);

  async function remove(s: Staff) {
    try {
      await api(`/api/admin/staff/${s.id}`, { method: "DELETE" });
      show(`${s.name ?? s.phone} эрхгүй боллоо`);
      load();
    } catch (e) {
      show(e instanceof Error ? e.message : "Алдаа гарлаа");
    }
  }

  return (
    <Page title="Тохиргоо">
      <div style={{ display: "flex", flexDirection: "column", gap: 16, maxWidth: 960 }}>
        <div className="row">
          <h2 className="t-heading-h4">Ажилтан ба эрх</h2>
          <span className="spacer" />
          <button className="btn btn-primary" onClick={() => setInviting(true)}>
            <Icon name="plus" size={18} /> Ажилтан нэмэх
          </button>
        </div>
        <p className="muted">Ажилтан өөрийн утасны дугаараар нэвтэрнэ. Нэмсний дараа тэр дугаараар нэвтрэхэд энэ самбар нээгдэнэ.</p>
        {error && <p className="help error" role="alert">⚠ {error}</p>}
        <table className="data">
          <thead>
            <tr>
              <th scope="col">Нэр</th>
              <th scope="col">Үүрэг</th>
              <th scope="col">Утас</th>
              <th scope="col">Нэмсэн</th>
              <th scope="col">Үйлдэл</th>
            </tr>
          </thead>
          <tbody>
            {!staff && !error && (
              <tr>
                <td colSpan={5} className="muted">Ачаалж байна…</td>
              </tr>
            )}
            {staff?.map((s) => (
              <tr key={s.id}>
                <td>
                  <div className="row" style={{ gap: 10 }}>
                    <Avatar name={s.name ?? s.phone} />
                    <strong>{s.name ?? "—"}</strong>
                  </div>
                </td>
                <td>{ROLE[s.role]}</td>
                <td>{s.phone}</td>
                <td>{mmdd(s.createdAt)}</td>
                <td>
                  <button className="btn btn-ghost btn-sm" onClick={() => remove(s)}>
                    Эрх хасах
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        <h2 className="t-heading-h4">Эрхийн тохиргоо</h2>
        <table className="data">
          <thead>
            <tr>
              <th scope="col">Үйлдэл</th>
              <th scope="col">Админ / Ресепшн</th>
              <th scope="col">Эмч</th>
            </tr>
          </thead>
          <tbody>
            {RIGHTS.map(([a, ...cells]) => (
              <tr key={a}>
                <td>{a}</td>
                {cells.map((c, i) => (
                  <td key={i} style={{ color: c === "✓" ? "var(--text-success)" : undefined }}>
                    {c === "✓" ? <Icon name="check" size={18} label="Эрхтэй" /> : <span aria-label="Эрхгүй">—</span>}
                  </td>
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      {inviting && (
        <Invite
          onClose={() => setInviting(false)}
          onDone={() => {
            setInviting(false);
            show("Ажилтан нэмэгдлээ");
            load();
          }}
        />
      )}
      {toast}
    </Page>
  );
}

function Invite({ onClose, onDone }: { onClose: () => void; onDone: () => void }) {
  const [f, setF] = useState<{ phone: string; name: string; role: Staff["role"] }>({ phone: "", name: "", role: "ADMIN" });
  const [error, setError] = useState<string>();
  async function save() {
    try {
      await api("/api/admin/staff", { method: "POST", json: { ...f, name: f.name || undefined } });
      onDone();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Алдаа гарлаа");
    }
  }
  return (
    <Modal
      title="Ажилтан нэмэх"
      onClose={onClose}
      footer={
        <>
          <span className="spacer" />
          <button className="btn btn-ghost" onClick={onClose}>
            Болих
          </button>
          <button className="btn btn-primary" onClick={save}>
            Нэмэх
          </button>
        </>
      }
    >
      {error && <p className="help error" role="alert">⚠ {error}</p>}
      <div className="field">
        <label htmlFor="ph">Утасны дугаар</label>
        <input id="ph" inputMode="tel" value={f.phone} onChange={(e) => setF({ ...f, phone: e.target.value })} placeholder="9911 2233" />
      </div>
      <div className="field">
        <label htmlFor="nm">Нэр</label>
        <input id="nm" value={f.name} onChange={(e) => setF({ ...f, name: e.target.value })} />
      </div>
      <div className="field">
        <label htmlFor="ro">Үүрэг</label>
        <select id="ro" value={f.role} onChange={(e) => setF({ ...f, role: e.target.value as Staff["role"] })}>
          <option value="ADMIN">Админ / Ресепшн</option>
          <option value="DOCTOR">Эмч</option>
        </select>
      </div>
    </Modal>
  );
}
