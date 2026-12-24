# dotfiles

A bare git repo in `~/.dotfiles` with `$HOME` as its work tree. Files are
committed and pushed by hand. This repo is public.

## Never run these

The work tree is the whole home folder.

- `dots clean` can delete untracked files, which is nearly everything in it.
- `dots checkout -f` and `dots reset --hard` overwrite local versions.
- `dots add -A` and `dots add .` stage the whole home folder. Add files by name.

## Set up a PC (fish)

1. Clone the repo and create the `dots` command:

   ```fish
   git clone --bare git@github.com:stevedowling/dotfiles.git ~/.dotfiles
   alias --save dots 'git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
   dots config status.showUntrackedFiles no
   dots config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
   dots fetch
   dots branch --set-upstream-to=origin/main main
   ```

2. Move the existing git config aside, then check out:

   ```fish
   mv ~/.gitconfig ~/.gitconfig.bak
   dots checkout
   ```

   If git lists other files that would be overwritten, move those aside too and
   run `dots checkout` again. It changes nothing until there are no clashes.

3. Identity, signing and credential helpers are already in the repo. If
   `~/.gitconfig.bak` has anything else this PC needs, put it in
   `~/.gitconfig.local`.

4. Turn on the gitleaks check:

   ```fish
   sudo pacman -S --needed pre-commit
   install -Dm755 ~/.local/share/dotfiles-setup/pre-commit ~/.dotfiles/hooks/pre-commit
   ```

## Daily use

```fish
dots pull
dots add ~/.config/some/file
dots commit -m "Describe the change"
dots push
```

## Claude Work

A second Claude Desktop instance with its own login, data folder
(`~/.config/Claude-work`) and icon. It runs a renamed copy of the app from
`~/.local/lib/claude-work`. A pacman hook rebuilds that copy when
`claude-desktop` is updated.

1. Install `claude-desktop`.
2. Copy the icon from the other PC. It is not kept in this repo.

   ```fish
   mkdir -p ~/.local/share/icons
   scp OTHER_PC:.local/share/icons/claude-work.png ~/.local/share/icons/
   ```

3. Run the installer:

   ```fish
   ~/.local/share/dotfiles-setup/claude-work/install.sh
   ```

The installer also adds a KWin window rule. Without it, the Work window shows the
stock icon and the name "Claude". Quit and reopen Claude Work after installing.

If Claude Work is open during an update, the rebuild is skipped. Quit it and run
`claude-work-refresh`.
