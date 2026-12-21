# Launcher do Projeto Cobblemon

Baseado no [Helios Launcher](https://github.com/dscalzi/HeliosLauncher) (licença MIT).
Aceita **conta original (Microsoft)** e **conta pirata (só o nick)**.

## Atualizar o modpack (o dia a dia)
1. Mude os mods no perfil "Fabric 1.21.1" do Modrinth App, como você já faz.
2. Rode `modpack-tools\atualizar-modpack.ps1` (botão direito > Executar com o PowerShell).
3. Pronto: quando os jogadores abrirem o launcher, ele baixa só o que mudou.

Mods que estão no Modrinth são baixados direto do Modrinth. Só o que não está lá
(como o CobblemonServerMods) fica hospedado neste repositório.

## Lançar uma versão nova do launcher (raro)
1. Aumente `version` no `package.json` (ex.: 1.0.0 → 1.0.1).
2. `npm run dist:win` gera `dist\ProjetoCobblemon-setup-<versão>.exe` e `latest.yml`.
3. Crie um release `v<versão>` no GitHub com esses dois arquivos. Quem já tem o launcher atualiza sozinho.

## Login original
`app/assets/js/ipcconstants.js` → `AZURE_CLIENT_ID`. Troque pelo ID do app do Azure do Projeto
quando a Microsoft aprovar (formulário: https://aka.ms/mce-reviewappid).

## Servidor
Com conta pirata o servidor precisa de `online-mode=false` e do mod **EasyAuth**
(jogador pirata faz `/register senha` e `/login senha`; conta original entra direto).
