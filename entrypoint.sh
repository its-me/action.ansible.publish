#!/bin/sh
# Builds an Ansible collection and publishes it to Ansible Galaxy.
set -eu

cd "$GITHUB_WORKSPACE/$COLLECTION_PATH"

if [ ! -f galaxy.yml ]; then
  echo "::error::galaxy.yml not found in $COLLECTION_PATH"
  exit 1
fi

# Read the collection metadata from galaxy.yml.
eval "$(python3 -c '
import shlex, yaml
with open("galaxy.yml") as f:
    galaxy = yaml.safe_load(f)
for key in ("namespace", "name", "version"):
    print(f"{key.upper()}={shlex.quote(str(galaxy[key]))}")
')"

if [ -n "$TAG" ] && [ "$TAG" != "v$VERSION" ] && [ "$TAG" != "$VERSION" ]; then
  echo "::error::Tag $TAG does not match galaxy.yml version $VERSION, expected v$VERSION"
  exit 1
fi

OUTPUT_DIR=$(mktemp -d)
ansible-galaxy collection build --force --output-path "$OUTPUT_DIR"
ARTIFACT="$OUTPUT_DIR/$NAMESPACE-$NAME-$VERSION.tar.gz"

URL=""
case "$SERVER" in
  https://galaxy.ansible.com | https://galaxy.ansible.com/*)
    URL="https://galaxy.ansible.com/ui/repo/published/$NAMESPACE/$NAME/?version=$VERSION"
    ;;
esac

{
  echo "namespace=$NAMESPACE"
  echo "name=$NAME"
  echo "version=$VERSION"
  echo "url=$URL"
} >> "$GITHUB_OUTPUT"

if [ "$DRY_RUN" = "true" ]; then
  echo "::notice::Dry run: built $NAMESPACE.$NAME $VERSION, not published"
  exit 0
fi

if [ -z "${GALAXY_API_KEY:-}" ]; then
  echo "::error::api-key is required unless dry-run is true"
  exit 1
fi

ansible-galaxy collection publish "$ARTIFACT" --server "$SERVER" --token "$GALAXY_API_KEY"
echo "::notice::Published $NAMESPACE.$NAME $VERSION"
