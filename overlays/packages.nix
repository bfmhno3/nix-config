{ metaRulesSrc }:
final: _prev:
import ../pkgs {
  pkgs = final;
  inherit metaRulesSrc;
}
