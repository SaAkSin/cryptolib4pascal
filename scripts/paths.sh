# Sets PACKAGE_PATHS to the folders of the units, as Arti Studio passes them. Source this from the
# root of the repository.
# The sources of the packages it needs are looked for next to this repository.
# HASHLIB and SIMPLEBASELIB choose other folders.
HASHLIB=${HASHLIB:-../hashlib4pascal}
SIMPLEBASELIB=${SIMPLEBASELIB:-../simplebaselib4pascal}
PACKAGE_PATHS=
for folder in $(find src "$HASHLIB/src" "$SIMPLEBASELIB/src" -name '*.pas' | sed 's|/[^/]*$||' | LC_ALL=C sort -u); do
  PACKAGE_PATHS="$PACKAGE_PATHS -Fu$folder -Fi$folder"
done
