import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

// Gọi /api từ trình duyệt được chuyển sang backend, nên không cần cấu hình CORS.
// Mặc định là FastAPI (cổng 8000). Muốn dùng lại bản Spring Boot cũ: đặt API_TARGET=http://localhost:8081
const apiTarget = process.env.API_TARGET || "http://localhost:8000";

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    proxy: {
      "/api": apiTarget,
    },
  },
});
