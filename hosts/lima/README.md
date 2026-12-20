# Lima VM (aarch64-linux)

Та же dev-VM, что `utm` (`profiles/nixos/vm.nix`, home-manager из `hosts/utm/home.nix`),
но в [Lima](https://lima-vm.io) и без nix на маке: нужен только brew.

```bash
hosts/lima/install.sh          # brew install lima, создать VM, nixos-rebuild boot, рестарт
hosts/lima/install.sh switch   # после правок конфига: nixos-rebuild switch
limactl shell lima             # зайти
```

Как это работает:

1. VM создаётся из шаблона [nixos-lima](https://github.com/nixos-lima/nixos-lima)
   (готовый образ NixOS для Lima) с пользователем `andrei`, uid 501, дом `/home/andrei`.
2. Рабочее дерево репо (вместе с незакоммиченными файлами) копируется в `/tmp/dot-nix`
   внутри VM, там же собирается `.#lima`.
3. Если внутри обновился `flake.lock`, скрипт кладёт его обратно в репо.

Размер VM: `CPUS=6 MEMORY=12 DISK=100 hosts/lima/install.sh` (только при создании).
Имя инстанса — `NAME=...`.

Отличия от `utm`: загрузчик и разметка — как в образе nixos-lima (GRUB EFI, `/` по
метке `nixos`, растягивается сама), вместо disko. Пользователя создаёт lima-init,
поэтому `users.mutableUsers = true`. sudo — с паролем: пользователь создаётся без
него, так что при первом запуске скрипт попросит задать пароль (`passwd` в госте)
до пересборки, а дальше sudo в `nixos-rebuild` спрашивает его в терминале. Домашний каталог мака
смонтирован в VM только на чтение (`/Users/andrei`).

## Рабочий стол (RDP)

В VM работает xrdp с XFCE, порт 3389 Lima сама пробрасывает на мак. Клиент —
Windows App (ставит `install.sh`), PC name `localhost` (порт по
умолчанию, 3389 — не порт ssh), пользователь `andrei` и пароль, заданный скриптом.

## SSH

Скрипт создаёт VM с постоянным портом ssh на маке — `60022` (`SSH_PORT=...`).
Чтобы заходить как `ssh lima` (и из JetBrains Gateway и пр.), в `~/.ssh/config`:

```
Host lima
  HostName 127.0.0.1
  Port 60022
  User andrei
  IdentityFile ~/.lima/_config/user
  # после пересоздания VM ключ хоста новый
  StrictHostKeyChecking no
  UserKnownHostsFile /dev/null
```

Для VM, созданной раньше (порт ssh и zsh в `limactl shell` — скрипт задаёт их только при создании):

```bash
limactl stop lima
limactl edit lima --set '.ssh.localPort = 60022 | .user.shell = "/run/current-system/sw/bin/zsh"'
limactl start lima
```

Удалить VM: `limactl delete -f lima`.

## Свой флейк внутри VM

Если VM нужно дополнить своими модулями (рабочие CA, прокси, кэши, пакеты), то
`install.sh` ставит её как есть, а дальше её конфиг живёт в отдельном флейке
внутри самой VM. Он расширяет `lima` через `extendModules`:

```nix
# ~/vm-flake/flake.nix (внутри VM)
{
  inputs = {
    dot-nix.url = "github:andvarfolomeev/dot-nix";
    # тот же nixpkgs, что у VM: одна ревизия, одна копия в store
    nixpkgs.follows = "dot-nix/nixpkgs";
  };

  outputs =
    { dot-nix, ... }:
    {
      nixosConfigurations.lima = dot-nix.nixosConfigurations.lima.extendModules {
        modules = [ ./local.nix ];
      };
    };
}
```

`local.nix` — обычный NixOS-модуль, как в `hosts/utm/README.md` («Использование
из другого флейка»). Применить и обновить — изнутри VM:

```bash
cd ~/vm-flake
git init && git add -A                       # флейк видит только файлы под git
sudo nixos-rebuild switch --flake .#lima
nix flake update dot-nix && sudo nixos-rebuild switch --flake .#lima
```

После этого **не запускай `install.sh switch` с мака**: он соберёт `.#lima` из этого
репо без твоих модулей и откатит то, что они задают (CA, прокси, кэши).
Пересоздать VM: `install.sh`, затем снова `switch` своего флейка внутри неё.

Если в сети есть TLS-инспекция, первая сборка падает на скачивании с GitHub: в
стоковом образе корпоративного CA ещё нет. Тогда один раз собери руками с
временным бандлом, дальше CA задаёт твой модуль (`security.pki.certificateFiles`):

```bash
cat /etc/ssl/certs/ca-certificates.crt ./corp-ca.pem > /tmp/ca.pem
sudo env NIX_SSL_CERT_FILE=/tmp/ca.pem nixos-rebuild switch --flake .#lima
```
