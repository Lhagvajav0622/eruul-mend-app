import type { NextConfig } from "next";

// /api/* дуудлагыг backend руу дамжуулна (CORS хэрэггүй, cookie ажиллана).
const backend = process.env.BACKEND_URL ?? "http://localhost:3000";

const nextConfig: NextConfig = {
  reactStrictMode: true,
  async rewrites() {
    return [{ source: "/api/:path*", destination: `${backend}/api/:path*` }];
  },
};

export default nextConfig;
