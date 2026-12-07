FROM ghcr.io/gohugoio/hugo:v0.154.5@sha256:53dc48ef4d550835b0e54b0f6b41e22e5160e27065d0691b220a713218eb059d AS build

WORKDIR /src
COPY --chown=1000:1000 . .
USER 1000:1000
ENV HUGO_RESOURCEDIR=/tmp/hugo-resources
RUN --network=none hugo --noBuildLock --cacheDir /tmp/hugo-cache --destination /tmp/public

FROM ghcr.io/nginx/nginx-unprivileged:1.30.8-alpine-slim@sha256:b0e2380aaf8e6e64528e8e3bd2ca580c358b510388395d65aead739a0eb56b7b

COPY nginx.conf /etc/nginx/nginx.conf
COPY --from=build /tmp/public/ /srv/site/
USER 101:101
ENTRYPOINT ["nginx"]
CMD ["-g", "daemon off;"]
