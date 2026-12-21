// Depois do Nebula gerar o distribution.json, troca o link de cada mod que existe
// no Modrinth pelo link oficial do Modrinth (cdn.modrinth.com). Assim o repositório
// só hospeda o que não está no Modrinth (mods próprios, configs, bibliotecas do Fabric).
// Uso: node trocar-links-modrinth.mjs <pasta modpack> <BASE_URL>
import fs from 'node:fs'
import path from 'node:path'
import crypto from 'node:crypto'

const [root, baseUrl] = process.argv.slice(2)
const distroPath = path.join(root, 'distribution.json')
const distro = JSON.parse(fs.readFileSync(distroPath, 'utf8'))

const modules = []
const walk = (list) => { for (const m of list ?? []) { modules.push(m); walk(m.subModules) } }
for (const s of distro.servers) walk(s.modules)

const localFile = (url) => url.startsWith(baseUrl) ? path.join(root, decodeURIComponent(url.slice(baseUrl.length))) : null
const bySha1 = new Map()
for (const m of modules) {
    const f = m.artifact?.url && localFile(m.artifact.url)
    if (f && f.endsWith('.jar') && m.type !== 'Library' && fs.existsSync(f)) {
        const sha1 = crypto.createHash('sha1').update(fs.readFileSync(f)).digest('hex')
        bySha1.set(sha1, { m, f })
    }
}

const res = await fetch('https://api.modrinth.com/v2/version_files', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'User-Agent': 'projeto-launcher-modpack-tools' },
    body: JSON.stringify({ hashes: [...bySha1.keys()], algorithm: 'sha1' })
})
if (!res.ok) throw new Error('Modrinth respondeu ' + res.status)
const found = await res.json()

let trocados = 0
for (const [sha1, version] of Object.entries(found)) {
    const file = version.files.find(x => x.hashes.sha1 === sha1)
    if (file) { bySha1.get(sha1).m.artifact.url = file.url; trocados++ }
}
fs.writeFileSync(distroPath, JSON.stringify(distro, null, 2))

// Lista do que precisa ficar no repositório (tudo que ainda aponta para o BASE_URL).
const hospedar = modules.map(m => m.artifact?.url && localFile(m.artifact.url)).filter(Boolean)
fs.writeFileSync(path.join(root, 'hospedar.txt'), hospedar.map(f => path.relative(root, f)).join('\n') + '\n')
console.log(`Mods com link do Modrinth: ${trocados}. Arquivos hospedados no GitHub: ${hospedar.length}.`)
for (const { f } of bySha1.values()) if (hospedar.includes(f)) console.log('  fora do Modrinth: ' + path.basename(f))
