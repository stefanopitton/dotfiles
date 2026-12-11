# Dotfiles

This repository contains my configuration files and scripts
for various command-line tools and applications.

## Usage

### Prerequisites

The following software are required to follow along with the usage of this project.

- [`stow`](https://www.gnu.org/software/stow/): used to manage symlink.

### Setting

Clone the repository in `$HOME`:

```sh
git clone https://github.com/stefanopitton/dotfiles.git ~/dotfiles
```

Create the required symlinks:

```sh
cd dotfiles
./install.sh
```

The installation script will generate the required folders in the `$HOME` directory
and use the `stow` command
to link every file in this project into its associated folder.

By creating symlink of the single files inside this project
instead of sym-linking the folders directly,
we ensure that files or folders created into the directory
used in the `install.sh` script are not automatically reported
by git.

Please, remember that every time a new file is added in this project, the installation
script has to be executed again.

### Secrets

Secrets are not tracked by any file, like the `.env` one for example,
and are all contained in a secret folder with `600` permission.
To ensure that no secrets are unintentionally committed:

1. Install the [gitleaks](https://github.com/gitleaks/gitleaks).

1. Create a git pre-commit hook:

   ```sh
   touch .git/hooks/pre-commit
   echo "!/bin/sh " >> .git/hooks/pre-commit
   echo "exec gitleaks git --pre-commit --staged --redact -v" >> .git/hooks/pre-commit
   ```

1. Make the hook executable `chmod +x .git/hooks/pre-commit`.

## Acknowledgments

This project has been inspired by various sources in the open-source community.
Special thanks to the developers and contributors of the tools and plugins used
in this configuration.

## License

This project is licensed under the MIT License.
