# 🔌 Documentació de l'API REST

## 📍 Base URL

```
http://localhost:3000/api
```

---

## 📁 ENDPOINTS - PROJECTES

### 1️⃣ Obtenir tots els projectes

```http
GET /api/projects
```

**Resposta exitosa (200):**
```json
[
  {
    "id": 1,
    "name": "Breakout",
    "class": "1SMX",
    "priority": "urgent",
    "progress": 25,
    "status": "In progress",
    "description": "Dia 27 de maig de 2026 - Tot 1SMX, tota la tarda, mirar auca",
    "timeline_start": null,
    "timeline_end": null,
    "resources": null,
    "created_at": "2024-01-15 10:30:00"
  }
]
```

---

### 2️⃣ Obtenir un projecte per ID

```http
GET /api/projects/:id
```

**Paràmetres:**
- `id` (integer) - ID del projecte

**Resposta exitosa (200):**
```json
{
  "id": 1,
  "name": "Breakout",
  "class": "1SMX",
  "priority": "urgent",
  "progress": 25,
  "status": "In progress",
  "description": "Dia 27 de maig de 2026 - Tot 1SMX, tota la tarda, mirar auca",
  "timeline_start": "2024-05-01",
  "timeline_end": "2024-05-27",
  "resources": "https://github.com/breakout\nDocumentació oficial",
  "created_at": "2024-01-15 10:30:00"
}
```

**Error (404):**
```json
{
  "error": "Projecte no trobat"
}
```

---

### 3️⃣ Crear un nou projecte

```http
POST /api/projects
Content-Type: application/json
```

**Body:**
```json
{
  "name": "Nou Projecte",
  "class": "2DAM",
  "priority": "high",
  "progress": 0,
  "status": "In progress",
  "description": "Descripció del projecte",
  "timeline_start": "2024-01-15",
  "timeline_end": "2024-06-30",
  "resources": "https://github.com/projecte\nRecursos addicionals"
}
```

**Camps obligatoris:**
- `name` (string)
- `class` (string)
- `priority` (string): `urgent`, `high`, `medium`, `low`

**Camps opcionals:**
- `progress` (integer 0-100, default: 0)
- `status` (string, default: "In progress")
- `description` (string, default: "")
- `timeline_start` (string format ISO date, default: "")
- `timeline_end` (string format ISO date, default: "")
- `resources` (string multiline, default: "")

**Resposta exitosa (201):**
```json
{
  "id": 4,
  "name": "Nou Projecte",
  "class": "2DAM",
  "priority": "high",
  "progress": 0,
  "status": "In progress",
  "description": "Descripció del projecte",
  "timeline_start": "2024-01-15",
  "timeline_end": "2024-06-30",
  "resources": "https://github.com/projecte\nRecursos addicionals",
  "created_at": "2024-01-15 14:25:00"
}
```

---

### 4️⃣ Actualitzar un projecte

```http
PUT /api/projects/:id
Content-Type: application/json
```

**Paràmetres:**
- `id` (integer) - ID del projecte

**Body:**
```json
{
  "name": "Projecte Actualitzat",
  "class": "2DAM",
  "priority": "medium",
  "progress": 50,
  "status": "In progress",
  "description": "Nova descripció",
  "timeline_start": "2024-02-01",
  "timeline_end": "2024-07-15",
  "resources": "Nous recursos"
}
```

**Resposta exitosa (200):**
```json
{
  "id": 1,
  "name": "Projecte Actualitzat",
  "class": "2DAM",
  "priority": "medium",
  "progress": 50,
  "status": "In progress",
  "description": "Nova descripció",
  "timeline_start": "2024-02-01",
  "timeline_end": "2024-07-15",
  "resources": "Nous recursos",
  "created_at": "2024-01-15 10:30:00"
}
```

**Error (404):**
```json
{
  "error": "Projecte no trobat"
}
```

---

### 5️⃣ Eliminar un projecte

```http
DELETE /api/projects/:id
```

**Paràmetres:**
- `id` (integer) - ID del projecte

**Resposta exitosa (200):**
```json
{
  "message": "Projecte eliminat correctament"
}
```

**Error (404):**
```json
{
  "error": "Projecte no trobat"
}
```

**Nota:** Quan elimines un projecte, també s'eliminen totes les tasques associades (CASCADE).

---

## ✅ ENDPOINTS - TASQUES

### 1️⃣ Obtenir tasques

```http
GET /api/tasks
GET /api/tasks?project_id=1
```

**Query parameters opcionals:**
- `project_id` (integer) - Filtra tasques d'un projecte específic
  - Si no s'especifica: retorna tasques globals (project_id IS NULL)
  - Si s'especifica: retorna tasques del projecte

**Resposta exitosa (200):**
```json
[
  {
    "id": 1,
    "text": "Revisar codi del Breakout",
    "completed": 0,
    "priority": "high",
    "status": "In progress",
    "project_id": 1,
    "created_at": "2024-01-15 11:00:00"
  }
]
```

---

### 2️⃣ Crear una nova tasca

```http
POST /api/tasks
Content-Type: application/json
```

**Body:**
```json
{
  "text": "Nova tasca",
  "completed": 0,
  "priority": "medium",
  "status": "Not started",
  "project_id": 1
}
```

**Camps obligatoris:**
- `text` (string)

**Camps opcionals:**
- `completed` (integer 0 o 1, default: 0)
- `priority` (string: `low`, `medium`, `high`, default: "medium")
- `status` (string: `Not started`, `Need changes`, `Done`, default: "Not started")
- `project_id` (integer o null, default: null)
  - Si és null: tasca global
  - Si és integer: tasca associada al projecte

