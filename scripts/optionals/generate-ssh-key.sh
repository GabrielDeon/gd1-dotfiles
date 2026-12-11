#!/usr/bin/env bash
set -euo pipefail

if ! command -v ssh-keygen >/dev/null; then
  printf 'ssh-keygen is required.\n' >&2
  exit 1
fi

printf 'Key type [ed25519] (ed25519/rsa): ' >&2
IFS= read -r key_type
key_type=${key_type:-ed25519}
case "$key_type" in
  ed25519) key_options=(-t ed25519) ;;
  rsa) key_options=(-t rsa -b 4096) ;;
  *)
    printf 'Choose ed25519 or rsa.\n' >&2
    exit 1
    ;;
esac

printf 'GitHub email or key comment (optional): ' >&2
IFS= read -r comment

default_path="$HOME/.ssh/id_$key_type"
while true; do
  printf 'Private key path [%s]: ' "$default_path" >&2
  IFS= read -r key_path
  key_path=${key_path:-$default_path}
  if [[ $key_path == '~/'* ]]; then
    key_path="$HOME/${key_path:2}"
  fi

  if [[ ! -e $key_path && ! -L $key_path && ! -e $key_path.pub && ! -L $key_path.pub ]]; then
    break
  fi
  printf 'A key file already exists at %s or %s.pub. Choose another path.\n' "$key_path" "$key_path" >&2
done

umask 077
mkdir -p -- "$(dirname -- "$key_path")"
printf 'Press Enter at both passphrase prompts to leave it empty.\n' >&2
ssh-keygen -q "${key_options[@]}" -C "$comment" -f "$key_path"

printf 'Public key saved to %s.pub\n' "$key_path" >&2
while true; do
  printf 'Show the public key for GitHub? [y/N]: ' >&2
  IFS= read -r show_key || break
  case "${show_key,,}" in
    y|yes)
      sed 's/[[:blank:]]*$//' -- "$key_path.pub"
      break
      ;;
    n|no|'') break ;;
    *) printf 'Please answer yes or no.\n' >&2 ;;
  esac
done
