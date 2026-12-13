FROM ghcr.io/its-me/ansible:core

COPY entrypoint.sh /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
