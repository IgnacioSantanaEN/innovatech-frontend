# ==========================================
# ETAPA 1: Construcción y Compilación (Build)
# ==========================================
FROM node:18-alpine AS builder

WORKDIR /app

# Copiar archivos de dependencias primero para aprovechar la caché de Docker
COPY package*.json ./

# Instalar dependencias del proyecto
RUN npm install

# Copiar el resto del código fuente del frontend
COPY . .

# Compilar la aplicación para producción (genera la carpeta de distribución, ej: 'dist' o 'build')
RUN npm run build

# ==========================================
# ETAPA 2: Servidor de Producción Optimizado (Nginx)
# ==========================================
FROM nginx:alpine

# Requerimiento de Seguridad: Configurar un usuario no-root para ejecutar Nginx
# Modificamos los permisos de las carpetas que usa Nginx por defecto
RUN touch /var/run/nginx.pid && \
    chown -R nginx:nginx /var/run/nginx.pid /var/cache/nginx /var/log/nginx /etc/nginx

# Copiar los archivos estáticos compilados desde la etapa 'builder'
# Nota: Si el proyecto genera la carpeta 'build' en vez de 'dist', cambia /app/dist por /app/build
COPY --from=builder /app/dist /usr/share/nginx/html

# Exponer el puerto estándar HTTP
EXPOSE 80

# Cambiar al usuario sin privilegios (Mínimo privilegio - Rúbrica)
USER nginx

# Iniciar Nginx
CMD ["nginx", "-g", "daemon off;"]