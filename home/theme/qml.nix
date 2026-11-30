{ lib, writeText }:
with lib;
let
  theme = import ../../common/theme.nix;

  capitalize = s: toUpper (substring 0 1 s) + substring 1 (-1) s;

  flatten =
    prefix: attrs:
    concatLists (
      mapAttrsToList (
        name: value:
        let
          key = if prefix == "" then name else prefix + capitalize name;
        in
        if isAttrs value then flatten key value else [ (nameValuePair key value) ]
      ) attrs
    );

  property =
    { name, value }:
    if isInt value then
      "readonly property int ${name}: ${toString value}"
    else if hasPrefix "#" value then
      ''readonly property color ${name}: "${value}"''
    else
      ''readonly property string ${name}: "${value}"'';

  properties =
    flatten "" theme.colors
    ++ flatten "font" theme.fonts
    ++ flatten "radius" theme.radius
    ++ flatten "border" theme.border
    ++ flatten "spacing" theme.spacing;
in
writeText "Theme.qml" ''
  pragma Singleton
  import QtQuick
  import Quickshell

  Singleton {
  ${concatMapStrings (p: "    ${property p}\n") properties}}
''
