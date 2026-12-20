# UTM VM (aarch64-linux)

Dev-VM: SSH, XFCE по `startx`, rootless docker, home-manager с shell-окружением
(`profiles/nixos/vm.nix`, `profiles/home/vm.nix`), бэкенд JetBrains Remote Development.

## Создание VM в UTM

1. Скачать **minimal ISO** для `aarch64` с https://nixos.org/download.
2. UTM → Create → **Virtualize** → Linux → Boot ISO image = скачанный ISO
   (Apple Virtualization не включать — нужен QEMU-бэкенд).
3. RAM 4–8 GB (на 4 GB установка проходит только с remount store, см. ниже), CPU 4, диск 32+ GB.
4. Опционально: Shared Directory → папка на маке (в госте появится в `/mnt/share`).
5. После создания: Network → **Shared Network** (по умолчанию).

## Установка

Конфиг копируется с мака по SSH, и все команды вставляются в терминал мака.

**1. В консоли VM** (установщик уже залогинен как `nixos`):

```bash
passwd   # временный пароль для SSH
ip a     # адрес вида 192.168.64.x
```

**2. На маке** — скопировать закоммиченное состояние репо (без `.git`, иначе
`sudo nix` ругается на владельца репозитория) и зайти в VM:

```bash
VM=192.168.64.x
git -C ~/github/dot-nix archive HEAD | ssh nixos@$VM 'mkdir -p dot-nix && tar -x -C dot-nix'
ssh nixos@$VM
```

**3. В SSH-сессии.** Разметка описана в `disko.nix` (диск `/dev/vda`, EFI 512M +
ext4) — disko её создаст, отформатирует и смонтирует в `/mnt`. **Диск будет стёрт.**
Сначала проверить `lsblk`: должен быть `vda` (иначе поправить `device` в `disko.nix`).

В установщике `/nix/store` лежит в tmpfs (`/nix/.rw-store`, по умолчанию 50% RAM) —
при 4 GB RAM его не хватает, поэтому сначала расширить. disko берётся из inputs
флейка (`--inputs-from .`), чтобы не качать вторую копию nixpkgs.

```bash
sudo mount -o remount,size=80% /nix/.rw-store
cd ~/dot-nix
sudo nix --extra-experimental-features 'nix-command flakes' run --inputs-from . disko -- \
  --mode destroy,format,mount --flake .#utm
sudo nixos-install --flake .#utm --no-root-passwd
sudo poweroff
```

**4.** В UTM вынуть ISO из CD/DVD (Clear), загрузиться.
Логин `andrei` / `nixos`, сразу `passwd`.

Дисплейного менеджера нет: VM грузится в консоль, XFCE запускается руками — `startx`.

## Обновление конфига

Репозиторий остаётся на маке: вычисление идёт на маке, сборка и активация — в VM
(`andrei` в `trusted-users`, поэтому копирование в store проходит).

```bash
cd ~/github/dot-nix
nix run nixpkgs#nixos-rebuild -- switch --flake .#utm \
  --target-host andrei@192.168.64.x --build-host andrei@192.168.64.x \
  --sudo --ask-sudo-password
```

Для удобства — `ssh-copy-id andrei@192.168.64.x` и `Host utm` в `~/.ssh/config`,
тогда хватит `--target-host utm --build-host utm`.

## Использование из другого флейка

VM можно собрать из своего флейка, не копируя этот репозиторий:
`extendModules` берёт готовую конфигурацию `utm` и добавляет к ней свои модули.

```nix
{
  inputs = {
    dot-nix.url = "github:andvarfolomeev/dot-nix";
    # свой nixpkgs = тот же, что у VM: одна ревизия, одна копия в store
    nixpkgs.follows = "dot-nix/nixpkgs";
  };

  outputs =
    { dot-nix, ... }:
    {
      nixosConfigurations.utm = dot-nix.nixosConfigurations.utm.extendModules {
        modules = [ ./local.nix ];
      };
    };
}
```

`local.nix` — обычный NixOS-модуль, home-manager-настройки — через
`home-manager.users.andrei`:

```nix
{ pkgs, ... }:
{
  environment.systemPackages = [ pkgs.jq ];
  home-manager.users.andrei.home.packages = [ pkgs.hello ];
}
```

Опции, которые здесь заданы без `mkDefault` (например, `networking.hostName`),
переопределяются через `lib.mkForce`. Обновление — так же, как выше, только из
каталога своего флейка; `nix flake update dot-nix` подтягивает новую версию.
