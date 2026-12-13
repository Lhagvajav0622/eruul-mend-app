"use client";

import { useState } from "react";
import { Avatar, Icon, Modal, Page, useToast } from "@/components/ui";

const SECTIONS = ["Эмнэлгийн мэдээлэл", "Ажилтан ба эрх", "Тасаг ба багц", "Мэдэгдэл · SMS загвар", "Цуцлалт ба төлбөр", "Нууцлал ба бүртгэл"];
const STAFF = [
  ["Н. Сарантуяа", "Админ", "saraa@hospital.mn", "Өнөөдөр 08:02", true],
  ["Б. Оюунчимэг", "Ресепшн", "oyuka@hospital.mn", "Өнөөдөр 07:55", true],
  ["Др. Бат-Эрдэнэ", "Эмч", "bat@hospital.mn", "Өнөөдөр 09:10", true],
  ["Др. Ганбат", "Эмч", "ganbat@hospital.mn", "11/08", false],
] as const;
// ✓ = эрхтэй, — = эрхгүй, бусад = тайлбар
const RIGHTS = [
  ["Захиалга харах, ирсэн гэж тэмдэглэх", "✓", "✓", "Өөрийнх"],
  ["Захиалга цуцлах, шилжүүлэх", "✓", "✓", "—"],
  ["Хуваарь засах, цаг хаах", "✓", "✓", "Өөрийнх"],
  ["Эмч нэмэх, засах", "✓", "—", "—"],
  ["AI үнэлгээ, өвчний түүх харах", "—", "—", "✓"],
  ["Тайлан харах", "✓", "—", "—"],
];

/** A12 Тохиргоо (+ «Ажилтан урих») — Anujin */
export default function Settings() {
  const [section, setSection] = useState(1);
  const [inviting, setInviting] = useState(false);
  const [toast, show] = useToast();

  return (
    <Page title="Тохиргоо">
      <div style={{ display: "grid", gridTemplateColumns: "220px 1fr", gap: 24, alignItems: "start" }}>
        <nav aria-label="Тохиргооны хэсэг" style={{ display: "flex", flexDirection: "column", gap: 4 }}>
          {SECTIONS.map((s, i) => (
            <button key={s} className="nav-item" style={{ border: 0, background: i === section ? undefined : "none", cursor: "pointer" }} aria-current={i === section ? "page" : undefined} onClick={() => setSection(i)}>
              {s}
            </button>
          ))}
        </nav>
        {section !== 1 ? (
          <div className="card muted">«{SECTIONS[section]}» — backend-ийн тохиргооны API нэмэгдмэгц энд харагдана.</div>
        ) : (
          <div style={{ display: "flex", flexDirection: "column", gap: 16 }}>
            <div className="row">
              <h2 className="t-heading-h4">Ажилтан ба эрх</h2>
              <span className="spacer" />
              <button className="btn btn-primary" onClick={() => setInviting(true)}>
                <Icon name="plus" size={18} /> Ажилтан урих
              </button>
            </div>
            <table className="data">
              <thead>
                <tr>
                  <th scope="col">Нэр</th>
                  <th scope="col">Үүрэг</th>
                  <th scope="col">И-мэйл</th>
                  <th scope="col">Сүүлд нэвтэрсэн</th>
                  <th scope="col">Төлөв</th>
                </tr>
              </thead>
              <tbody>
                {STAFF.map(([n, r, e, l, on]) => (
                  <tr key={n}>
                    <td>
                      <div className="row" style={{ gap: 10 }}>
                        <Avatar name={n} />
                        <strong>{n}</strong>
                      </div>
                    </td>
                    <td>{r}</td>
                    <td>{e}</td>
                    <td>{l}</td>
                    <td>
                      <span className="badge" style={on ? { background: "var(--bg-success-subtle)", color: "var(--text-success)" } : { background: "var(--bg-subtle)", color: "var(--text-secondary)" }}>
                        ● {on ? "Идэвхтэй" : "Түр хаасан"}
                      </span>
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
                  <th scope="col">Админ</th>
                  <th scope="col">Ресепшн</th>
                  <th scope="col">Эмч</th>
                </tr>
              </thead>
              <tbody>
                {RIGHTS.map(([a, ...cells]) => (
                  <tr key={a}>
                    <td>{a}</td>
                    {cells.map((c, i) => (
                      <td key={i} style={{ color: c === "✓" ? "var(--text-success)" : undefined }}>
                        {c === "✓" ? <Icon name="check" size={18} label="Эрхтэй" /> : c === "—" ? <span aria-label="Эрхгүй">—</span> : c}
                      </td>
                    ))}
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
      {inviting && (
        <Modal
          title="Ажилтан урих"
          onClose={() => setInviting(false)}
          footer={
            <>
              <span className="spacer" />
              <button className="btn btn-ghost" onClick={() => setInviting(false)}>
                Болих
              </button>
              <button
                className="btn btn-primary"
                onClick={() => {
                  setInviting(false);
                  show("Урилга илгээгдлээ");
                }}
              >
                Урих
              </button>
            </>
          }
        >
          <div className="field">
            <label htmlFor="em">И-мэйл</label>
            <input id="em" type="email" placeholder="name@hospital.mn" />
          </div>
          <div className="field">
            <label htmlFor="ro">Үүрэг</label>
            <select id="ro">
              <option>Ресепшн</option>
              <option>Эмч</option>
              <option>Админ</option>
            </select>
          </div>
        </Modal>
      )}
      {toast}
    </Page>
  );
}
