"""Select stable PyPI releases and lock compatible CPython 3.11 wheels."""
import json, re, sys, urllib.request
from pathlib import Path


def metadata(name, version=''):
    url = f'https://pypi.org/pypi/{name}/{version + "/" if version else ""}json'
    with urllib.request.urlopen(url, timeout=30) as r:
        return json.load(r)


def version_tuple(s):
    if not re.fullmatch(r'[0-9]+\.[0-9]+\.[0-9]+', s):
        raise ValueError(s)
    return tuple(map(int, s.split('.')))


def pin(name, version):
    for item in metadata(name, version)['urls']:
        f = item['filename']
        if item['yanked'] or not f.endswith('.whl'):
            continue
        py, abi, plat = f[:-4].rsplit('-', 3)[1:]
        if not {'py3', 'cp311'}.intersection(py.split('.')) or abi not in ('none', 'cp311', 'abi3'):
            continue
        if not {'any', 'manylinux2014_x86_64', 'manylinux_2_17_x86_64'}.intersection(plat.split('.')):
            continue
        return f"{name}=={version} --hash=sha256:{item['digests']['sha256']}"
    raise ValueError(f'No supported wheel for {name} {version}')


if __name__ == '__main__':
    current = Path('VERSION').read_text().strip()
    if sys.argv[1] == 'latest':
        latest = metadata('duplicity')['info']['version']
        print(latest if version_tuple(latest) > version_tuple(current) else current)
    elif sys.argv[1] == 'deps':
        for line in Path('deps.in').read_text().splitlines():
            print(pin(*line.split('==')))
    else:
        version_tuple(sys.argv[1])
        print(pin('duplicity', sys.argv[1]))
