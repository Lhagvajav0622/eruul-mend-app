"use client";

import Link from "next/link";
import { useState } from "react";
import { PATIENTS } from "@/lib/patients";
import { Avatar, Icon, Page, Pager, useToast } from "@/components/ui";

/** A8 Өвчтөнүүд — Anujin */
export default function Patients() {
  const [q, setQ] = useState("");
  const [toast, show] = useToast();
  const rows = PATIENTS.filter((p) => !q || `${p.name} ${p.register} ${p.phone}`.toLowerCase().includes(q.toLowerCase()));

  return (
    <Page title="Өвчтөнүүд">
      <div className="row">
        <div className="search-box" style={{ width: 300 }}>
          <Icon name="search" size={18} />
          <input className="input" type="search" value={q} onChange={(e) => setQ(e.target.value)} placeholder="Нэр, регистр, утас" aria-label="Өвчтөн хайх" />
        </div>
        <label className="filter">
          <span>Сүүлд ирсэн:</span>
          <select defaultValue="30">
            <option value="7">7 хоног</option>
            <option value="30">30 хоног</option>
            <option value="90">3 сар</option>
          </select>
        </label>
        <span className="spacer" />
        <button className="btn btn-secondary" onClick={() => show("Экспорт хийгдлээ")}>
          <Icon name="download" size={18} /> Экспорт
        </button>
      </div>
      <table className="data">
        <thead>
          <tr>
            <th scope="col">Өвчтөн</th>
            <th scope="col">Регистр</th>
            <th scope="col">Нас</th>
            <th scope="col">Утас</th>
            <th scope="col">Сүүлийн үзлэг</th>
            <th scope="col">Дараагийн цаг</th>
            <th scope="col">Үйлдэл</th>
          </tr>
        </thead>
        <tbody>
          {rows.map((p) => (
            <tr key={p.id}>
              <td>
                <div className="row" style={{ gap: 10 }}>
                  <Avatar name={p.name} />
                  <strong>{p.name}</strong>
                </div>
              </td>
              <td>{p.register}</td>
              <td>{p.age}</td>
              <td>{p.phone}</td>
              <td>{p.lastVisit}</td>
              <td>{p.nextVisit ?? "—"}</td>
              <td>
                <Link className="btn btn-ghost btn-sm" href={`/patients/${p.id}`}>
                  Профайл <Icon name="arrowRight" size={16} />
                </Link>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
      <Pager page={1} pages={1} total={rows.length} from={rows.length ? 1 : 0} to={rows.length} onPage={() => undefined} />
      {toast}
    </Page>
  );
}
