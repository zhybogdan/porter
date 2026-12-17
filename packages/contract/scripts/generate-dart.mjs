// Generates the Dart client in ./dart from ./openapi.json, then writes the
// models' fromJson/toJson with build_runner. Run through
// `pnpm --filter @porter/contract run generate:dart`.
//
// A script rather than a one-line package.json command because of where the
// generator looks for its settings: openapi-generator-cli reads
// openapitools.json from $PWD, else $INIT_CWD, and only then from its real
// working directory. Both variables name where the command was started --
// the repository root, for the contract check. There it finds no settings,
// makes an empty openapitools.json and fails with "Required option '-i' is
// missing". Here both are this package.
import { spawnSync } from 'node:child_process';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const packageDir = join(dirname(fileURLToPath(import.meta.url)), '..');
const dartDir = join(packageDir, 'dart');

function run(command, cwd) {
  console.log(`› ${command}`);
  const result = spawnSync(command, {
    cwd,
    shell: true,
    stdio: 'inherit',
    env: { ...process.env, PWD: packageDir, INIT_CWD: packageDir },
  });
  if (result.status !== 0) process.exit(result.status ?? 1);
}

run('pnpm exec openapi-generator-cli generate --generator-key dart', packageDir);
run('dart pub get', dartDir);
run('dart run build_runner build --delete-conflicting-outputs', dartDir);
