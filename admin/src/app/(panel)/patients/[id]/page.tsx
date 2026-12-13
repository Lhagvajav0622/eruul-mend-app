"use client";

import { use, useState } from "react";
import { useRouter } from "next/navigation";
import { PATIENTS } from "@/lib/patients";
import { Avatar, Icon, Page, StatusBadge, Urgency } from "@/components/ui";
import type { AppointmentStatus, Urgency as U } from "@/lib/api";

const TABS = [
  ["visits", "Үзлэгүүд", 3],
  ["ai", "AI үнэлгээ", 2],
  ["rx", "Жор", 2],
  ["labs", "Шинжилгээ", 1],
] as const;

const VISITS: [string, string, string, U | null, AppointmentStatus][] = [
  ["11/12 · 14:00", "Др. Энхжин · Хүүхэд", "—", "TODAY", "ARRIVED"],
  ["10/20 · 10:00", "Др. Энхжин · Хүүхэд", "Амьсгалын дээд замын халдвар", "SOON", "COMPLETED"],
  ["10/02 · 09:30", "Др. Энхжин · Хүүхэд", "Урьдчилан сэргийлэх үзлэг", "SELF_CARE", "COMPLETED"],
];

/** A9 Өвчтөний профайл — Anujin */
export default function PatientProfile({ params }: { params: Promise<{ id: string }> }) {
  const { id } = use(params);
  const router = useRouter();
  const p = PATIENTS.find((x) => x.id === id) ?? PATIENTS[1];
  const [tab, setTab] = useState<(typeof TABS)[number][0]>("visits");

  return (
    <Page title={`Өвчтөн · ${p.name}`}>
      <section className="card">
        <div className="row">
          <Avatar name={p.name} large />
          <div>
            <h2 className="t-heading-h3">{p.name}</h2>
            <span className="muted">
              {p.age} нас · {p.register}
            </span>
          </div>
          <span className="spacer" />
          <button className="btn btn-primary" onClick={() => router.push("/appointments")}>
            <Icon name="plus" size={18} /> Цаг авах
          </button>
        </div>
        <dl className="row" style={{ gap: 40, margin: "20px 0 0", flexWrap: "wrap" }}>
          {[
            ["Холбоо барих", p.phone],
            ["Цусны бүлэг", "O(I) Rh+"],
            ["Харшил", "Пенициллин"],
            ["Анх бүртгэсэн", "10/02 · Апп"],
            ["Даатгал", "ЭМД · Хүчинтэй"],
          ].map(([k, v]) => (
            <div key={k}>
              <dt className="muted" style={{ fontSize: 12 }}>
                {k}
              </dt>
              <dd style={{ margin: 0, fontWeight: 600, color: k === "Харшил" ? "var(--text-error)" : undefined }}>{v}</dd>
            </div>
          ))}
        </dl>
      </section>

      <div className="tabs" role="tablist">
        {TABS.map(([key, label, n]) => (
          <button key={key} role="tab" className="tab" aria-selected={tab === key} onClick={() => setTab(key)}>
            {label} <span className="count">{n}</span>
          </button>
        ))}
      </div>

      {tab === "visits" ? (
        <table className="data">
          <thead>
            <tr>
              <th scope="col">Огноо</th>
              <th scope="col">Эмч</th>
              <th scope="col">Онош / тэмдэглэл</th>
              <th scope="col">AI үнэлгээ</th>
              <th scope="col">Төлөв</th>
            </tr>
          </thead>
          <tbody>
            {VISITS.map(([date, doctor, note, urgency, status]) => (
              <tr key={date}>
                <td>
                  <strong>{date}</strong>
                </td>
                <td>{doctor}</td>
                <td>{note}</td>
                <td>
                  <Urgency level={urgency} />
                </td>
                <td>
                  <StatusBadge status={status} />
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      ) : (
        <div className="card muted">Энэ хэсэгт өгөгдөл backend-ийн API нэмэгдмэгц харагдана.</div>
      )}
      <p className="help card" style={{ background: "var(--bg-subtle)" }}>
        <Icon name="info" size={18} /> Мэдээллийг зөвхөн өвчтөн хуваалцахыг зөвшөөрсөн хэсгээр харуулна. Хандалт бүр бүртгэгдэнэ.
      </p>
    </Page>
  );
}
