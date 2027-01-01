"""Read the pinned QDK header without executing its installer."""
import gzip, re, sys
from pathlib import Path
b = Path(sys.argv[1]).read_bytes()
header = b[:4320]
start = int(re.search(rb'script_len=(\d+)', header)[1]) + int(re.search(rb'expr \$script_len \+ (\d+)', header)[1])
size = int(re.search(rb'head -c (\d+)', header)[1])
data = b[start:start+size]
gzip.decompress(data)
sys.stdout.buffer.write(data)
