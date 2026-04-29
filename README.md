# 💾 Departament d'Informàtica - Aplicació Web amb SQLite

Aplicació web per gestionar projectes i tasques del departament amb persistència de dades en SQLite.

## 🚀 Opcions d'Execució

### Opció A: Amb Docker (Recomanat per producció) 🐳

```bash
# Iniciar amb Docker Compose
docker-compose up -d

# Veure logs
docker-compose logs -f

# Accedir a http://localhost:3000
```

La base de dades es guardarà persistent a `./data/departament.db`

### Opció B: Execució Local (Desenvolupament) 💻

1. **Instal·lar Node.js** (si no el tens): https://nodejs.org/

2. **Instal·lar dependències:**
   ```bash
   npm install
   ```

3. **Iniciar el servidor:**
   ```bash
   npm start
   ```

4. **Obrir el navegador** a: http://localhost:3000

La base de dades es crearà automàticament a `./data/departament.db`

## 🏗️ Desplegament a Proxmox

### 🏔️ Opció recomanada: Alpine Linux LXC (Ultra lleuger)
- **Només 512 MB RAM i 8 GB disk**
- **6 minuts de 0 a aplicació funcionant**
- Consulta la guia ràpida: **[ALPINE-QUICKSTART.md](ALPINE-QUICKSTART.md)**

### 🐧 Alternativa: Ubuntu/Debian LXC (Més familiar)
- **2 GB RAM i 20 GB disk**
- Consulta la guia completa: **[DEPLOY.md](DEPLOY.md)**

Ambdues opcions utilitzen Docker amb volums persistents per la base de dades.

## 📦 Tecnologies utilitzades

- **Frontend:** HTML5, CSS3, JavaScript (Vanilla)
- **Backend:** Node.js + Express
- **Base de dades:** SQLite (better-sqlite3)
- **API REST:** JSON

## 🛠️ Funcionalitats

### Pàgina Principal (index.html)
- ✅ Visualitzar tots els projectes amb targetes
- ✅ Crear nous projectes
- ✅ Prioritats amb colors (Urgent, High, Medium, Low)
- ✅ Barres de progrés per projecte
- ✅ Clic en projecte per veure detalls
- ✅ Tasques generals (no associades a projectes)
- ✅ Brain Dump amb notes i descripcions

### Vista de Detall del Projecte (project-detail.html)
- ✅ Header amb nom, prioritat, status i classe
- ✅ Propietats (Progrés amb barra visual, Timeline)
- ✅ Descripció del projecte (editable)
- ✅ Recursos/Referències (llista d'enllaços editable)
- ✅ Gestor de tasques específic del projecte amb columnes:
  - Nom de la tasca (amb checkbox)
  - Prioritat (Low, Medium, High)
  - Tipus (Planning, Illustrate, Development)
  - Estat (Not started, Need changes, Done)
- ✅ Totes les dades es guarden a SQLite

## 📂 Estructura de fitxers

```
examen/
├── server.js                      # Servidor Express + API REST
├── index.html                     # Pàgina principal amb llistat de projectes
├── project-detail.html            # Vista de detall de cada projecte
├── departament-informatica.html   # Còpia del frontend principal
├── package.json                   # Dependències Node.js
├── departament.db                 # Base de dades SQLite (es crea automàticament)
└── README.md                      # Aquest fitxer
```

## 🗄️ Estructura de la Base de Dades

### Taula: `p    | Tipus    | Descripció                    |
|----------------|----------|-------------------------------|
| id             | INTEGER  | Clau primària (auto-increment)|
| name           | TEXT     | Nom del projecte              |
| class          | TEXT     | Classe (1SMX, 2DAM, etc.)     |
| priority       | TEXT     | urgent, high, medium, low     |
| progress       | INTEGER  | Percentatge de progrés (0-100)|
| status         | TEXT     | Estat del projecte            |
| description    | TEXT     | Descripció del projecte       |
| timeline_start | TEXT     | Data d'inici                  |
| timeline_end   | TEXT     | Data de finalització          |
| resources      | TEXT     | Recursos/enllaços del projecte|
| created_at     | DATETIME | Data de creació               |

### Taula: `tasks`
| Camp       | Tipus    | Descripció                    |
|------------|----------|-------------------------------|
| id         | INTEGER  | Clau primària (auto-increment)|
| text       | TEXT     | Descripció de la tasca        |
| completed  | INTEGER  | 0 = pendent, 1 = completada   |
| priority   | TEXT     | low, medium, high             |
| status     | TEXT     | Not started, Need changes, Done|
| project_id | INTEGER  | ID del projecte (FK) o NULL   |
| completed  | INTEGER  | 0 = pendent, 1 = completada   |
| created_at | DATETIME | Data de creació               |

## 🔌 Endpoints de l'API

### Projectes
- `GET /api/projects` - Obtenir tots els projectes
- `GET /api/projects/:id` - Obtenir un projecte específic
- `POST /api/projects` - Crear un nou projecte
- `PUT /api/projects/:id` - Actualitzar un projecte
- `DELETE /api/projects/:id` - Eliminar un projecte

### Tasques
- `GET /api/tasks` - Obtenir totes les tasques
- `POST /api/tasks` - Crear una nova tasca
- `PUT /api/tasks/:id` - Actualitzar una tasca
- `DELETE /api/tasks/:id` - Eliminar una tasca

## 🔧 Mode desenvolupament

Si vols que el servidor es reiniciï automàticament quan facis canvis:

```bash
npm run dev
```

## 📝 Notes

- Les dades es guarden permanentment a `departament.db`
- Si esborres `departament.db`, es tornarà a crear amb dades inicials
- El servidor corre al port 3000 per defecte

## ⚠️ Solució de problemes

Si tens problemes instal·lant `better-sqlite3`, prova:

```bash
npm install --build-from-source
```

O alternativament, pots usar `sqlite3` canviant al `package.json`.
# depinfo
