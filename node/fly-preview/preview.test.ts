import { expect, test } from 'bun:test';
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';

const dockerfile = join(import.meta.dir, 'Dockerfile');

function fixture(workspaces: boolean) {
    const root = mkdtempSync(join(tmpdir(), 'fly-preview-'));
    const image = 'shared-fly-preview-test:' + (workspaces ? 'workspaces' : 'single');
    const write = (path: string, value: unknown) => {
        const file = join(root, path);
        mkdirSync(dirname(file), { recursive: true });
        writeFileSync(file, JSON.stringify(value));
    };
    try {
        write('package.json', {
            name: 'preview-fixture',
            private: true,
            dependencies: { 'is-number': '7.0.0' },
            packageManager: 'bun@1.5.0',
            scripts: {
                build: 'bun -e "Bun.write(\'built.txt\', process.env.NEXT_PUBLIC_APP_URL ?? \'missing\')"',
                start: 'bun -e "console.log(await Bun.file(\'built.txt\').text())"',
            },
            ...(workspaces ? {
                workspaces: ['apps/*', 'packages/*'],
                devDependencies: { turbo: '2.11.17' },
            } : {}),
        });
        if (workspaces) {
            write('turbo.json', { tasks: { build: {} } });
            write('apps/api/package.json', { name: '@fixture/api', version: '1.0.0', dependencies: { '@fixture/shared': 'workspace:*' } });
            write('apps/web/package.json', { name: '@fixture/web', version: '1.0.0' });
            write('apps/excluded/package.json', { name: '@fixture/excluded', version: '1.0.0' });
            write('packages/shared/package.json', { name: '@fixture/shared', version: '1.0.0' });
        }
        execFileSync('bun', ['install', '--lockfile-only', '--ignore-scripts'], { cwd: root, stdio: 'inherit' });
        const args = ['build', '-f', dockerfile, '-t', image, '--build-arg', 'PREVIEW_ORIGIN=https://preview.example'];
        if (workspaces) {
            args.push('--build-arg', 'BUN_VERSION=1.5.0', '--build-arg', 'PREVIEW_WORKSPACES=@fixture/api @fixture/web');
        }
        execFileSync('docker', [...args, root], { stdio: 'inherit' });
        expect(execFileSync('docker', ['run', '--rm', image], { encoding: 'utf8' }).trim()).toBe('https://preview.example');
        if (workspaces) {
            execFileSync('docker', ['run', '--rm', '--entrypoint', 'sh', image, '-c', 'test -f apps/api/package.json && test -f apps/web/package.json && test -f packages/shared/package.json && test ! -e apps/excluded'], { stdio: 'inherit' });
        }
    } finally {
        rmSync(root, { recursive: true, force: true });
    }
}

test('existing single-package preview build', () => fixture(false), 300_000);
test('pruned multi-workspace preview build', () => fixture(true), 300_000);
