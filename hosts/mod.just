flake := justfile_directory()

# Run on the mainland build server: build racknerd there, then activate it over SSH
deploy-racknerd:
    nh os switch {{quote(flake + "#racknerd")}} --target-host bfmhno3@198.44.31.116

# Build azure locally, then push and activate it over SSH
deploy-azure:
    nh os switch {{quote(flake + "#azure")}} --target-host joe@20.48.110.89 --use-substitutes --elevation-strategy passwordless
