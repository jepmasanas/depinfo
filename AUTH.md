# 🔐 Autenticació del Departament d'Informàtica

## Descripció

El sistema utilitza **HTTP Basic Authentication** amb contrasenyes xifrades mitjançant **bcrypt**. Quan accedeixes a l'aplicació, el navegador mostrarà un popup per introduir usuari i contrasenya.

## Credencials per defecte

```
Usuari: admin
Contrasenya: minions26
```

## Gestió d'usuaris

### Crear un nou usuari

Utilitza l'script `generate-user.js` per crear nous usuaris:

```bash
node generate-user.js <usuari> <contrasenya>
```

**Exemple:**
```bash
node generate-user.js professor password123
```

### Modificar la contrasenya d'un usuari existent

Executa el mateix comandament amb el mateix nom d'usuari però diferent contrasenya:

```bash
node generate-user.js admin novacontrasenya
```

### Eliminar un usuari

Edita manualment el fitxer `users.json` i elimina la línia corresponent a l'usuari:

```json
{
  "admin": "$2b$10$ce/Pi05zzA5Giu2L8p4lQOl.58zqoFFjLtUN4OxZxLOFJr4OGYmbq",
  "professor": "$2b$10$abc123..." 
}
```

## Fitxers relacionats

- **users.json** - Conté els usuaris i contrasenyes xifrades
- **generate-user.js** - Script per generar nous usuaris
- **server.js** - Conté la lògica d'autenticació

## Seguretat

⚠️ **Important:**
- Les contrasenyes estan xifrades amb bcrypt (salt rounds: 10)
- **NO** comparteixis el fitxer `users.json` públicament
- Considera afegir `users.json` al `.gitignore` si utilitzes Git

## Desactivar l'autenticació (desenvolupament)

Si necessites desactivar temporalment l'autenticació, comenta aquestes línies al `server.js`:

```javascript
// app.use(basicAuth({
//   ...
// }));
```

## Tancar la sessió

Per tancar la sessió i que aparegui de nou el popup de login:
- **Chrome/Edge**: Tanca el navegador completament
- **Firefox**: Eines > Esborrar dades recents > Cookies i sessions actives
