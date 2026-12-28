
import subprocess
import sys
import time
from pathlib import Path

batch_dir = Path(sys.argv[1])
root = sys.argv[2]
start = int(sys.argv[3])
end = int(sys.argv[4])

for i in range(start, end + 1):

    name = f"batch_{i:02d}.csv"
    target = root + "/incoming/" + name
    staged = root + "/staging/" + name

    exists = subprocess.run(
        ["hdfs", "dfs", "-test", "-e", target]
    ).returncode == 0

    if exists:
        print("Already uploaded:", name)
        continue

    subprocess.run([
        "hdfs", "dfs", "-put", "-f",
        str(batch_dir / name), staged
    ], check=True)

    subprocess.run([
        "hdfs", "dfs", "-mv", staged, target
    ], check=True)

    print("Uploaded:", name, flush=True)
    time.sleep(1)
