import { defineConfig, loadEnv } from 'vite'
import vue from '@vitejs/plugin-vue'
import { resolve } from 'path'

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '')
  const apiTarget = env.VITE_API_PROXY_TARGET || 'http://localhost:8080'

  return {
    plugins: [
      vue(),
      {
        name: 'sxev-index-rewrite',
        configureServer(server) {
          server.middlewares.use((req, _res, next) => {
            if (req.url === '/sxev/index' || req.url?.startsWith('/sxev/index?')) {
              req.url = req.url.replace('/sxev/index', '/sxev/index.html')
            }
            next()
          })
        }
      }
    ],
    base: '/sxev/',
    resolve: {
      alias: {
        '@': resolve(__dirname, 'src')
      }
    },
    server: {
      host: '127.0.0.1',
      port: 18081,
      proxy: {
        '/sxev/login': { target: apiTarget, changeOrigin: true },
        '/sxev/logout': { target: apiTarget, changeOrigin: true },
        '/sxev/sso': { target: apiTarget, changeOrigin: true },
        '/sxev/api': { target: apiTarget, changeOrigin: true }
      }
    },
    build: {
      outDir: 'dist',
      emptyOutDir: true
    }
  }
})
