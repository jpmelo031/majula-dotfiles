# Passo a passo: do Arch pro CachyOS

O sistema novo nasce limpo: só vem o que está nas listas de pacotes e no backup. Dá pra ler este arquivo no celular durante a instalação.

| O quê | Onde fica | Volta com |
|---|---|---|
| Visual, atalhos, teclado, equalizadores, boot, desempenho | neste repo | `bootstrap.sh` |
| Arte do Dark Souls II já pronta (53 MB, sem instalar o jogo) | backup | `restore` |
| SSH, conversas com o Claude, projetos, navegador, OBS, saves, Wi-Fi, Bluetooth | backup, criptografado | `restore` |
| Jogos | ficam de fora | Steam, quando quiser |

## Antes de formatar

1. Feche o navegador, a Steam, o OBS e o Discord.
2. Num terminal, com o pendrive do backup montado (abra ele no Dolphin):

   ```bash
   cd ~/Projects/majula-dotfiles
   migrate/backup --list                    # mostra o que entra, sem gravar nada
   migrate/backup /run/media/$USER/NOME     # NOME é o nome do pendrive
   ```

3. Escolha uma senha que você não esqueça. **Sem ela o backup não abre.** Anote fora do notebook.
4. Só siga se a última parte disser `Done`. Ela abre o backup de novo para conferir.
5. Faça uma segunda cópia da pasta `majula-backup-...`, no celular por exemplo. Pendrive falha.
6. Confira no GitHub se o repo está atualizado.

## Instalar o CachyOS

Entrar no pendrive: **F10** (ou Esc) ao ligar. O F2 deste teclado está quebrado, então, se precisar da BIOS, rode `systemctl reboot --firmware-setup` no Arch. O Secure Boot já está desligado.

As teclas 5 e 6 também não funcionam: use o teclado numérico com o Num Lock ligado, principalmente na senha.

| Tela | Escolha |
|---|---|
| Idioma | American English (os menus aqui são em inglês) |
| Fuso | America/Sao_Paulo |
| Teclado | Portuguese (Brazil), ABNT2 |
| Bootloader | **Limine** |
| Disco | o **Kingston SA400** de 224 GB, "Erase disk". Confira o nome: os pendrives também aparecem |
| Sistema de arquivos | **btrfs**: permite voltar o sistema a um ponto anterior se uma atualização der errado |
| Swap | sem partição de swap (o CachyOS usa a memória comprimida) |
| Desktop | **No Desktop**. O Majula instala o Hyprland, e nada do visual do CachyOS fica sobrando |
| Usuário | **`juuj`**, igual ao de hoje. As conversas com o Claude são guardadas pelo caminho da pasta |
| Nome do computador | `pssk` |

## Depois do primeiro boot

Aparece uma tela preta pedindo login. É o esperado.

1. Entre com o seu usuário e conecte no Wi-Fi com `nmtui`.
2. Plugue o pendrive do backup e descubra o nome dele com `lsblk` (algo como `sdb1`):

   ```bash
   sudo mkdir -p /mnt/pen
   sudo mount -o uid=1000,gid=1000 /dev/sdb1 /mnt/pen   # num pendrive ext4, sem o "-o ..."
   bash /mnt/pen/majula-backup-*/restore
   ```

3. Monte o desktop:

   ```bash
   cd ~/Projects/majula-dotfiles
   ./bootstrap.sh
   ```

4. `reboot`. Deve aparecer a tela do Dark Souls II e depois o desktop.

Se algo der errado, rode `claude` dentro de `~/Projects/majula-dotfiles`: as conversas antigas estão lá (`claude --resume`).

## Conferir

- [ ] Tela de loading do DS2 no boot, e depois o desktop direto
- [ ] `Super + R` abre o menu da fogueira com a fonte do jogo
- [ ] Shift + teclado numérico digita `! @ # $ %`, e AltGr + F1 / F4 fazem F2 / F5
- [ ] Monitor LG na esquerda, com o brilho acompanhando o do notebook
- [ ] Headset, caixinha AL-5290 e alto-falante carregam cada um o seu equalizador (Attune spells)
- [ ] "OBS Clips" abre no monitor e o F9 salva os últimos 30 s
- [ ] `ssh termux` entra no celular, e `gh auth status` mostra a conta
- [ ] `systemctl status majula-scheduler` está ativo

Vai pedir login de novo: Claude Code, Steam, Discord, Spotify e talvez algum site.

Tudo certo? Apague `~/majula-migrate` (tem as senhas de Wi-Fi dentro).

## Se o boot quebrar

Segure uma tecla ao ligar para ver o menu do Limine:

- **linux-cachyos-lts** liga com texto e sem a tela do DS2.
- **Snapshots** volta o sistema para antes da última atualização (se os snapshots do btrfs estiverem ligados).
