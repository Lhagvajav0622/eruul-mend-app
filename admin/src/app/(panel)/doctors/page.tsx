"use client";

import { useCallback, useEffect, useState } from "react";
import { api, type AdminDoctor, type AdminDoctors } from "@/lib/api";
import { Avatar, Icon, Modal, Page, Switch, money, useToast } from "@/components/ui";

const DAYS = ["Да", "Мя", "Лх", "Пү", "Ба", "Бя", "Ня"];

/** "1,2,3,4,5" -> "Да–Ба" */
function daysLabel(days: number[]) {
  const s = [...days].sort((a, b) => a - b);
  const consecutive = s.every((d, i) => i === 0 || d === s[i - 1] + 1);
  if (consecutive && s.length > 2) return `${DAYS[s[0] - 1]}–${DAYS[s[s.length - 1] - 1]}`;
  return s.map((d) => DAYS[d - 1]).join(", ");
}

/** A6 Эмч нар + A7 Эмч нэмэх, засах (modal) - Anujin */
export default function Doctors() {
  const [data, setData] = useState<AdminDoctors>();
  const [dep, setDep] = useState("");
  const [editing, setEditing] = useState<AdminDoctor | "new">();
  const [error, setError] = useState<string>();
  const [toast, show] = useToast();

  const load = useCallback(() => {
    api<AdminDoctors>("/api/admin/doctors")
      .then(setData)
      .catch((e) => setError(e.message));
  }, []);
  useEffect(load, [load]);

  async function toggle(d: AdminDoctor, v: boolean) {
    setData((cur) => cur && { ...cur, doctors: cur.doctors.map((x) => (x.id === d.id ? { ...x, visibleInApp: v } : x)) });
    try {
      await api(`/api/admin/doctors/${d.id}`, { method: "PATCH", json: { visibleInApp: v } });
      show(v ? "Апп-д харагдана" : "Апп-аас нуулаа");
    } catch (e) {
      show(e instanceof Error ? e.message : "Алдаа гарлаа");
      load();
    }
  }

  const rows = (data?.doctors ?? []).filter((r) => !dep || r.department.slug === dep);

  return (
    <Page title="Эмч нар">
      <div className="row">
        <label className="filter">
          <span>Тасаг:</span>
          <select value={dep} onChange={(e) => setDep(e.target.value)}>
            <option value="">Бүгд</option>
            {data?.departments.map((d) => (
              <option key={d.slug} value={d.slug}>
                {d.nameMn}
              </option>
            ))}
          </select>
        </label>
        <span className="spacer" />
        <button className="btn btn-primary" onClick={() => setEditing("new")}>
          <Icon name="plus" size={18} /> Эмч нэмэх
        </button>
      </div>
      {error && <p className="help error" role="alert">⚠ {error}</p>}
      <div style={{ overflowX: "auto" }}>
        <table className="data">
          <thead>
            <tr>
              <th scope="col">Эмч</th>
              <th scope="col">Тасаг</th>
              <th scope="col">Үзлэгийн төлбөр</th>
              <th scope="col">Хугацаа</th>
              <th scope="col">Ажлын өдөр</th>
              <th scope="col">Өнөөдөр захиалга</th>
              <th scope="col">Апп-д харагдах</th>
              <th scope="col">Үйлдэл</th>
            </tr>
          </thead>
          <tbody>
            {!data && !error && (
              <tr>
                <td colSpan={8} className="muted">Ачаалж байна…</td>
              </tr>
            )}
            {rows.map((d) => (
              <tr key={d.id}>
                <td>
                  <div className="row" style={{ gap: 10 }}>
                    <Avatar name={d.name} />
                    <span>
                      <strong>{d.name}</strong>
                      <span className="sub">
                        ★ {d.rating.toFixed(1)} · {d.room ?? "—"}
                      </span>
                    </span>
                  </div>
                </td>
                <td>{d.department.nameMn}</td>
                <td>{money(d.fee)}</td>
                <td>{d.slotMinutes} мин</td>
                <td>
                  {daysLabel(d.workDays)} · {d.workStart.slice(0, 2)}–{d.workEnd.slice(0, 2)}
                </td>
                <td>{d.bookedToday}</td>
                <td>
                  <Switch label={`${d.name} апп-д харагдах`} checked={d.visibleInApp} onChange={(v) => toggle(d, v)} />
                </td>
                <td>
                  <button className="btn btn-ghost btn-sm" onClick={() => setEditing(d)}>
                    <Icon name="pencil" size={16} /> Засах
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      {editing && data && (
        <DoctorForm
          doctor={editing === "new" ? undefined : editing}
          departments={data.departments}
          onClose={() => setEditing(undefined)}
          onSaved={(msg) => {
            setEditing(undefined);
            show(msg);
            load();
          }}
        />
      )}
      {toast}
    </Page>
  );
}

/** A7 Эмч нэмэх / засах */
function DoctorForm({
  doctor,
  departments,
  onClose,
  onSaved,
}: {
  doctor?: AdminDoctor;
  departments: { slug: string; nameMn: string }[];
  onClose: () => void;
  onSaved: (msg: string) => void;
}) {
  const [f, setF] = useState({
    name: doctor?.name ?? "",
    departmentSlug: doctor?.department.slug ?? departments[0]?.slug ?? "",
    room: doctor?.room ?? "",
    fee: String(doctor?.fee ?? 15000),
    slotMinutes: doctor?.slotMinutes ?? 20,
    workDays: doctor?.workDays ?? [1, 2, 3, 4, 5],
    workStart: doctor?.workStart ?? "09:00",
    workEnd: doctor?.workEnd ?? "17:00",
    visibleInApp: doctor?.visibleInApp ?? true,
    bio: doctor?.bio ?? "",
  });
  const [error, setError] = useState<string>();
  const [busy, setBusy] = useState(false);
  const set = <K extends keyof typeof f>(k: K, v: (typeof f)[K]) => setF((cur) => ({ ...cur, [k]: v }));

  async function save() {
    if (f.name.trim().length < 2) return setError("Нэрээ бичнэ үү");
    if (!f.workDays.length) return setError("Ажлын өдөр сонгоно уу");
    if (f.workStart >= f.workEnd) return setError("Ажлын цаг буруу байна");
    setBusy(true);
    setError(undefined);
    try {
      const json = { ...f, fee: Number(f.fee.replace(/\D/g, "")) || 0, room: f.room || null, bio: f.bio || null };
      if (doctor) await api(`/api/admin/doctors/${doctor.id}`, { method: "PATCH", json });
      else await api("/api/admin/doctors", { method: "POST", json });
      onSaved(doctor ? "Хадгалагдлаа" : "Эмч нэмэгдлээ");
    } catch (e) {
      setError(e instanceof Error ? e.message : "Алдаа гарлаа");
    } finally {
      setBusy(false);
    }
  }

  return (
    <Modal
      title={doctor ? "Эмч засах" : "Эмч нэмэх"}
      onClose={onClose}
      footer={
        <>
          <label className="row" style={{ gap: 8 }}>
            <input type="checkbox" checked={f.visibleInApp} onChange={(e) => set("visibleInApp", e.target.checked)} /> Апп-д харуулах
          </label>
          <span className="spacer" />
          <button className="btn btn-ghost" onClick={onClose}>
            Болих
          </button>
          <button className="btn btn-primary" onClick={save} disabled={busy}>
            Хадгалах
          </button>
        </>
      }
    >
      {error && <p className="help error" role="alert">⚠ {error}</p>}
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 16 }}>
        <div className="field">
          <label htmlFor="n">Овог, нэр</label>
          <input id="n" value={f.name} onChange={(e) => set("name", e.target.value)} placeholder="Др. Овог Нэр" />
        </div>
        <div className="field">
          <label htmlFor="dp">Тасаг</label>
          <select id="dp" value={f.departmentSlug} onChange={(e) => set("departmentSlug", e.target.value)}>
            {departments.map((d) => (
              <option key={d.slug} value={d.slug}>
                {d.nameMn}
              </option>
            ))}
          </select>
        </div>
        <div className="field">
          <label htmlFor="r">Өрөө</label>
          <input id="r" value={f.room} onChange={(e) => set("room", e.target.value)} placeholder="Ж/нь 202 тоот" />
        </div>
        <div className="field">
          <label htmlFor="fe">Үзлэгийн төлбөр (₮)</label>
          <input id="fe" inputMode="numeric" value={f.fee} onChange={(e) => set("fee", e.target.value)} />
        </div>
        <div className="field">
          <label htmlFor="ws">Ажил эхлэх</label>
          <input id="ws" type="time" value={f.workStart} onChange={(e) => set("workStart", e.target.value)} />
        </div>
        <div className="field">
          <label htmlFor="we">Ажил дуусах</label>
          <input id="we" type="time" value={f.workEnd} onChange={(e) => set("workEnd", e.target.value)} />
        </div>
      </div>
      <div className="field">
        <span style={{ fontWeight: 500 }}>Нэг үзлэгийн хугацаа</span>
        <div className="row">
          {[15, 20, 30].map((m) => (
            <button key={m} type="button" className="chip" aria-pressed={f.slotMinutes === m} onClick={() => set("slotMinutes", m)}>
              {m} мин
            </button>
          ))}
        </div>
      </div>
      <div className="field">
        <span style={{ fontWeight: 500 }}>Ажлын өдөр</span>
        <div className="row">
          {DAYS.map((d, i) => (
            <button
              key={d}
              type="button"
              className="chip"
              aria-pressed={f.workDays.includes(i + 1)}
              onClick={() => set("workDays", f.workDays.includes(i + 1) ? f.workDays.filter((x) => x !== i + 1) : [...f.workDays, i + 1])}
            >
              {d}
            </button>
          ))}
        </div>
      </div>
      <div className="field">
        <label htmlFor="b">Танилцуулга (апп-д харагдана)</label>
        <textarea id="b" value={f.bio} onChange={(e) => set("bio", e.target.value)} placeholder="Туршлага, мэргэшсэн чиглэл…" />
      </div>
    </Modal>
  );
}
