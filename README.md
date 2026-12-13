# Ansible Galaxy publish GitHub Action

A GitHub Action that builds an Ansible collection and publishes it to
[Ansible Galaxy](https://galaxy.ansible.com).

It's a Docker container action based on the
[`ghcr.io/its-me/ansible`](https://github.com/its-me?tab=packages) image,
so there's no Python setup or package install on the runner. On a tag, it first checks that the tag matches the collection
version in `galaxy.yml`.

## Usage

### Publish on a version tag

Publishes when a tag like `v1.2.3` is pushed, as a deployment that links to
the published version on Galaxy:

```yaml
name: publish

on:
  push:
    tags: ['v[0-9]+.[0-9]+.[0-9]+']

permissions:
  contents: read

jobs:
  publish:
    runs-on: ubuntu-latest
    environment:
      name: galaxy
      url: ${{ steps.publish.outputs.url }}
    steps:
      - uses: actions/checkout@v7
      - id: publish
        uses: its-me/action.ansible.publish@v0
        with:
          api-key: ${{ secrets.GALAXY_API_KEY }}
```

### Check that a collection builds

Builds the collection without publishing it, e.g. on pull requests:

```yaml
      - uses: actions/checkout@v7
      - uses: its-me/action.ansible.publish@v0
        with:
          dry-run: true
```

## Inputs

| Name      | Description                                                                                  | Default                                        |
| --------- | -------------------------------------------------------------------------------------------- | ---------------------------------------------- |
| `api-key` | Ansible Galaxy API key. Required unless `dry-run` is `true`.                                 | _(unset)_                                      |
| `path`    | Directory of the collection (with `galaxy.yml`), relative to the workspace.                  | `.`                                            |
| `tag`     | Git tag that must match the collection version, as `v1.2.3` or `1.2.3`. Empty to skip the check. | The pushed tag, or empty if the run isn't for a tag |
| `server`  | Galaxy server API URL.                                                                       | `https://galaxy.ansible.com/api/`              |
| `dry-run` | Set to `true` to build and check the collection without publishing it.                       | `false`                                        |

## Outputs

| Name        | Description                                                                         |
| ----------- | ----------------------------------------------------------------------------------- |
| `namespace` | Collection namespace.                                                               |
| `name`      | Collection name.                                                                    |
| `version`   | Collection version.                                                                 |
| `url`       | Galaxy page of the published version. Empty for servers other than galaxy.ansible.com. |

The collection is built inside the container, so the workspace stays
clean. Docker container actions run as root and need a Linux runner.

## License

[MIT](LICENSE)
