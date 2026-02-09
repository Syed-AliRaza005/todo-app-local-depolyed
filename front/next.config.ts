import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  /* config options here */
  reactStrictMode: true,
  output: 'standalone', // Required for Docker deployment
  experimental: {
    typedRoutes: true,
  },
};

export default nextConfig;
