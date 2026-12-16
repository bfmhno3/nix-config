{ llm-agents }:
_final: prev: {
  # Packages from numtide/llm-agents.nix are reachable in modules as
  # pkgs.llm-agents.<attribute>.
  llm-agents = llm-agents.packages.${prev.stdenv.hostPlatform.system};
}
