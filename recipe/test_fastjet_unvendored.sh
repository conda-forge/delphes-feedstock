#!/usr/bin/env bash
# Fail if libDelphes defines FastJet symbols itself instead of importing them
# from the FastJet shared libraries. A second definition of the fastjet::
# symbols in libDelphes clashes with fastjet-cxx in the same process.
# c.f. https://github.com/conda-forge/delphes-feedstock/issues/20
set -euo pipefail

# Mangled names of everything in namespace fastjet, e.g. _ZN7fastjet9PseudoJetC1Ev
# (Mach-O adds a leading underscore). Does not match symbols that only take
# FastJet types as arguments, e.g. _ZN9PuppiAlgo3addERKN7fastjet9PseudoJetERKdj
fastjet_symbols='_?_Z[A-Z]*7fastjet'

# Weak definitions are excluded: they are inline functions and templates from
# the FastJet headers, which every library that uses FastJet contains
symbols="$(llvm-nm --extern-only --no-weak "${PREFIX}/lib/libDelphes${SHLIB_EXT}")"

# Any symbol type other than U (undefined) is a definition
if grep -E " [^U] ${fastjet_symbols}" <<< "${symbols}"; then
    echo "ERROR: libDelphes defines the FastJet symbols listed above" >&2
    exit 1
fi

# libDelphes must import FastJet symbols instead
grep -q -E " U ${fastjet_symbols}" <<< "${symbols}"
