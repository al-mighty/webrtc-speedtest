import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // server.ts also handles WebSocket upgrades for the test rooms.
  basePath: process.env.NODE_ENV === 'production' ? "/webrtc/speedtest" : "",
};

export default nextConfig;