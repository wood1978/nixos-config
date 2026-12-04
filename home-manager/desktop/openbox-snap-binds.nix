{ config, pkgs, inputs, ... }:

let
  # 若有明確指定 system，可確保與 Flake 鎖定版本一致；一般情況可直接用傳入的 pkgs
  nixpkgsPkgs =
    if inputs ? nixpkgs && pkgs ? stdenv
    then inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}
    else pkgs;

  snapFragment = nixpkgsPkgs.writeText "openbox-snap-binds.xml" ''
    <root>
      <keybind key="W-Right">
        <action name="Raise"/>
        <action name="If"><query target="default">
          <maximized>no</maximized>
          <maximizedvertical>yes</maximizedvertical>
        </query><then>
          <action name="Maximize"/>
        </then><else>
          <action name="If"><query target="default">
            <maximizedhorizontal>no</maximizedhorizontal>
          </query><then>
            <action name="Maximize"><direction>vertical</direction></action>
          </then></action>
          <action name="Unmaximize"><direction>horizontal</direction></action>
          <action name="If">
            <query target="default"><name>qterminal</name></query>
            <then><action name="MoveResizeTo"><width client="no">1/2</width></action></then>
            <else><action name="MoveResizeTo"><width client="no">1/2</width></action></else>
          </action>
          <action name="MoveResizeTo">
            <x client="no">50%</x>
            <x client="no">-0</x>
          </action>
        </else></action>
      </keybind>

      <keybind key="W-Left">
        <action name="Raise"/>
        <action name="If"><query target="default">
          <maximized>no</maximized>
          <maximizedvertical>yes</maximizedvertical>
        </query><then>
          <action name="Maximize"/>
        </then><else>
          <action name="If"><query target="default">
            <maximizedhorizontal>no</maximizedhorizontal>
          </query><then>
            <action name="Maximize"><direction>vertical</direction></action>
          </then></action>
          <action name="Unmaximize"><direction>horizontal</direction></action>
          <action name="If">
            <query target="default"><name>qterminal</name></query>
            <then><action name="MoveResizeTo"><width client="no">1/2</width></action></then>
            <else><action name="MoveResizeTo"><width client="no">1/2</width></action></else>
          </action>
          <action name="MoveResizeTo">
            <x client="no">0%</x>
            <x client="no">50%</x>
          </action>
        </else></action>
      </keybind>

      <keybind key="W-Up">
        <action name="Raise"/>
        <action name="If"><query target="default">
          <maximized>no</maximized>
          <maximizedhorizontal>yes</maximizedhorizontal>
        </query><then>
          <action name="Maximize"/>
        </then><else>
          <action name="If"><query target="default">
            <maximizedvertical>no</maximizedvertical>
          </query><then>
            <action name="Maximize"><direction>horizontal</direction></action>
          </then></action>
          <action name="Unmaximize"><direction>vertical</direction></action>
          <action name="If">
            <query target="default"><name>qterminal</name></query>
            <then><action name="MoveResizeTo"><height client="no">1/2</height></action></then>
            <else><action name="MoveResizeTo"><height client="no">1/2</height></action></else>
          </action>
          <action name="MoveResizeTo">
            <y client="no">-50%</y>
            <x client="no">0</x>
          </action>
        </else></action>
      </keybind>

      <keybind key="W-Down">
        <action name="Raise"/>
        <action name="If"><query target="default">
          <maximized>no</maximized>
          <maximizedhorizontal>yes</maximizedhorizontal>
        </query><then>
          <action name="Maximize"/>
        </then><else>
          <action name="If"><query target="default">
            <maximizedvertical>no</maximizedvertical>
          </query><then>
            <action name="Maximize"><direction>horizontal</direction></action>
          </then></action>
          <action name="Unmaximize"><direction>vertical</direction></action>
          <action name="If">
            <query target="default"><name>qterminal</name></query>
            <then><action name="MoveResizeTo"><height client="no">1/2</height></action></then>
            <else><action name="MoveResizeTo"><height client="no">1/2</height></action></else>
          </action>
          <action name="MoveResizeTo">
            <y client="no">50%</y>
            <y client="no">-0</y>
          </action>
        </else></action>
      </keybind>

      <!-- Four fixed quadrants: Super + numeric keypad layout. -->
      <keybind key="W-KP_7">
        <action name="MoveResizeTo">
          <x client="no">0</x>
          <y client="no">0</y>
          <width client="no">1/2</width>
          <height client="no">1/2</height>
        </action>
      </keybind>

      <keybind key="W-KP_9">
        <action name="MoveResizeTo">
          <x client="no">-0</x>
          <y client="no">0</y>
          <width client="no">1/2</width>
          <height client="no">1/2</height>
        </action>
      </keybind>

      <keybind key="W-KP_1">
        <action name="MoveResizeTo">
          <x client="no">0</x>
          <y client="no">-0</y>
          <width client="no">1/2</width>
          <height client="no">1/2</height>
        </action>
      </keybind>

      <keybind key="W-KP_3">
        <action name="MoveResizeTo">
          <x client="no">-0</x>
          <y client="no">-0</y>
          <width client="no">1/2</width>
          <height client="no">1/2</height>
        </action>
      </keybind>
    </root>
  '';

  patchedOpenboxRc = nixpkgsPkgs.runCommand "openbox-rc.xml" {
    nativeBuildInputs = [ nixpkgsPkgs.python3 ];
  } ''
    python3 - <<'EOF'
    import os
    import xml.etree.ElementTree as ET

    base_path = "${nixpkgsPkgs.openbox}/etc/xdg/openbox/rc.xml"
    frag_path = "${snapFragment}"

    ET.register_namespace("", "http://openbox.org/3.4/rc")
    tree = ET.parse(base_path)
    root = tree.getroot()
    ns = {"ob": "http://openbox.org/3.4/rc"}

    keyboard = root.find("ob:keyboard", ns)
    if keyboard is None:
        raise RuntimeError("Could not find <keyboard> in Openbox rc.xml")
    frag_root = ET.parse(frag_path).getroot()

    for elem in frag_root:
        keyboard.append(elem)

    tree.write(os.environ["out"], encoding="utf-8", xml_declaration=True)
    EOF
  '';
in
{
  xdg.configFile."openbox/rc.xml".source = patchedOpenboxRc;
}
