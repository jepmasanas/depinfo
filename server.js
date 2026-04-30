const express = require('express');
const Database = require('better-sqlite3');
const cors = require('cors');
const path = require('path');
const fs = require('fs');
const basicAuth = require('express-basic-auth');
const bcrypt = require('bcrypt');

const app = express();
const PORT = 3000;

// Middleware
app.use(cors());
app.use(express.json());

// ========== AUTENTICACIÓ ==========
// Carregar usuaris del fitxer users.json
const usersFile = path.join(__dirname, 'users.json');
let users = {};

if (fs.existsSync(usersFile)) {
    try {
        users = JSON.parse(fs.readFileSync(usersFile, 'utf8'));
        console.log(`🔐 Autenticació habilitada amb ${Object.keys(users).length} usuari(s)`);
    } catch (error) {
        console.error('❌ Error carregant usuaris:', error.message);
    }
} else {
    console.warn('⚠️  Fitxer users.json no trobat. Executa: node generate-user.js <username> <password>');
}

// Middleware d'autenticació Basic Auth
app.use(basicAuth({
    authorizer: (username, password) => {
        const userHash = users[username];
        
        // Si l'usuari no existeix, retornem false
        if (!userHash) {
            return false;
        }
        
        // Comparem la contrasenya amb bcrypt de forma síncrona
        return bcrypt.compareSync(password, userHash);
    },
    challenge: true, // Mostra el popup de login
    realm: 'Departament Informàtica', // Text que es mostra al popup
}));

app.use(express.static(__dirname));

// Configurar path de la base de dades (persistent en Docker)
const dbDir = path.join(__dirname, 'data');
if (!fs.existsSync(dbDir)) {
  fs.mkdirSync(dbDir, { recursive: true });
}
const dbPath = path.join(dbDir, 'departament.db');

// Inicialitzar base de dades
const db = new Database(dbPath);

// Crear taules si no existeixen
db.exec(`
  CREATE TABLE IF NOT EXISTS projects (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    class TEXT NOT NULL,
    priority TEXT NOT NULL,
    progress INTEGER DEFAULT 0,
    status TEXT DEFAULT 'In progress',
    description TEXT,
    timeline_start TEXT,
    timeline_end TEXT,
    resources TEXT,
    archived INTEGER DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS tasks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    text TEXT NOT NULL,
    completed INTEGER DEFAULT 0,
    priority TEXT DEFAULT 'medium',
    status TEXT DEFAULT 'Not started',
    responsables TEXT DEFAULT '',
    project_id INTEGER,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
  );

  CREATE TABLE IF NOT EXISTS brain_dump (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    description TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS department_links (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    links TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
  );
`);

// Inserir dades inicials si les taules estan buides
const projectCount = db.prepare('SELECT COUNT(*) as count FROM projects').get();
if (projectCount.count === 0) {
    const insertProject = db.prepare(`
        INSERT INTO projects (name, class, priority, progress, status, description, timeline_start, timeline_end, resources, archived)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `);
    
    insertProject.run(
        'Breakout', 
        '1SMX', 
        'urgent', 
        25, 
        'In progress', 
        'Dia 27 de maig de 2026 - Tot 1SMX, tota la tarda, mirar auca', 
        '2026-04-01', 
        '2026-05-27', 
        JSON.stringify([
            { description: 'Repositori GitHub', url: 'https://github.com/breakout-game' },
            { description: 'Tutorial Breakout MDN', url: 'https://developer.mozilla.org/en-US/docs/Games/Tutorials/2D_Breakout_game_pure_JavaScript' }
        ]),
        0
    );
    
    insertProject.run(
        'Crèdit Síntesi', 
        '2SMX', 
        'high', 
        33, 
        'In progress', 
        '', 
        '2026-03-15', 
        '2026-06-15', 
        JSON.stringify([
            { description: 'Drive del projecte', url: 'https://drive.google.com/drive/folders/example' },
            { description: 'Documentació', url: 'https://docs.google.com/document/example' }
        ]),
        0
    );
    
    insertProject.run(
        'Projecte Final DAM', 
        '2DAM', 
        'medium', 
        50, 
        'In progress', 
        '', 
        '2026-02-01', 
        '2026-07-01', 
        '[]',
        0
    );
}

// Inserir enllaços de departament inicials si la taula està buida
const linksCount = db.prepare('SELECT COUNT(*) as count FROM department_links').get();
if (linksCount.count === 0) {
    const insertLinks = db.prepare(`
        INSERT INTO department_links (links)
        VALUES (?)
    `);
    
    insertLinks.run(
        JSON.stringify([
            { description: 'Moodle Departament', url: 'https://moodle.exemple.cat' },
            { description: 'Drive Compartit', url: 'https://drive.google.com/drive/folders/exemple' },
            { description: 'Calendari Academic', url: 'https://calendar.google.com/exemple' }
        ])
    );
}

