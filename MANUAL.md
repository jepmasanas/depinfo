# 📖 Manual d'Usuari - Gestor de Projectes

## 🎯 Introducció

Aquesta aplicació és un gestor de projectes inspirat en Notion, dissenyat específicament per gestionar projectes del departament d'informàtica. Permet organitzar projectes, tasques i notes de forma visual i intuïtiva.

## 🏠 Pàgina Principal

Quan accedeixis a http://localhost:3000 veuràs tres seccions principals:

### 1️⃣ Projectes Actuals

**Funcionalitat:**
- Visualització de tots els projectes en targetes
- Cada targeta mostra:
  - Nom del projecte
  - Classe assignada (1SMX, 2DAM, etc.)
  - Prioritat amb color:
    - 🔴 Urgent (vermell)
    - 🟠 High (taronja)
    - 🟡 Medium (groc)
    - 🟢 Low (verd)
  - Barra de progrés visual
  - Estat actual

**Com utilitzar:**
1. **Crear projecte nou**: Clica el botó "+ Afegir Projecte"
   - Omple el formulari:
     - Nom del projecte
     - Classe (1SMX, 2SMX, 1DAM, 2DAM)
     - Prioritat (Urgent, High, Medium, Low)
     - Progrés inicial (0-100%)
2. **Veure detalls**: Clica qualsevol targeta de projecte
   - Et portarà a la pàgina de detall del projecte

### 2️⃣ Tasques

**Funcionalitat:**
- Llista de tasques generals no associades a cap projecte
- Gestió ràpida de tasques pendents

**Com utilitzar:**
1. Escriu la tasca a l'input "Afegeix una tasca..."
2. Prem Enter o clica "Afegir"
3. Marca/desmarca el checkbox per completar/reobrir
4. Clica la X per eliminar

### 3️⃣ Brain Dump

**Funcionalitat:**
- Espai per notes ràpides i idees
- Cada nota té títol i descripció

**Com utilitzar:**
1. Clica "+ Afegir Nota"
2. Omple:
   - Títol de la nota
   - Descripció (opcional)
3. Clica "Desar" per guardar
4. Les notes es mostren cronològicament

## 📋 Vista de Detall del Projecte

Quan cliques una targeta de projecte, s'obre la vista de detall amb tota la informació:

### 🎯 Header del Projecte

Mostra de forma destacada:
- Nom del projecte
- Badge de prioritat amb color
- Badge d'estat
- Classe assignada

### 📊 Propietats

**Progrés:**
- Barra visual del percentatge completat
- Mostra el % exacte

**Timeline:**
- Data d'inici
- Data de finalització prevista
- Si no hi ha dates, mostra "No definit"

### 📝 Descripció

**Funcionalitat:**
- Camp de text per descriure el projecte
- Permet incloure notes, objectius, requisits, etc.

**Com editar:**
1. Clica la icona ✏️ al costat de "Description"
2. S'obre un modal amb textarea
3. Escriu o modifica el text
4. Clica "Desar" per guardar els canvis

### 🔗 Resources / References

**Funcionalitat:**
- Llista d'enllaços i recursos del projecte
- Cada línia es converteix automàticament en un enllaç

**Com editar:**
1. Clica la icona ✏️ al costat de "Resources / References"
2. S'obre un modal amb textarea
3. Escriu cada recurs en una línia nova
   - Exemple:
     ```
     https://github.com/meu-projecte
     Documentació oficial: https://docs.example.com
     Drive del projecte: https://drive.google.com/...
     ```
4. Clica "Desar"
5. Els enllaços es mostraran com a llista navegable

### ✅ Task Manager

**Funcionalitat:**
- Gestor de tasques específic d'aquest projecte
- Taula amb columnes organitzades:
  - **Task**: Nom i checkbox
  - **Priority**: Low, Medium, High
  - **Type**: Planning, Illustrate, Development
  - **Status**: Not started, Need changes, Done

**Com utilitzar:**
1. **Afegir tasca**:
   - Clica "+ Add a task"
   - S'obre un formulari modal
   - Omple els camps:
     - Text de la tasca (obligatori)
     - Prioritat (desplegable)
     - Tipus (desplegable)
     - Estat (desplegable)
   - Clica "Desar"

2. **Marcar com completada**:
   - Clica el checkbox al costat del nom
   - El text es tatxa automàticament

3. **Eliminar tasca**:
   - Clica la icona 🗑️ a la dreta de la fila

### 🔙 Tornar

- Botó "← Tornar" a la part superior
- Et retorna a la pàgina principal

## 💾 Persistència de Dades

**Totes les dades es guarden automàticament:**
- Els projectes i totes les seves propietats
- Les tasques (generals i de projectes)
- Les notes del Brain Dump
- Les descripcions i recursos

**Base de dades:**
- SQLite (`departament.db`)
- Les dades persisteixen entre sessions
- No cal "guardar" manualment

## 🎨 Codis de Color

### Prioritats
- **🔴 Urgent**: Vermell (#ef4444) - Projectes crítics
- **🟠 High**: Taronja (#f97316) - Alta prioritat
- **🟡 Medium**: Groc (#eab308) - Prioritat mitja
- **🟢 Low**: Verd (#22c55e) - Baixa prioritat

### Estats de Tasques
- **Not started**: Gris (#6b7280)
- **Need changes**: Blau (#3b82f6)
- **Done**: Verd (#22c55e)

## 🛠️ Consells d'Ús

### Organització Recomanada

1. **Crea un projecte per cada activitat important:**
   - Marca la prioritat segons urgència
   - Assigna la classe corresponent

2. **Utilitza el Task Manager de cada projecte:**
   - Desglossa el projecte en tasques petites
   - Marca la prioritat i tipus de cada tasca
   - Actualitza l'estat segons avanços

3. **Omple la descripció del projecte:**
   - Objectius
   - Requisits
   - Notes importants
   - Data límit

4. **Afegeix recursos:**
   - Repositoris de codi
   - Documents compartits
   - Referències externes
   - Materials necessaris

5. **Usa el Brain Dump per:**
   - Idees que encara no són projectes
   - Notes ràpides
   - Recordatoris
   - Conceptes a desenvolupar

### Millors Pràctiques

- ✅ Actualitza el progrés dels projectes regularment
- ✅ Marca tasques com completades al finalitzar
- ✅ Revisa les prioritats cada setmana
- ✅ Afegeix dates al Timeline per controlar terminis
- ✅ Documenta bé els projectes amb descriptions clares

## ❓ Resolució de Problemes

### El servidor no arrenca
```powershell
# Comprova que tens les dependències instal·lades
npm install

# Inicia el servidor
npm start
```

### No es veuen els projectes
- Comprova que el servidor està executant-se
- Obre la consola del navegador (F12) per veure errors
- Assegura't que l'API està accessible a http://localhost:3000

### Els canvis no es guarden
- Revisa la consola del navegador per errors
- Comprova que el fitxer `departament.db` existeix
- Reinicia el servidor si cal

## 🚀 Funcions Avançades

### Filtre de Projectes per Prioritat
*Funcionalitat futura: Implementar filtres visuals*

### Cerca de Projectes
*Funcionalitat futura: Camp de cerca al header*

### Exportació de Dades
*Funcionalitat futura: Export a CSV/JSON*

### Gràfics de Progrés
*Funcionalitat futura: Dashboard amb estadístiques*

---

**Creat amb ❤️ pel departament d'informàtica**
