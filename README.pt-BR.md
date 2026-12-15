# Rook para R36S (port PortMaster)

Port PortMaster do [Rook](https://github.com/AsyncFinn/rook), a
reimplementação open source da engine do Roblox para jogar offline, feito
para o R36S com dArkOSRE / firmwares da família ArkOS (KMSDRM, sem
Wayland/X11).

**Download:** pegue o `rook.zip` na [release mais recente](../../releases/latest)
e copie **sem extrair** para `roms/tools/PortMaster/autoinstall/` no cartão.
Abra o PortMaster para instalar e depois abra o **Rook** no menu Ports. Um
place de exemplo já vem incluso para testar o vídeo. Para jogar o seu jogo,
coloque o arquivo `.rbxl` em `ports/rook/places/` (o primeiro arquivo da
pasta é o que abre).

> ⚠️ Compilado e testado sem tela (engine/Luau/física em emulação ARM), mas
> **ainda não testado num R36S físico**. Se der tela preta ou voltar pro
> menu, confira `ports/rook/log.txt` no cartão.

## O que muda em relação ao Rook original

- **Frontend SDL2**: o original usa winit, que não tem backend KMSDRM e não
  abre janela nos firmwares da família ArkOS. O frontend SDL2 renderiza
  offscreen com wgpu/GLES e apresenta cada frame 640×480 por textura
  streaming SDL2 no driver de vídeo `kmsdrm` — o mesmo caminho dos ports do
  PortMaster. Ativa sozinho quando não há Wayland/X11 (ou com `ROOK_SDL=1`).
- **Backend GLES do wgpu ligado** (o original é só Vulkan; o Mali-G31 não
  tem Vulkan utilizável via Panfrost) e limites do device ajustados ao que
  o adaptador reporta.
- 640×480, qualidade 1, teto de 30 FPS no launcher.
- Controles pelo gamepad SDL + mapeamento gptokeyb (`rook.gptk`).

Todas as mudanças estão em [`r36s.patch`](r36s.patch). O launcher e os
metadados do PortMaster estão em [`port/`](port/).

## Observações

- O Rook roda places **offline** a partir de arquivos `.rbxl`/`.rbxlx` seus
  (ex.: salvos do Roblox Studio em File → Save to File). Não conecta nos
  servidores do Roblox e não traz conteúdo do Roblox.
- 1 GB de RAM limita o tamanho dos places; places simples funcionam melhor.
- Sair: Select+Start.

## Licença

Rook é Apache-2.0. O patch e o empacotamento deste port seguem a mesma
licença.
