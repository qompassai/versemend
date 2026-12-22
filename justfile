# Generate the SCIP index that bloch consumes, on demand.
# The index is a generated artefact: gitignored, never committed.
# bloch reads .scip/index.scip first, so the index lands there
# (Diver's root-index form serves its own dev.scip layer; this
# repo's consumer is bloch).
scip:
    #!/usr/bin/env bash
    set -euo pipefail
    mkdir -p .scip
    if command -v scip-lua >/dev/null 2>&1; then
        scip-lua index .
        mv -f index.scip .scip/index.scip
    else
        echo "scip: no SCIP indexer found (need scip-lua on PATH)" >&2
        exit 1
    fi
