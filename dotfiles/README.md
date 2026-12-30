# Kali Dotfiles Manager

Modular and idempotent dotfiles manager for Kali Linux supporting multiple profiles, dry-runs, fast config switching, and status inspection.

## Profiles

- `minimal`: Core CLI utilities (`git`, `curl`, `zsh`)
- `developer`: Development and shell tools (`git`, `curl`, `zsh`, `vim`, `tmux`)
- `server`: Server and monitoring utilities (`curl`, `tmux`, `htop`)
- `lab`: Networking and packet inspection tools (`git`, `curl`, `tmux`, `nmap`, `tcpdump`)

## Usage

```bash
# Install or apply a profile
./install.sh --profile developer

# Preview actions without making changes
./install.sh --profile server --dry-run

# Switch active profile and ~/.zshrc symlink without running package checks
./install.sh --profile lab --config-only

# View active profile (~/.dotfiles_profile) and available profiles
./install.sh --status

# Run verification suite
./test.sh
