# ─── .bash_aliases ───────────────────────────────────────────────────────

# ls colors
hidden=".gitignore .old"
for file in $hidden; do
  export LS_COLORS="$LS_COLORS:*$file=00;90"
done
unset hidden file

# 777 folders
export LS_COLORS="$LS_COLORS:ow=01;34;48;2;69;71;90:tw=01;34;48;2;69;71;90:st=01;34"

# options
if [[ $- == *i* ]]; then
  bind 'set colored-stats on'          # Colors during completion
  bind 'set completion-ignore-case on' # Ignore case during completion
  bind 'set show-all-if-unmodified on' # Show matches immediately
fi

# prompt
if [[ "$EUID" -eq 0 ]]; then
  PS1='\[\033[01;31m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w \$\[\033[00m\] '
else
  PS1='\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w \$\[\033[00m\] '
fi

# variables
export LANG=fr_FR.UTF-8
export LANGUAGE=$LANG
export LC_ALL=$LANG
export EDITOR=vim
export VISUAL=$EDITOR

# ─── aliases ─────────────────────────────────────────────────────────────

alias ls='ls --color=auto'                                   # Add color
alias l='ls -lh'                                             # Detailed list
alias la='ls -lhA'                                           # List including hidden files
alias lr='ls -lLhR'                                          # Recursive list
alias lra='ls -lhRA'                                         # Recursive list including hidden files
alias lrt='ls -lLhrt'                                        # List by date
alias lrta='ls -lLhrtA'                                      # List by date including hidden files
alias dus='du -sh * | sort -hr'                              # Sort by size
alias grep='grep -i --color=auto'                            # Case-insensitive grep
alias zgrep='zgrep -i --color=auto'                          # Grep in compressed files
alias psp='ps -eaf | grep -v grep | grep'                    # Search for a process
alias pst='ps -o pid,etime,cmd -C'                           # Show time details for a process
alias iostat='iostat -m --human'                             # Human-readable iostat
alias ifc='ip -br -c addr | grep -v lo'                      # IP addresses (ifconfig is deprecated)
alias ssp='ss -tunlH | grep'                                 # Search for a port (ssp <port>)
alias pubip='curl -s -4 https://ipecho.net/plain ; echo'     # Public IP
alias df='df -h -x tmpfs -x devtmpfs -x overlay -x efivarfs' # df without irrelevant mounts
alias halt='sudo halt -p'                                    # System shutdown
alias reboot='sudo reboot'                                   # Reboot

# sudo
[[ "$EUID" -ne 0 ]] && alias root='sudo -s'

# ssh keygen
alias genkey='ssh-keygen -t ed25519 -a 100'
alias genkeyrsa='ssh-keygen -t rsa -b 4096 -a 100'

# ─── optional applications ───────────────────────────────────────────────

# apt: deb package manager
if command -v apt &>/dev/null; then
  alias apt='sudo apt'
  alias upgrade='sudo apt update && sudo apt full-upgrade && sudo apt -y autoremove'
fi

# colordiff : diff with color
if command -v colordiff &>/dev/null; then
  alias diff='colordiff'
fi

# dnf: rpm package manager
if command -v dnf &>/dev/null; then
  alias dnf='sudo dnf'
  alias upgrade='sudo dnf -y upgrade && sudo dnf -y autoremove'
fi

# dust: enhanced du
if command -v dust &>/dev/null; then
  alias dust='dust -rb'
fi

# fd: enhanced find
if command -v fdfind &>/dev/null; then
  alias fd='fdfind -HI -E .git'
  export FZF_DEFAULT_COMMAND='fdfind -HI -E .git'
elif command -v fd &>/dev/null; then
  alias fd='fd -HI -E .git'
  export FZF_DEFAULT_COMMAND='fd -HI -E .git'
fi

# fzf: fuzzy finder
if command -v fzf &>/dev/null; then
  eval "$(fzf --bash)"
  export FZF_DEFAULT_OPTS="--color=16"
fi

# htop: better top
if command -v htop &>/dev/null; then
  alias top='htop'
fi

# ncdu: better du
if command -v ncdu &>/dev/null; then
  alias ncdu='ncdu --color dark'
fi

# rg: faster than grep
if command -v rg &>/dev/null; then
  alias rg='rg -i --no-ignore'
fi

# tty-clock: CLI clock
if command -v tty-clock &>/dev/null; then
  alias clock='tty-clock -c -f %d/%m/%Y'
fi

# ufw: uncomplicated firewall
if command -v ufw &>/dev/null; then
  alias ufw='sudo ufw'
  alias ufws='sudo ufw status numbered'
fi

# vim: vi improved
if command -v vim &>/dev/null; then
  alias vi='vim -O'
fi

# zoxide: enhanced cd
if [[ "$EUID" -ne 0 ]] && command -v zoxide &>/dev/null; then
  eval "$(zoxide init bash)"
fi

# ─── functions ───────────────────────────────────────────────────────────

# cleanlog: clean up systemd logs (cleanlog <days>)
cleanlog() { [[ -n "$1" ]] && sudo journalctl --vacuum-time="${1}"d; }

# cpsave: copy a file or directory with a .old suffix
cpsave() { cp -Rp "$1" "${1%/}.old"; }

# diskbench: test disk write speed
diskbench() {
  dd if=/dev/zero of=testfile bs=64M count=16 oflag=direct status=progress
  rm testfile
}

# gencert : create a certificate with certbot
if command -v certbot &>/dev/null; then
  gencert() { sudo certbot certonly --standalone -d "$1"; }
fi

# newuser : create service account
newuser() {
  sudo adduser --no-create-home -q --disabled-password --comment "" "$1"
  echo "Utilisateur $1 créé. ID : $(id -u "$1")"
}

# tarc/tarx: create/extract tar.gz archives
tarc() { for file in "$@"; do tar czvf "${file%/}.tar.gz" "$file"; done; }
tarx() { for file in "$@"; do tar xzvf "$file"; done; }

# zipd: create one zip archive per given file/directory
if command -v zip &>/dev/null; then
  zipd() { for file in "$@"; do /usr/bin/zip -r "${file%/}.zip" "$file"; done; }
fi

# ─── scripts ─────────────────────────────────────────────────────────────

# Turn scripts into aliases
scripts=~/.local/scripts
if [[ -d $scripts ]]; then
  for i in "$scripts"/*; do
    scr=${i##*/}
    # shellcheck disable=SC2139,SC2086
    [[ -f "$scripts/$scr/$scr.sh" ]] && alias $scr="$scripts/$scr/$scr.sh"
  done
  unset scr i scripts
fi
