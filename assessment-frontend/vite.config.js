import { defineConfig, loadEnv } from 'vite'
import vue from '@vitejs/plugin-vue'
import { resolve } from 'path'

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '')
  const apiTarget = env.VITE_API_PROXY_TARGET || 'http://localhost:8080'

  return {
    plugins: [vue()],
    base: '/assessment/',
    resolve: {
      alias: {
        '@': resolve(__dirname, 'src')
      }
    },
    server: {
      host: '127.0.0.1',
      port: 18081,
      proxy: {
        '/assessment/login': { target: apiTarget, changeOrigin: true },
        '/assessment/logout': { target: apiTarget, changeOrigin: true },
        '/assessment/sso': { target: apiTarget, changeOrigin: true },
        '/assessment/api': { target: apiTarget, changeOrigin: true }
      }
    },
    build: {
      outDir: 'dist',
      emptyOutDir: true
    }
  }
})
