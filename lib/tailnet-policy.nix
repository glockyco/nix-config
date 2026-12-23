{
  lib,
  runCommand,
}:
{
  managedHosts,
  peers,
  grantDestinations ? null,
}:

let
  validTag = tag: builtins.isString tag && builtins.match "^tag:[a-z0-9-]+$" tag != null;

  normalizeHost =
    name: host:
    if !(host ? tailnet) || !(host.tailnet ? tag) then
      throw "managed host `${name}` omits host.tailnet.tag"
    else if !validTag host.tailnet.tag then
      throw "managed host `${name}` has an invalid tailnet tag"
    else
      {
        inherit name;
        inherit (host.tailnet) tag;
        reachable = host.tailnet.reachable or true;
      };

  normalizePeer =
    name: peer:
    if !(peer ? tag) then
      throw "tailnet peer `${name}` omits its tag"
    else if !validTag peer.tag then
      throw "tailnet peer `${name}` has an invalid tag"
    else if !(peer ? lifecycle) then
      throw "tailnet peer `${name}` omits its lifecycle"
    else if
      !(builtins.elem peer.lifecycle [
        "durable"
        "temporary"
      ])
    then
      throw "tailnet peer `${name}` has an invalid lifecycle"
    else if !(peer ? purpose) || !builtins.isString peer.purpose || peer.purpose == "" then
      throw "tailnet peer `${name}` omits its purpose"
    else
      {
        inherit name;
        inherit (peer) tag lifecycle purpose;
        reachable = true;
      };

  # A host record carries more than the policy needs, such as Git email
  # addresses. Read only the identity and tailnet facts, so the email guard
  # below inspects exactly what can reach the policy.
  tailnetHosts = lib.mapAttrs (
    _: host:
    builtins.intersectAttrs {
      name = null;
      username = null;
      tailnet = null;
    } host
  ) managedHosts;
  hostEntries = lib.mapAttrsToList normalizeHost tailnetHosts;
  peerEntries = lib.mapAttrsToList normalizePeer peers;
  entries = hostEntries ++ peerEntries;
  tags = map (entry: entry.tag) entries;

  unreachableTags = map (entry: entry.tag) (builtins.filter (entry: !entry.reachable) hostEntries);
  denyTargets = map (tag: "${tag}:22") unreachableTags;
  reachableTags = map (entry: entry.tag) (builtins.filter (entry: entry.reachable) entries);

  selectedGrantDestinations = if grantDestinations == null then reachableTags else grantDestinations;

  policy = {
    tagOwners = builtins.listToAttrs (
      map (tag: {
        name = tag;
        value = [ "autogroup:admin" ];
      }) tags
    );

    # Keep network reachability separate from login. Manage account keys in
    # each host's native service, not in Tailscale SSH policy.
    grants = [
      {
        src = [ "*" ];
        dst = selectedGrantDestinations;
        ip = [ "*" ];
      }
    ];

    tests = map (
      tag:
      {
        src = tag;
        proto = "tcp";
        accept = map (destination: "${destination}:22") reachableTags;
      }
      // lib.optionalAttrs (denyTargets != [ ]) { deny = denyTargets; }
    ) tags;
  };

  ruleDestinations = lib.concatMap (rule: rule.dst or [ ]) policy.grants;
  unreachableDestinations = builtins.filter (tag: builtins.elem tag unreachableTags) ruleDestinations;
  unknownDestinations = builtins.filter (tag: !(builtins.elem tag tags)) ruleDestinations;
  rendered = builtins.toJSON policy;
in
assert builtins.deepSeq hostEntries true;
assert builtins.deepSeq peerEntries true;
assert tags != [ ];
assert builtins.length tags == builtins.length (lib.unique tags);
assert unreachableDestinations == [ ];
assert unknownDestinations == [ ];
assert !(lib.hasInfix "@" (builtins.toJSON { inherit tailnetHosts peers; }));
assert !(lib.hasInfix "@" rendered);
runCommand "tailnet-policy"
  {
    passthru = {
      inherit
        policy
        reachableTags
        rendered
        unreachableTags
        ;
    };
  }
  ''
    mkdir -p "$out"
    printf '%s\n' ${lib.escapeShellArg rendered} > "$out/policy.hujson"
  ''
