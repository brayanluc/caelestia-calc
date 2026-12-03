#!/usr/bin/env fish

set -l repo_dir (realpath (dirname (status -f)))
set -l app_dir ~/.local/share/caelestia-calc
set -l bin_dir ~/.local/bin
set -l state_dir ~/.local/state/caelestia

mkdir -p $app_dir $bin_dir $state_dir

if test "$repo_dir" != (realpath $app_dir)
    cp -f $repo_dir/*.qml $repo_dir/qmldir $app_dir/
end

install -Dm755 $repo_dir/bin/caelestia-calc $bin_dir/caelestia-calc

echo "Caelestia Calc instalado em $app_dir"
echo ""
echo "Adicione ao ~/.config/caelestia/hypr-user.lua:"
echo "hl.bind(\"SUPER + C\", hl.dsp.exec_cmd(home .. \"/.local/bin/caelestia-calc\"))"
echo "hl.window_rule({"
echo "    name = \"caelestia-calc-float\","
echo "    match = { title = \"^(Caelestia Calc)$\" },"
echo "    float = true,"
echo "    size = { 596, 628 },"
echo "    center = true,"
echo "})"
