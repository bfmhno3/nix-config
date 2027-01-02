kind: rule:
let
  matchers = name: map (props: { ${name}._props = props; }) (rule.${name} or [ ]);
in
{
  ${kind} =
    removeAttrs rule [
      "match"
      "exclude"
    ]
    // {
      _children = matchers "match" ++ matchers "exclude";
    };
}
