const bcrypt = require('bcrypt');
const fs = require('fs');
const path = require('path');

// Script per generar nous usuaris amb contrasenyes hashejades

async function generateUser(username, password) {
  const saltRounds = 10;
  const hashedPassword = await bcrypt.hash(password, saltRounds);
  
  const usersFile = path.join(__dirname, 'users.json');
  let users = {};
  
  // Llegir usuaris existents si el fitxer existeix
  if (fs.existsSync(usersFile)) {
    const content = fs.readFileSync(usersFile, 'utf8');
    users = JSON.parse(content);
  }
  
  // Afegir o actualitzar usuari
  users[username] = hashedPassword;
  
  // Guardar fitxer
  fs.writeFileSync(usersFile, JSON.stringify(users, null, 2));
  
  console.log(`✅ Usuari "${username}" ${fs.existsSync(usersFile) && Object.keys(users).length > 1 ? 'actualitzat' : 'creat'} correctament!`);
  console.log(`Hash generat: ${hashedPassword}`);
}

// Executar amb arguments de línia de comandes
const args = process.argv.slice(2);

if (args.length !== 2) {
  console.log('ℹ️  Ús: node generate-user.js <username> <password>');
  console.log('Exemple: node generate-user.js admin password123');
  process.exit(1);
}

const [username, password] = args;
generateUser(username, password);
