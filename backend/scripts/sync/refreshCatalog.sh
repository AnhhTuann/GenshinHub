#!/usr/bin/env bash
# Run after npm ci in backend, without database or storage credentials.
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
version=$(npm view genshin-db@latest version --registry=https://registry.npmjs.org)
[[ "$version" =~ ^5\.[0-9]+\.[0-9]+$ ]] || { echo 'Unsupported catalog version'; exit 1; }
pkg=node_modules/genshin-db
installed=$(node -p "require('./$pkg/package.json').version")
[[ "$(printf '%s\n' "$installed" "$version" | sort -V | head -1)" == "$installed" ]] || exit 1
echo "Catalog $installed -> $version"
npm pack "genshin-db@$version" --ignore-scripts --silent --pack-destination "$tmp" --registry=https://registry.npmjs.org
# Never install or execute code from the floating version.
tar -xOzf "$tmp/genshin-db-$version.tgz" package/src/min/data.min.json > "$tmp/catalog.json"
node - "$tmp/catalog.json" "$version" <<'NODE'
const fs = require('node:fs');
const dir = 'node_modules/genshin-db';
const data = JSON.parse(fs.readFileSync(process.argv[2], 'utf8')).data;
for (const lang of ['English', 'Vietnamese']) {
  for (const [kind, min] of Object.entries({characters:100, weapons:240, artifacts:55})) {
    if (Object.keys(data?.[lang]?.[kind] ?? {}).length < min) throw Error('Incomplete catalog: '+lang+'/'+kind);
  }
}
const file = dir + '/package.json';
const pkg = JSON.parse(fs.readFileSync(file, 'utf8'));
pkg.version = process.argv[3];
fs.copyFileSync(process.argv[2], dir + '/src/min/data.min.json');
fs.writeFileSync(file, JSON.stringify(pkg));
NODE
