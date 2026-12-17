import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

// Gọi /api từ trình duyệt được chuyển sang backend, nên không cần cấu hình CORS.
// Mặc định là backend Spring Boot (cổng 8081). Muốn dùng lại FastAPI: đặt API_TARGET=http://localhost:8000
const apiTarget = process.env.API_TARGET || "http://localhost:8081";

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    proxy: {
      "/api": apiTarget,
    },
  },
});
