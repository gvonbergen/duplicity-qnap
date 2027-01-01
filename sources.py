"""Collect corresponding sources and reject unreviewed license/native changes."""
import hashlib
import io
from pathlib import Path
import shutil
import subprocess
import sys
import tarfile
import urllib.request
from upstream import metadata, version_tuple


def require(ok, message):
    if not ok:
        raise SystemExit('Release blocked: ' + message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def fetch(url, expected):
    with urllib.request.urlopen(url, timeout=60) as r:
        data = r.read()
    require(digest(data) == expected, url)
    return data


version = sys.argv[1]
version_tuple(version)
site = Path('work/pkg/x86_64/site')
license_file = site / f'duplicity-{version}.dist-info/licenses/COPYING'
require(digest(license_file.read_bytes()) == '3fb1ae6bd945f72ca3e247498c4c1f678539ee97fba364ecb042817616404001', 'Duplicity license changed')
lib = site / 'duplicity.libs/librsync-7a6f72b4.so.2.3.4'
require(digest(lib.read_bytes()) == '4348af32120597afefc43eb15ef3449ae192dfc51dd4a825abf3c561a72c9e80', 'librsync changed')
require(set(site.rglob('*.so*')) == {lib, site / 'duplicity/_librsync.cpython-311-x86_64-linux-gnu.so'}, 'native inventory changed')
for d in site.glob('*.dist-info'):
    require(any(p.is_file() and p.name.upper().startswith(('LICENSE', 'COPYING')) for p in d.rglob('*')), f'missing license: {d}')

out = Path('work/sources')
if out.exists():
    shutil.rmtree(out)
out.mkdir()
for name, v, pin in [('duplicity', version, '2ab85e429c72d2398f6b7627b8e2b99026bcd5c909749c15085fc569777a2861' if version == '3.2.2' else None),
                     ('certifi', '2026.11.20', 'af1cb240a8133f105aa52684a3a3258339d7f2fd0bd4e2812698ff5cf5588c4e')]:
    item, = [x for x in metadata(name, v)['urls'] if x['packagetype'] == 'sdist' and not x['yanked']]
    data = fetch(item['url'], pin or item['digests']['sha256'])
    if name == 'duplicity':
        with tarfile.open(fileobj=io.BytesIO(data)) as archive:
            require(archive.extractfile(f'duplicity-{v}/COPYING').read() == license_file.read_bytes(), 'source license differs')
    (out / f'{name}-{v}.tar.gz').write_bytes(data)
(out / 'librsync-2.3.4.tar.gz').write_bytes(fetch('https://codeload.github.com/librsync/librsync/tar.gz/e364852674780e43d578e4239128ff7014190ed3', '1e3a727a2005f00df3292c89e2dfb9babb18b42d9f81e5539c1bddabac06e984'))
for repo, name in [('QDK', 'QDK'), ('.', 'packaging')]:
    subprocess.run(['git', '-C', repo, 'archive', '--format=tar.gz', 'HEAD'], stdout=(out / (name + '.tar.gz')).open('wb'), check=True)
shutil.copy('work/engine.lock', out / 'duplicity.lock')
shutil.copy('NOTICES.md', out)
shutil.make_archive('work/sources', 'gztar', 'work', 'sources')
