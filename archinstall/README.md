# archlinux install tips

## archinstall

```bash
archinstall \
  --config-url \
  https://github.com/Niakr1s/dotfiles/raw/refs/heads/arch/archinstall/user_configuration.json \
  --creds-url \
  https://github.com/Niakr1s/dotfiles/raw/refs/heads/arch/archinstall/user_credentials.json
```

Don't forget to set hostname and partition layout before hitting 'install'.

## Setting up wifi

```bash
iwctl device list
iwctl station list
iwctl station <NAME> connect <SSID>
```
