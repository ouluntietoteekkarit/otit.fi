# Sama Hugo-image kuin repon omassa Compose-tiedostossa.
FROM hugomods/hugo:non-root AS build

# Root vain build-vaiheessa. Nginx-runtime käyttää edelleen USER nginx.
USER root
WORKDIR /src

COPY config.toml ./
COPY content/ ./content/
COPY layouts/ ./layouts/
COPY themes/ ./themes/
COPY static/ ./static/

ARG BASE_URL="http://localhost:8080/"

RUN hugo --baseURL "$BASE_URL" --destination /site \
    && test -f /site/index.html


FROM nginx:stable-alpine AS runtime

RUN rm -rf /usr/share/nginx/html/*

COPY nginx.conf /etc/nginx/nginx.conf

COPY --from=build /site/ /usr/share/nginx/html/

USER nginx

EXPOSE 8080

ENTRYPOINT ["nginx"]
CMD ["-g", "daemon off;"]