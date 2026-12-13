import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Эрүүл мэнд · Эмнэлгийн самбар",
  description: "Цаг захиалга, эмч, өвчтөний мэдээллийн самбар",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="mn">
      <head>
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Golos+Text:wght@400;500;600;700&display=swap" />
      </head>
      <body>{children}</body>
    </html>
  );
}
