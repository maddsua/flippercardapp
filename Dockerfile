ARG APP_VERSION="development"
ARG APP_BUILD_TS="unknown"
ARG APP_SOURCE_VCS
ARG APP_SOURCE_REPO

# build app frontend

FROM node:22-alpine3.22 as app-builder

ARG APP_VERSION
ARG APP_BUILD_TS
ARG APP_SOURCE_VCS
ARG APP_SOURCE_REPO

WORKDIR /app

COPY ./app .

RUN npm ci

ENV VITE_APP_VERSION=${APP_VERSION}
ENV VITE_APP_BUILD_TS=${APP_BUILD_TS}
ENV VITE_APP_PLATFORM="docker-containerized"

ENV VITE_APP_SOURCE_VCS=${APP_SOURCE_VCS}
ENV VITE_APP_SOURCE_REPO=${APP_SOURCE_REPO}

RUN npm run build

# build backend service

FROM golang:1.26.3-alpine as svc-builder

ARG APP_VERSION
ARG APP_BUILD_TS

WORKDIR /app

COPY . .

COPY --from=app-builder /app/dist /app/cmd/service/web/dist

RUN apk add --no-cache make build-base libwebp-dev

ENV CGO_ENABLED=1

RUN go build -v -ldflags "-s -w -X main.Version=${APP_VERSION} -X main.BuildTS=${APP_BUILD_TS}" -o service ./cmd/service

FROM alpine:3.23.4

WORKDIR /app

COPY --from=svc-builder /app/service /app

RUN apk add --no-cache ca-certificates libwebp

CMD  ["/app/service"]