const taskCount = db.prepare('SELECT COUNT(*) as count FROM tasks').get();
if (taskCount.count === 0) {
    const insertTask = db.prepare(`
        INSERT INTO tasks (text, completed)
        VALUES (?, ?)
    `);
    
    insertTask.run('Revisar codi del Breakout', 0);
    insertTask.run('Preparar presentació Crèdit Síntesi', 0);
    insertTask.run('Documentar API del projecte final', 1);
}

// ========== ENDPOINTS PROJECTES ==========

// Obtenir tots els projectes
app.get('/api/projects', (req, res) => {
    try {
        const archived = req.query.archived === 'true' ? 1 : 0;
        const projects = db.prepare('SELECT * FROM projects WHERE archived = ? ORDER BY created_at DESC').all(archived);
        res.json(projects);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Obtenir un projecte per ID
app.get('/api/projects/:id', (req, res) => {
    try {
        const project = db.prepare('SELECT * FROM projects WHERE id = ?').get(req.params.id);
        if (project) {
            res.json(project);
        } else {
            res.status(404).json({ error: 'Projecte no trobat' });
        }
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Crear un nou projecte
app.post('/api/projects', (req, res) => {
    try {
        const { name, class: projectClass, priority, progress, status, description, timeline_start, timeline_end, resources } = req.body;
        
        const insert = db.prepare(`
            INSERT INTO projects (name, class, priority, progress, status, description, timeline_start, timeline_end, resources)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        `);
        
        const result = insert.run(
            name, 
            projectClass, 
            priority, 
            progress || 0, 
            status || 'In progress',
            description || '',
            timeline_start || '',
            timeline_end || '',
            resources || ''
        );
        const newProject = db.prepare('SELECT * FROM projects WHERE id = ?').get(result.lastInsertRowid);
        
        res.status(201).json(newProject);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Actualitzar un projecte
app.put('/api/projects/:id', (req, res) => {
    try {
        const { name, class: projectClass, priority, progress, status, description, timeline_start, timeline_end, resources } = req.body;
        
        const update = db.prepare(`
            UPDATE projects 
            SET name = ?, class = ?, priority = ?, progress = ?, status = ?, description = ?, timeline_start = ?, timeline_end = ?, resources = ?
            WHERE id = ?
        `);
        
        const result = update.run(
            name, 
            projectClass, 
            priority, 
            progress, 
            status, 
            description || '',
            timeline_start || '',
            timeline_end || '',
            resources || '',
            req.params.id
        );
        
        if (result.changes > 0) {
            const updatedProject = db.prepare('SELECT * FROM projects WHERE id = ?').get(req.params.id);
            res.json(updatedProject);
        } else {
            res.status(404).json({ error: 'Projecte no trobat' });
        }
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Eliminar un projecte
app.delete('/api/projects/:id', (req, res) => {
    try {
        const result = db.prepare('DELETE FROM projects WHERE id = ?').run(req.params.id);
        
        if (result.changes > 0) {
            res.json({ message: 'Projecte eliminat correctament' });
        } else {
            res.status(404).json({ error: 'Projecte no trobat' });
        }
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Arxivar un projecte
app.put('/api/projects/:id/archive', (req, res) => {
    try {
        const result = db.prepare('UPDATE projects SET archived = 1 WHERE id = ?').run(req.params.id);
        
        if (result.changes > 0) {
            const project = db.prepare('SELECT * FROM projects WHERE id = ?').get(req.params.id);
            res.json(project);
        } else {
            res.status(404).json({ error: 'Projecte no trobat' });
        }
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Desarxivar un projecte
app.put('/api/projects/:id/unarchive', (req, res) => {
    try {
        const result = db.prepare('UPDATE projects SET archived = 0 WHERE id = ?').run(req.params.id);
        
        if (result.changes > 0) {
            const project = db.prepare('SELECT * FROM projects WHERE id = ?').get(req.params.id);
            res.json(project);
        } else {
            res.status(404).json({ error: 'Projecte no trobat' });
        }
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// ========== ENDPOINTS TASQUES ==========

// Obtenir totes les tasques (opcionalament filtrades per projecte)
app.get('/api/tasks', (req, res) => {
    try {
        const projectId = req.query.project_id;
        let tasks;
        
        if (projectId) {
            tasks = db.prepare('SELECT * FROM tasks WHERE project_id = ? ORDER BY created_at DESC').all(projectId);
        } else {
            tasks = db.prepare('SELECT * FROM tasks WHERE project_id IS NULL ORDER BY created_at DESC').all();
        }
        
        res.json(tasks);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Crear una nova tasca
app.post('/api/tasks', (req, res) => {
    try {
        const { text, completed, priority, status, responsables, project_id } = req.body;
        
        const insert = db.prepare(`
            INSERT INTO tasks (text, completed, priority, status, responsables, project_id)
            VALUES (?, ?, ?, ?, ?, ?)
        `);
        
        const result = insert.run(
            text, 
            completed || 0, 
            priority || 'medium', 
            status || 'Not started',
            responsables || '',
            project_id || null
        );
        const newTask = db.prepare('SELECT * FROM tasks WHERE id = ?').get(result.lastInsertRowid);
        
        res.status(201).json(newTask);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Actualitzar una tasca
app.put('/api/tasks/:id', (req, res) => {
    try {
        const { text, completed, priority, status, responsables } = req.body;
        
        const update = db.prepare(`
            UPDATE tasks 
            SET text = ?, completed = ?, priority = ?, status = ?, responsables = ?
            WHERE id = ?
        `);
        
        const result = update.run(
            text, 
            completed ? 1 : 0, 
            priority || 'medium',
            status || 'Not started',
            responsables || '',
            req.params.id
        );
        
        if (result.changes > 0) {
            const updatedTask = db.prepare('SELECT * FROM tasks WHERE id = ?').get(req.params.id);
            res.json(updatedTask);
        } else {
            res.status(404).json({ error: 'Tasca no trobada' });
        }
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Eliminar una tasca
app.delete('/api/tasks/:id', (req, res) => {
    try {
        const result = db.prepare('DELETE FROM tasks WHERE id = ?').run(req.params.id);
        
        if (result.changes > 0) {
            res.json({ message: 'Tasca eliminada correctament' });
        } else {
            res.status(404).json({ error: 'Tasca no trobada' });
        }
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// ========== ENDPOINTS BRAIN DUMP ==========

// Obtenir totes les notes del Brain Dump
app.get('/api/braindump', (req, res) => {
    try {
        const notes = db.prepare('SELECT * FROM brain_dump ORDER BY created_at DESC').all();
        res.json(notes);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Crear una nova nota al Brain Dump
app.post('/api/braindump', (req, res) => {
    try {
        const { title, description } = req.body;
        
        const insert = db.prepare(`
            INSERT INTO brain_dump (title, description)
            VALUES (?, ?)
        `);
        
        const result = insert.run(title, description || '');
        const newNote = db.prepare('SELECT * FROM brain_dump WHERE id = ?').get(result.lastInsertRowid);
        
        res.status(201).json(newNote);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Actualitzar una nota del Brain Dump
app.put('/api/braindump/:id', (req, res) => {
    try {
        const { title, description } = req.body;
        
        const update = db.prepare(`
            UPDATE brain_dump 
            SET title = ?, description = ?
            WHERE id = ?
        `);
        
        const result = update.run(title, description, req.params.id);
        
        if (result.changes > 0) {
            const updatedNote = db.prepare('SELECT * FROM brain_dump WHERE id = ?').get(req.params.id);
            res.json(updatedNote);
        } else {
            res.status(404).json({ error: 'Nota no trobada' });
        }
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Eliminar una nota del Brain Dump
app.delete('/api/braindump/:id', (req, res) => {
    try {
        const result = db.prepare('DELETE FROM brain_dump WHERE id = ?').run(req.params.id);
        
        if (result.changes > 0) {
            res.json({ message: 'Nota eliminada correctament' });
        } else {
            res.status(404).json({ error: 'Nota no trobada' });
        }
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// ========== ENDPOINTS ENLLAÇOS DEPARTAMENT ==========

// Obtenir enllaços del departament
app.get('/api/department-links', (req, res) => {
    try {
        const links = db.prepare('SELECT * FROM department_links ORDER BY id DESC LIMIT 1').get();
        res.json(links || { id: 1, links: '[]' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Actualitzar enllaços del departament
app.put('/api/department-links', (req, res) => {
    try {
        const { links } = req.body;
        
        // Comprovar si existeix un registre
        const existing = db.prepare('SELECT * FROM department_links LIMIT 1').get();
        
        if (existing) {
            const update = db.prepare('UPDATE department_links SET links = ? WHERE id = ?');
            update.run(links, existing.id);
        } else {
            const insert = db.prepare('INSERT INTO department_links (links) VALUES (?)');
            insert.run(links);
        }
        
        const updated = db.prepare('SELECT * FROM department_links ORDER BY id DESC LIMIT 1').get();
        res.json(updated);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// Servir el fitxer HTML
app.get('/', (req, res) => {
    res.sendFile(path.join(__dirname, 'index.html'));
});

// Iniciar servidor
app.listen(PORT, () => {
    console.log(`🚀 Servidor executant-se a http://localhost:${PORT}`);
    console.log(`📊 Base de dades: departament.db`);
});

// Tancar base de dades quan es tanqui el servidor
process.on('SIGINT', () => {
    db.close();
    console.log('\n👋 Servidor tancat. Base de dades desconnectada.');
    process.exit(0);
});
