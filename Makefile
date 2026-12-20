UNAME := $(shell uname)

ifeq ($(UNAME), Darwin)
run:
	sudo darwin-rebuild switch --flake . --show-trace

test:
	darwin-rebuild check --flake .
else
run:
	sudo nixos-rebuild switch --flake . --show-trace

boot:
	sudo nixos-rebuild boot --flake .

test:
	nixos-rebuild test --flake .
endif

update:
	nix flake update
