# シェル関数

# クリップボードへコピー（macOS / WSL / Wayland / X11 を自動判別）
copy_clipboard() {
  if command -v pbcopy >/dev/null 2>&1; then
    pbcopy
  elif command -v clip.exe >/dev/null 2>&1; then
    clip.exe
  elif [[ -x /mnt/c/Windows/System32/clip.exe ]]; then
    /mnt/c/Windows/System32/clip.exe
  elif command -v wl-copy >/dev/null 2>&1; then
    wl-copy
  elif command -v xclip >/dev/null 2>&1; then
    xclip -selection clipboard
  else
    cat >/dev/null
    return 1
  fi
}

# 会員登録用メールアドレスを生成（catch-all ドメイン向け）
#   mkaddr amazon  => amazon-7k2x@<MKADDR_DOMAIN>
# ドメインは env.local.zsh で MKADDR_DOMAIN を設定する
mkaddr() {
  setopt localoptions extendedglob
  local service="${1-}"
  local domain="${MKADDR_DOMAIN-}"
  local len="${MKADDR_RANDOM_LEN:-4}"
  if [[ -z "$service" ]]; then
    echo "usage: mkaddr <service-name>" >&2
    return 1
  fi
  if [[ -z "$domain" ]]; then
    echo "mkaddr: MKADDR_DOMAIN が未設定です（zsh/env.local.zsh で export してください）" >&2
    return 1
  fi
  if [[ "$domain" != [a-z0-9]*([a-z0-9.-])[a-z0-9] || "$domain" != *.* ]]; then
    echo "mkaddr: MKADDR_DOMAIN の形式が不正です: $domain" >&2
    return 1
  fi
  if [[ "$len" != <1-32> ]]; then
    echo "mkaddr: MKADDR_RANDOM_LEN は 1〜32 の整数で指定してください: $len" >&2
    return 1
  fi
  # local-part に使えない文字を除去し小文字化
  service="${${service:l}//[^a-z0-9]/}"
  if [[ -z "$service" ]]; then
    echo "mkaddr: サービス名に英数字が含まれていません" >&2
    return 1
  fi
  # local-part は 64 文字まで (RFC 5321)
  if (( ${#service} + 1 + len > 64 )); then
    echo "mkaddr: サービス名が長すぎます（local-part が 64 文字を超えます）" >&2
    return 1
  fi
  local rnd
  rnd="$(LC_ALL=C tr -dc 'a-z0-9' </dev/urandom | head -c "$len")"
  if [[ ${#rnd} -ne $len || "$rnd" != [a-z0-9]## ]]; then
    echo "mkaddr: 乱数の生成に失敗しました" >&2
    return 1
  fi
  local addr="${service}-${rnd}@${domain}"
  if print -rn -- "$addr" | copy_clipboard; then
    echo "$addr  (copied)"
  else
    echo "$addr"
  fi
}
