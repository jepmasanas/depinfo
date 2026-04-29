# Imatge base de Node.js LTS
FROM node:20-alpine

# Instal·lar dependències del sistema per better-sqlite3
RUN apk add --no-cache python3 make g++

# Directori de treball
WORKDIR /app

# Copiar package.json i package-lock.json
COPY package*.json ./

# Instal·lar dependències de producció
RUN npm ci --only=production

# Copiar el codi de l'aplicació
COPY . .

# Crear directori per la base de dades
RUN mkdir -p /app/data

# Exposar el port
EXPOSE 3000

# Healthcheck
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s \
  CMD node -e "require('http').get('http://localhost:3000', (r) => {process.exit(r.statusCode === 200 ? 0 : 1)})"

# Executar l'aplicació
CMD ["npm", "start"]
