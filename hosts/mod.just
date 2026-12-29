flake := justfile_directory()

# Run on the mainland build server: build racknerd there, then activate it over SSH
deploy-racknerd:
    nh os switch {{quote(flake + "#racknerd")}} --target-host bfmhno3@198.44.31.116

# Build azure locally, then push and activate it over SSH
deploy-azure:
    nh os switch {{quote(flake + "#azure")}} --target-host joe@20.48.110.89 --use-substitutes --elevation-strategy passwordless

# Build rpi5 locally, then push and activate it over SSH
deploy-rpi5:
    nh os switch {{quote(flake + "#rpi5")}} --target-host bfmhno3@rpi5.mesh --use-substitutes --elevation-strategy passwordless

# Build wsl2 locally, then push and activate it over SSH
deploy-wsl2:
    nh os switch {{quote(flake + "#wsl2")}} --target-host joe@wsl2.mesh --use-substitutes --elevation-strategy passwordless
