"""Check the Lean proof and generate plus_comm.v using emitted Cangjie."""
from pathlib import Path
import sys

TASK = Path(__file__).resolve().parent
sys.path.insert(0, str(TASK.parent))
from prepare_cangjie import prepare_bytes

if __name__ == "__main__":
    prepare_bytes(TASK, Path(sys.argv[1]).resolve(), "plus_comm.v")
