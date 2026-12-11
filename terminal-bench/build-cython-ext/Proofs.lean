import Cjr.Cangjie.ByteArtifact

namespace BuildCythonExt
open Cjr Cjr.Cangjie.ByteArtifact

def upstream := "https://github.com/SPOCKnots/pyknotid.git"
def tag := "0.5.3"
def numpy := "2.3.0"
def extensions := ["chelpers", "ccomplexity", "cinvariants"]

def edits : List (String × String × String) := [
  ("pyknotid/spacecurves/spacecurve.py", "np.float", "float"),
  ("pyknotid/spacecurves/periodiccell.py", "np.int", "int"),
  ("pyknotid/spacecurves/ccomplexity.pyx", "np.int", "np.dtype('l')"),
  ("pyknotid/make/torus.py", "from fractions import gcd", "from math import gcd"),
  ("pyknotid/spacecurves/spacecurve.py", "n.float", "float"),
  ("pyknotid/invariants.py", "n.float", "float"),
  ("pyknotid/invariants.py", "n.complex", "complex"),
  ("pyknotid/spacecurves/openknot.py", "n.int", "int"),
  ("pyknotid/spacecurves/knot.py", "n.int", "int"),
  ("pyknotid/representations/representation.py", "n.int", "int"),
  ("pyknotid/representations/dtnotation.py", "n.int", "int"),
  ("pyknotid/make/periodic_knot.py", "n.float", "float")]

theorem requested_releases : tag = "0.5.3" ∧ numpy = "2.3.0" := by decide

theorem extension_contract :
    extensions = ["chelpers", "ccomplexity", "cinvariants"] ∧
    edits[2]?.map (fun e => e.2.2) = some "np.dtype('l')" := by decide

/-- NumPy's 'l' dtype uses C long storage for the extension's typed
memoryview, and built-in scalar aliases preserve the Python dtype requests.
Cython and Python supply the extension compilation and module loading. -/
def script : String := "#!/bin/sh\nset -eu\ncd /app\n" ++
  s!"git clone --depth 1 --branch '{tag}' '{upstream}' /app/pyknotid\n" ++
  "cd /app/pyknotid\n" ++
  s!"python -m pip install 'numpy=={numpy}' 'Cython>=3.0,<4' 'scipy==1.15.3' setuptools wheel\n" ++
  String.join (edits.map fun (name, before, after) =>
    s!"sed -i \"s/\\<{before.replace "." "\\."}\\>/{after}/g\" '{name}'\n") ++
  "python - <<'CJR_PLANAR'\nfrom pathlib import Path\n" ++
  "path = Path('pyknotid/representations/representation.py')\n" ++
  "source = path.read_text()\nfirst = source.index('        for node, data in g.nodes(data=True):')\n" ++
  "edges = source.index('        for n1, n2, data in g.edges(data=True):', first)\n" ++
  "vertices, suffix = source[first:edges], source[edges:]\n" ++
  "for key in ('pos', 'start', 'end'):\n" ++
  "    attribute = {'pos': 'position'}.get(key, key)\n" ++
  "    vertices = vertices.replace(f\"data['{key}']\", f\"data['vertex_{attribute}']\")\n" ++
  "    suffix = suffix.replace(f\"data['{key}']\", f\"data['edge_{attribute}']\", 1)\n" ++
  "path.write_text(source[:first] + vertices + suffix)\nCJR_PLANAR\n" ++
  s!"python -m pip install --no-build-isolation 'numpy=={numpy}' .\n" ++
  "cd /tmp\npython - <<'PY'\nfrom importlib.machinery import ExtensionFileLoader\n" ++
  "from importlib.util import find_spec\n" ++
  String.join (extensions.map fun name =>
    let parent := if name == "cinvariants" then "pyknotid" else "pyknotid.spacecurves"
    s!"assert isinstance(find_spec('{parent}.{name}').loader, ExtensionFileLoader)\n") ++
  "PY\n"

def bytes := script.toUTF8.data.toList
theorem emitted_setup (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end BuildCythonExt
