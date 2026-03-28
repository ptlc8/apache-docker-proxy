FROM nginxproxy/docker-gen

# Install docker CLI to manage networks
USER root
RUN apk add --no-cache docker-cli

COPY ./config.toml /etc/docker-gen/config.toml
COPY ./templates /etc/docker-gen/templates
COPY ./docker-entrypoint.sh /app/docker-entrypoint.sh

RUN chmod +x /app/docker-entrypoint.sh

ENTRYPOINT ["/app/docker-entrypoint.sh"]
CMD ["-config", "/etc/docker-gen/config.toml"]