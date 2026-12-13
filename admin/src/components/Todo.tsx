import { Page } from "./ui";

/** Хараахан хийгдээгүй хуудас. Хийх хүн энэ файлыг өөрийн хуудсаар солино. */
export function Todo({ code, title, owner }: { code: string; title: string; owner: string }) {
  return (
    <Page title={title}>
      <div className="card muted">
        {code} · Figma Admin хуудаснаас хийнэ · Хийх: {owner}
      </div>
    </Page>
  );
}
