/** Хараахан хийгдээгүй хуудас. Хийх хүн энэ мөрийг өөрийн хуудсаар солино. */
export function Todo({ code, title, owner }: { code: string; title: string; owner: string }) {
  return (
    <>
      <h1 className="page-title t-heading-h2">{title}</h1>
      <div className="card muted">
        {code} · Figma Admin хуудаснаас хийнэ · Хийх: {owner}
      </div>
    </>
  );
}
