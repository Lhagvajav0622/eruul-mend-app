"use client";

import { useCallback, useEffect, useState } from "react";
import { api, type AdminDoctors, type AdminPackage } from "@/lib/api";
import { Icon, Modal, Page, Switch, money, useToast } from "@/components/ui";

type Dep = { slug: string; nameMn: string };

/** Багц үйлчилгээ: апп-ын нүүрэнд харагдах багцуудыг удирдана */
export default function Packages() {
  const [rows, setRows] = useState<AdminPackage[]>();
  const [deps, setDeps] = useState<Dep[]>([]);
  const [editing, setEditing] = useState<AdminPackage | "new">();
  const [error, setError] = useState<string>();
  const [toast, show] = useToast();

  const load = useCallback(() => {
    api<AdminPackage[]>("/api/admin/packages")
      .then(setRows)
      .catch((e) => setError(e.message));
  }, []);
  useEffect(load, [load]);
  useEffect(() => {
    api<AdminDoctors>("/api/admin/doctors")
      .then((d) => setDeps(d.departments))
      .catch(() => {});
  }, []);

  async function toggle(p: AdminPackage, active: boolean) {
    setRows((cur) => cur?.map((x) => (x.id === p.id ? { ...x, active } : x)));
    try {
      await api(`/api/admin/packages/${p.id}`, { method: "PATCH", json: toInput({ ...p, active }) });
      show(active ? "Апп-д харагдана" : "Апп-аас нуулаа");
    } catch (e) {
      show(e instanceof Error ? e.message : "Алдаа гарлаа");
      load();
    }
  }

  return (
    <Page title="Багц үйлчилгээ">
      <div className="row">
        <p className="muted">Өвчтөний апп-ын нүүр хуудасны "Багцууд" хэсэгт харагдана.</p>
        <span className="spacer" />
        <button className="btn btn-primary" onClick={() => setEditing("new")}>
          <Icon name="plus" size={18} /> Багц нэмэх
        </button>
      </div>
      {error && <p className="help error" role="alert">⚠ {error}</p>}
      <div style={{ overflowX: "auto" }}>
        <table className="data">
          <thead>
            <tr>
              <th scope="col">Багц</th>
              <th scope="col">Тасаг</th>
              <th scope="col">Үнэ</th>
              <th scope="col">Багтсан үйлчилгээ</th>
              <th scope="col">Апп-д харагдах</th>
              <th scope="col">Үйлдэл</th>
            </tr>
          </thead>
          <tbody>
            {!rows && !error && (
              <tr>
                <td colSpan={6} className="muted">Ачаалж байна…</td>
              </tr>
            )}
            {rows && !rows.length && (
              <tr>
                <td colSpan={6} className="muted">Багц алга. "Багц нэмэх" дарж эхний багцаа үүсгэнэ үү.</td>
              </tr>
            )}
            {rows?.map((p) => (
              <tr key={p.id}>
                <td>
                  <strong>{p.nameMn}</strong>
                  <span className="sub">{p.descriptionMn}</span>
                </td>
                <td>{deps.find((d) => d.slug === p.departmentSlug)?.nameMn ?? p.departmentSlug}</td>
                <td>{money(p.price)}</td>
                <td>{p.items.length}</td>
                <td>
                  <Switch label={`${p.nameMn} апп-д харагдах`} checked={p.active} onChange={(v) => toggle(p, v)} />
                </td>
                <td>
                  <button className="btn btn-ghost btn-sm" onClick={() => setEditing(p)}>
                    <Icon name="pencil" size={16} /> Засах
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      {editing && (
        <PackageForm
          pkg={editing === "new" ? undefined : editing}
          deps={deps}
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

const toInput = (p: AdminPackage) => ({
  name: p.nameMn,
  nameEn: p.nameEn,
  description: p.descriptionMn,
  descriptionEn: p.descriptionEn,
  price: p.price,
  departmentSlug: p.departmentSlug,
  items: p.items.map((i) => i.mn),
  active: p.active,
});

function PackageForm({ pkg, deps, onClose, onSaved }: { pkg?: AdminPackage; deps: Dep[]; onClose: () => void; onSaved: (msg: string) => void }) {
  const [f, setF] = useState({
    name: pkg?.nameMn ?? "",
    description: pkg?.descriptionMn ?? "",
    price: String(pkg?.price ?? ""),
    departmentSlug: pkg?.departmentSlug ?? deps[0]?.slug ?? "",
    items: (pkg?.items ?? []).map((i) => i.mn).join("\n"),
    active: pkg?.active ?? true,
  });
  const [error, setError] = useState<string>();
  const [busy, setBusy] = useState(false);
  const [confirmDelete, setConfirmDelete] = useState(false);

  async function save() {
    const price = Number(f.price.replace(/\D/g, ""));
    if (f.name.trim().length < 2) return setError("Багцын нэрээ бичнэ үү");
    if (!price) return setError("Үнээ оруулна уу");
    if (!f.departmentSlug) return setError("Тасаг сонгоно уу");
    setBusy(true);
    setError(undefined);
    try {
      // Монгол текст өөрчлөгдвөл англи хувилбарыг дагуулж шинэчилнэ
      const json = {
        name: f.name.trim(),
        nameEn: pkg && pkg.nameMn === f.name.trim() ? pkg.nameEn : undefined,
        description: f.description.trim(),
        descriptionEn: pkg && pkg.descriptionMn === f.description.trim() ? pkg.descriptionEn : undefined,
        price,
        departmentSlug: f.departmentSlug,
        items: f.items.split("\n").map((x) => x.trim()).filter(Boolean),
        active: f.active,
      };
      if (pkg) await api(`/api/admin/packages/${pkg.id}`, { method: "PATCH", json });
      else await api("/api/admin/packages", { method: "POST", json });
      onSaved(pkg ? "Хадгалагдлаа" : "Багц нэмэгдлээ");
    } catch (e) {
      setError(e instanceof Error ? e.message : "Алдаа гарлаа");
    } finally {
      setBusy(false);
    }
  }

  async function remove() {
    if (!pkg) return;
    setBusy(true);
    try {
      await api(`/api/admin/packages/${pkg.id}`, { method: "DELETE" });
      onSaved("Багц устлаа");
    } catch (e) {
      setError(e instanceof Error ? e.message : "Алдаа гарлаа");
      setBusy(false);
    }
  }

  return (
    <Modal
      title={pkg ? "Багц засах" : "Багц нэмэх"}
      onClose={onClose}
      footer={
        <>
          {pkg &&
            (confirmDelete ? (
              <button className="btn btn-ghost" style={{ color: "var(--text-error)" }} onClick={remove} disabled={busy}>
                Үнэхээр устгах
              </button>
            ) : (
              <button className="btn btn-ghost" style={{ color: "var(--text-error)" }} onClick={() => setConfirmDelete(true)}>
                Устгах
              </button>
            ))}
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
      <div className="field">
        <label htmlFor="pn">Багцын нэр</label>
        <input id="pn" value={f.name} onChange={(e) => setF({ ...f, name: e.target.value })} placeholder="Ж/нь Бүтэн биеийн шинжилгээ" />
      </div>
      <div className="field">
        <label htmlFor="pd">Товч тайлбар</label>
        <input id="pd" value={f.description} onChange={(e) => setF({ ...f, description: e.target.value })} />
      </div>
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 16 }}>
        <div className="field">
          <label htmlFor="pp">Үнэ (₮)</label>
          <input id="pp" inputMode="numeric" value={f.price} onChange={(e) => setF({ ...f, price: e.target.value })} />
        </div>
        <div className="field">
          <label htmlFor="pdep">Тасаг (энэ тасгийн эмч нараас цаг авна)</label>
          <select id="pdep" value={f.departmentSlug} onChange={(e) => setF({ ...f, departmentSlug: e.target.value })}>
            {deps.map((d) => (
              <option key={d.slug} value={d.slug}>
                {d.nameMn}
              </option>
            ))}
          </select>
        </div>
      </div>
      <div className="field">
        <label htmlFor="pi">Багтсан үйлчилгээ (мөр бүрт нэг)</label>
        <textarea id="pi" rows={6} value={f.items} onChange={(e) => setF({ ...f, items: e.target.value })} placeholder={"Цусны ерөнхий шинжилгээ\nШээсний шинжилгээ"} />
      </div>
      <label className="row" style={{ gap: 8 }}>
        <input type="checkbox" checked={f.active} onChange={(e) => setF({ ...f, active: e.target.checked })} /> Апп-д харуулах
      </label>
    </Modal>
  );
}
