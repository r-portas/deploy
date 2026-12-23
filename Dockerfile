# AOT compilation can't cross-compile, so build on Alpine to get a musl executable for the release image
FROM oven/bun:1-alpine AS build
WORKDIR /usr/src/app

# copy manifests first so the install layer is cached until dependencies change
COPY package.json bun.lock ./
RUN bun install --frozen-lockfile
COPY . .

ENV NODE_ENV=production
RUN bun run build:exe

# the executable embeds the Bun runtime, server code and public assets, so it only needs the C++ runtime
FROM alpine:3.24 AS release
RUN apk add --no-cache libstdc++
ENV NODE_ENV=production PORT=3000
COPY --from=build /usr/src/app/.output/deploy /usr/local/bin/deploy

EXPOSE 3000/tcp
ENTRYPOINT [ "deploy" ]