**Resposta exitosa (201):**
```json
{
  "id": 5,
  "text": "Nova tasca",
  "completed": 0,
  "priority": "medium",
  "status": "Not started",
  "project_id": 1,
  "created_at": "2024-01-15 15:45:00"
}
```

---

### 3️⃣ Actualitzar una tasca

```http
PUT /api/tasks/:id
Content-Type: application/json
```

**Paràmetres:**
- `id` (integer) - ID de la tasca

**Body:**
```json
{
  "text": "Tasca actualitzada",
  "completed": 1,
  "priority": "high",
  "status": "Done"
}
```

**Resposta exitosa (200):**
```json
{
  "id": 1,
  "text": "Tasca actualitzada",
  "completed": 1,
  "priority": "high",
  "status": "Done",
  "project_id": 1,
  "created_at": "2024-01-15 11:00:00"
}
```

**Error (404):**
```json
{
  "error": "Tasca no trobada"
}
```

---

### 4️⃣ Eliminar una tasca

```http
DELETE /api/tasks/:id
```

**Paràmetres:**
- `id` (integer) - ID de la tasca

**Resposta exitosa (200):**
```json
{
  "message": "Tasca eliminada correctament"
}
```

**Error (404):**
```json
{
  "error": "Tasca no trobada"
}
```

---

## 🧠 ENDPOINTS - BRAIN DUMP

### 1️⃣ Obtenir totes les notes

```http
GET /api/braindump
```

**Resposta exitosa (200):**
```json
[
  {
    "id": 1,
    "title": "Idea per al projecte",
    "description": "Implementar funcionalitat de cerca avançada",
    "created_at": "2024-01-15 12:30:00"
  }
]
```

---

### 2️⃣ Crear una nova nota

```http
POST /api/braindump
Content-Type: application/json
```

**Body:**
```json
{
  "title": "Nova idea",
  "description": "Descripció detallada de la idea"
}
```

**Camps obligatoris:**
- `title` (string)

**Camps opcionals:**
- `description` (string, default: "")

**Resposta exitosa (201):**
```json
{
  "id": 2,
  "title": "Nova idea",
  "description": "Descripció detallada de la idea",
  "created_at": "2024-01-15 16:20:00"
}
```

---

### 3️⃣ Actualitzar una nota

```http
PUT /api/braindump/:id
Content-Type: application/json
```

**Paràmetres:**
- `id` (integer) - ID de la nota

**Body:**
```json
{
  "title": "Títol actualitzat",
  "description": "Descripció actualitzada"
}
```

**Resposta exitosa (200):**
```json
{
  "id": 1,
  "title": "Títol actualitzat",
  "description": "Descripció actualitzada",
  "created_at": "2024-01-15 12:30:00"
}
```

**Error (404):**
```json
{
  "error": "Nota no trobada"
}
```

---

### 4️⃣ Eliminar una nota

```http
DELETE /api/braindump/:id
```

**Paràmetres:**
- `id` (integer) - ID de la nota

**Resposta exitosa (200):**
```json
{
  "message": "Nota eliminada correctament"
}
```

**Error (404):**
```json
{
  "error": "Nota no trobada"
}
```

---

## 🔧 Errors Generals

### Error 500 - Error del Servidor

```json
{
  "error": "Missatge d'error específic"
}
```

**Causes comunes:**
- Error de base de dades
- Camps obligatoris no proporcionats
- Valors invàlids
- Errors de connexió

---

## 📝 Exemples d'Ús amb JavaScript

### Obtenir tots els projectes

```javascript
async function getProjects() {
    const response = await fetch('http://localhost:3000/api/projects');
    const projects = await response.json();
    console.log(projects);
}
```

### Crear un nou projecte

```javascript
async function createProject() {
    const response = await fetch('http://localhost:3000/api/projects', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            name: 'Projecte API',
            class: '2DAM',
            priority: 'high',
            progress: 0
        })
    });
    const newProject = await response.json();
    console.log(newProject);
}
```

### Actualitzar un projecte

```javascript
async function updateProject(id) {
    const response = await fetch(`http://localhost:3000/api/projects/${id}`, {
        method: 'PUT',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            name: 'Projecte Actualitzat',
            class: '2DAM',
            priority: 'medium',
            progress: 75,
            status: 'In progress'
        })
    });
    const updated = await response.json();
    console.log(updated);
}
```

### Eliminar un projecte

```javascript
async function deleteProject(id) {
    const response = await fetch(`http://localhost:3000/api/projects/${id}`, {
        method: 'DELETE'
    });
    const result = await response.json();
    console.log(result);
}
```

### Crear tasca associada a un projecte

```javascript
async function createProjectTask(projectId) {
    const response = await fetch('http://localhost:3000/api/tasks', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            text: 'Tasca del projecte',
            priority: 'high',
            status: 'In progress',
            project_id: projectId
        })
    });
    const task = await response.json();
    console.log(task);
}
```

### Obtenir tasques d'un projecte

```javascript
async function getProjectTasks(projectId) {
    const response = await fetch(`http://localhost:3000/api/tasks?project_id=${projectId}`);
    const tasks = await response.json();
    console.log(tasks);
}
```

---

## 🧪 Testing amb cURL

### Crear un projecte

```bash
curl -X POST http://localhost:3000/api/projects \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test Project",
    "class": "2DAM",
    "priority": "high",
    "progress": 0
  }'
```

### Obtenir tots els projectes

```bash
curl http://localhost:3000/api/projects
```

### Actualitzar un projecte

```bash
curl -X PUT http://localhost:3000/api/projects/1 \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Updated Project",
    "class": "2DAM",
    "priority": "medium",
    "progress": 50,
    "status": "In progress"
  }'
```

### Eliminar un projecte

```bash
curl -X DELETE http://localhost:3000/api/projects/1
```

---

**📚 Documentació generada per al Gestor de Projectes del Departament d'Informàtica**
