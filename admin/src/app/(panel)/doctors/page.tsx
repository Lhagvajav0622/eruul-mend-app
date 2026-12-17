"use client";

import { useEffect, useState } from "react";
import { api, type Doctor } from "@/lib/api";
import { Avatar, Icon, Modal, Page, Pager, Switch, money, useToast } from "@/components/ui";

const DAYS = ["Да", "Мя", "Лх", "Пү", "Ба", "Бя", "Ня"];

/** A6 Эмч нар + A7 Эмч нэмэх (modal) - Anujin */
export default function Doctors() {
  const [rows, setRows] = useState<Doctor[]>([]);
  const [visible, setVisible] = useState<Record<string, boolean>>({});
  const [dep, setDep] = useState("");
  const [adding, setAdding] = useState(false);
  const [toast, show] = useToast();

  useEffect(() => {
    api<Doctor[]>("/api/doctors")
      .then((d) => {
        setRows(d);
        setVisible(Object.fromEntries(d.map((x, i) => [x.id, i % 4 !== 0])));
      })
      .catch(() => undefined);
  }, []);

  const deps = [...new Set(rows.map((r) => r.department.nameMn))];
  const shown = rows.filter((r) => !dep || r.department.nameMn === dep);

  return (
    <Page title="Эмч нар">
      <div className="row">
        <label className="filter">
          <span>Тасаг:</span>
          <select value={dep} onChange={(e) => setDep(e.target.value)}>
            <option value="">Бүгд</option>
            {deps.map((d) => (
              <option key={d}>{d}</option>
            ))}
          </select>
        </label>
        <span className="spacer" />
        <button className="btn btn-primary" onClick={() => setAdding(true)}>
          <Icon name="plus" size={18} /> Эмч нэмэх
        </button>
      </div>
      <div style={{ overflowX: "auto" }}>
      <table className="data">
        <thead>
          <tr>
            <th scope="col">Эмч</th>
            <th scope="col">Тасаг</th>
            <th scope="col">Үзлэгийн төлбөр</th>
            <th scope="col">Хугацаа</th>
            <th scope="col">Ажлын өдөр</th>
            <th scope="col">Өнөөдөр сул</th>
            <th scope="col">Апп-д харагдах</th>
            <th scope="col">Үйлдэл</th>
          </tr>
        </thead>
        <tbody>
          {shown.map((d) => (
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
              <td>20 мин</td>
              <td>Да–Ба · 09–17</td>
              <td>{visible[d.id] ? "4 цаг" : "0 цаг"}</td>
              <td>
                <Switch label={`${d.name} апп-д харагдах`} checked={!!visible[d.id]} onChange={(v) => setVisible({ ...visible, [d.id]: v })} />
              </td>
              <td>
                <button className="btn btn-ghost btn-sm" onClick={() => setAdding(true)}>
                  <Icon name="pencil" size={16} /> Засах
                </button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
      </div>
      <Pager page={1} pages={1} total={shown.length} from={shown.length ? 1 : 0} to={shown.length} onPage={() => undefined} />
      {adding && (
        <AddDoctor
          onClose={() => setAdding(false)}
          onSaved={() => {
            setAdding(false);
            show("Эмч нэмэгдлээ");
          }}
        />
      )}
      {toast}
    </Page>
  );
}

/** A7 Эмч нэмэх */
function AddDoctor({ onClose, onSaved }: { onClose: () => void; onSaved: () => void }) {
  const [minutes, setMinutes] = useState(20);
  const [days, setDays] = useState([0, 1, 2, 3, 4]);
  const [show, setShow] = useState(true);
  const [name, setName] = useState("");
  const [error, setError] = useState<string>();

  function save() {
    if (name.trim().length < 2) return setError("Заавал бөглөнө");
    // Backend-д эмч нэмэх API нэмэгдмэгц: api("/api/admin/doctors", { method: "POST", json: {...} })
    onSaved();
  }

  return (
    <Modal
      title="Эмч нэмэх"
      onClose={onClose}
      footer={
        <>
          <label className="row" style={{ gap: 8 }}>
            <input type="checkbox" checked={show} onChange={(e) => setShow(e.target.checked)} /> Апп-д шууд харуулах
          </label>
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
      <div style={{ display: "grid", gridTemplateColumns: "240px 1fr", gap: 24 }}>
        <div>
          <button type="button" style={{ width: "100%", height: 200, border: "1.5px dashed var(--border-brand)", borderRadius: 12, background: "none", color: "var(--text-brand)", cursor: "pointer" }}>
            <Icon name="plus" size={28} />
            <div>Зураг оруулах</div>
          </button>
          <div className="field" style={{ marginTop: 16 }}>
            <span style={{ fontWeight: 500 }}>Нэг үзлэгийн хугацаа</span>
            <div className="row">
              {[15, 20, 30].map((m) => (
                <button key={m} type="button" className="chip" aria-pressed={minutes === m} onClick={() => setMinutes(m)}>
                  {m} мин
                </button>
              ))}
            </div>
          </div>
        </div>
        <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
          <div className="field">
            <label htmlFor="n">Овог, нэр</label>
            <input id="n" value={name} onChange={(e) => setName(e.target.value)} placeholder="Овог, нэр" aria-invalid={!!error} />
            <span className={`help${error ? " error" : ""}`}>ⓘ {error ?? "Иргэний үнэмлэх дээрхтэй адил"}</span>
          </div>
          <div className="field">
            <label htmlFor="r">Өрөө</label>
            <input id="r" placeholder="Ж/нь 202 тоот" />
          </div>
          <div className="field">
            <label htmlFor="f">Үзлэгийн төлбөр</label>
            <input id="f" inputMode="numeric" placeholder="15,000₮" />
          </div>
        </div>
      </div>
      <div className="field">
        <span style={{ fontWeight: 500 }}>Ажлын хуваарь</span>
        <div className="row">
          {DAYS.map((d, i) => (
            <button key={d} type="button" className="chip" aria-pressed={days.includes(i)} onClick={() => setDays(days.includes(i) ? days.filter((x) => x !== i) : [...days, i])}>
              {d}
            </button>
          ))}
          <span className="spacer" />
          <span className="muted">09:00 – 17:00 · Цай 12–13</span>
        </div>
      </div>
      <div className="field">
        <label htmlFor="b">Танилцуулга (апп-д харагдана)</label>
        <input id="b" placeholder="Туршлага, мэргэшсэн чиглэл…" />
      </div>
    </Modal>
  );
}