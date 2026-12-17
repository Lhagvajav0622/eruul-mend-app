"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { ageOf, api, type PatientRow, type Visit } from "@/lib/api";
import { Avatar, Icon, Page, Pager, hhmm, mmdd } from "@/components/ui";

const PER_PAGE = 20;
const visit = (v: Visit | null, time = false) => (v ? `${mmdd(v.startsAt)}${time ? ` · ${hhmm(v.startsAt)}` : ""} · ${v.department}` : "—");

/** CSV файл үүсгэж татах (Excel нээнэ) */
function exportCsv(rows: PatientRow[]) {
  const head = ["Нэр", "Регистр", "Нас", "Утас", "Үзлэгийн тоо", "Сүүлийн үзлэг", "Дараагийн цаг"];
  const esc = (v: unknown) => `"${String(v ?? "").replaceAll('"', '""')}"`;
  const lines = rows.map((p) => [p.name, p.registerNo, ageOf(p), p.phone, p.visits, visit(p.lastVisit), visit(p.nextVisit, true)].map(esc).join(","));
  const blob = new Blob(["\uFEFF" + [head.map(esc).join(","), ...lines].join("\n")], { type: "text/csv;charset=utf-8" });
  const a = document.createElement("a");
  a.href = URL.createObjectURL(blob);
  a.download = `ovchtonuud-${new Date().toISOString().slice(0, 10)}.csv`;
  a.click();
  URL.revokeObjectURL(a.href);
}

/** A8 Өвчтөнүүд - Anujin */
export default function Patients() {
  const [q, setQ] = useState("");
  const [days, setDays] = useState("90");
  const [rows, setRows] = useState<PatientRow[]>();
  const [error, setError] = useState<string>();
  const [page, setPage] = useState(1);

  useEffect(() => {
    const t = setTimeout(() => {
      const params = new URLSearchParams({ ...(q ? { q } : {}), ...(days !== "all" ? { days } : {}) });
      api<PatientRow[]>(`/api/admin/patients?${params}`)
        .then((r) => {
          setRows(r);
          setPage(1);
          setError(undefined);
        })
        .catch((e) => setError(e.message));
    }, 250);
    return () => clearTimeout(t);
  }, [q, days]);

  const list = rows ?? [];
  const pages = Math.max(1, Math.ceil(list.length / PER_PAGE));
  const shown = list.slice((page - 1) * PER_PAGE, page * PER_PAGE);

  return (
    <Page title="Өвчтөнүүд">
      <div className="row">
        <div className="search-box" style={{ width: 300 }}>
          <Icon name="search" size={18} />
          <input className="input" type="search" value={q} onChange={(e) => setQ(e.target.value)} placeholder="Нэр, регистр, утас" aria-label="Өвчтөн хайх" />
        </div>
        <label className="filter">
          <span>Сүүлд ирсэн:</span>
          <select value={days} onChange={(e) => setDays(e.target.value)}>
            <option value="7">7 хоног</option>
            <option value="30">30 хоног</option>
            <option value="90">3 сар</option>
            <option value="all">Бүгд</option>
          </select>
        </label>
        <span className="spacer" />
        <button className="btn btn-secondary" onClick={() => exportCsv(list)} disabled={!list.length}>
          <Icon name="download" size={18} /> Экспорт
        </button>
      </div>
      {error && <p className="help error" role="alert">⚠ {error}</p>}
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
          {rows === undefined && !error && (
            <tr>
              <td colSpan={7} className="muted">Ачаалж байна…</td>
            </tr>
          )}
          {rows?.length === 0 && (
            <tr>
              <td colSpan={7} className="muted">Өвчтөн олдсонгүй</td>
            </tr>
          )}
          {shown.map((p) => (
            <tr key={p.id}>
              <td>
                <div className="row" style={{ gap: 10 }}>
                  <Avatar name={p.name} />
                  <strong>{p.name ?? "Нэргүй"}</strong>
                </div>
              </td>
              <td>{p.registerNo ?? "—"}</td>
              <td>{ageOf(p) ?? "—"}</td>
              <td>{p.phone}</td>
              <td>{visit(p.lastVisit)}</td>
              <td>{visit(p.nextVisit, true)}</td>
              <td>
                <Link className="btn btn-ghost btn-sm" href={`/patients/${p.id}`}>
                  Профайл <Icon name="arrowRight" size={16} />
                </Link>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
      <Pager
        page={page}
        pages={pages}
        total={list.length}
        from={list.length ? (page - 1) * PER_PAGE + 1 : 0}
        to={Math.min(page * PER_PAGE, list.length)}
        onPage={setPage}
      />
    </Page>
  );
}
