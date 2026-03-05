const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

// Configuración
const packageJsonPath = path.join(__dirname, '..', 'package.json');
const packageJson = require(packageJsonPath);
const currentVersion = packageJson.version; // ej: "1.4.29"

// Extraer argumentos (mensaje del commit)
const args = process.argv.slice(2);
const commitMessageParam = args.length > 0 ? args.join(' ') : 'Nueva versión automática';

console.log(`\n🚀 Iniciando proceso de release automático...`);
console.log(`📦 Versión actual en package.json: v${currentVersion}`);

// 1. Lógica para incrementar versión estrictamente X.X.XX
// Separamos la versión por puntos
let [major, minor, patch] = currentVersion.split('.').map(Number);

// Incrementamos el patch
patch++;

// Regla estricta: si el patch llega a 100, se reinicia a 0 y el minor sube 1
if (patch >= 100) {
    patch = 0;
    minor++;
}

// Formateamos para que siempre tenga 2 dígitos el patch (e.g. 01, 05, 99)
const formattedPatch = patch.toString().padStart(2, '0');
const newVersion = `${major}.${minor}.${formattedPatch}`;

console.log(`✨ Nueva versión calculada: v${newVersion}`);

// 2. Actualizar package.json
packageJson.version = newVersion;
fs.writeFileSync(packageJsonPath, JSON.stringify(packageJson, null, 2) + '\n', 'utf8');
console.log('✅ package.json actualizado con éxito.');

// 3. Ejecutar comandos Git
const commitMessage = `release: v${newVersion} - ${commitMessageParam}`;

try {
    console.log('\n⚙️ Ejecutando comandos Git...\n');

    console.log('➜ git add .');
    execSync('git add .', { stdio: 'inherit' });

    console.log(`➜ git commit -m "${commitMessage}"`);
    execSync(`git commit -m "${commitMessage}"`, { stdio: 'inherit' });

    console.log(`➜ git tag v${newVersion}`);
    execSync(`git tag v${newVersion}`, { stdio: 'inherit' });

    // Detact current branch
    const currentBranch = execSync('git branch --show-current').toString().trim() || 'main';

    console.log(`➜ git push origin ${currentBranch} --tags`);
    execSync(`git push origin ${currentBranch} --tags`, { stdio: 'inherit' });

    console.log(`\n🎉 RELEASE v${newVersion} COMPLETADA EXITOSAMENTE 🎉`);
} catch (error) {
    console.error('\n❌ ERROR AL EJECUTAR COMANDOS GIT:', error.message);
    console.log('Revertiendo versión en package.json para no corromper estado...');
    packageJson.version = currentVersion;
    fs.writeFileSync(packageJsonPath, JSON.stringify(packageJson, null, 2) + '\n', 'utf8');
    process.exit(1);
}
