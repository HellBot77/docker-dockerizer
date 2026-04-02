FROM alpine/git AS base

ARG TAG=latest
RUN git clone https://github.com/easypanel-io/dockerizer.git && \
    cd dockerizer && \
    ([[ "$TAG" = "latest" ]] || git checkout ${TAG}) && \
    rm -rf .git && \
    sed -i '/basePath/d' next.config.js

FROM --platform=$BUILDPLATFORM node:alpine AS build

WORKDIR /dockerizer
COPY --from=base /git/dockerizer .
RUN npm ci && \
    npm run build

FROM joseluisq/static-web-server

COPY --from=build /dockerizer/dist ./public
