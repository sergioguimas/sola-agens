# syntax=docker/dockerfile:1
# Estágio de build: Go estático (sem cgo), módulos em cache própria.
# Versão exata e fixada por digest: a tag 1.26 flutua; atualizar junto com o go.mod.
FROM golang:1.26.12@sha256:5f240956f965ebed294243ca174e775f8357e25d3a7bce8923d69c0909b08f7f AS build
# A imagem oficial define GOTOOLCHAIN=local, que ignora a linha toolchain do go.mod;
# com auto, o go.mod é a fonte da versão e uma atualização lá vale também aqui.
ENV GOTOOLCHAIN=auto
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
# /out/data é criado aqui porque a imagem final não tem shell para mkdir/chown.
RUN mkdir -p /out/data \
  && CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/sola-agens .

# Imagem final: distroless estática, usuário não-root (uid/gid 65532).
# Fixada por digest para o build ser reprodutível; atualizar o digest junto com o Go.
FROM gcr.io/distroless/static-debian13:nonroot@sha256:aafe993665bf6200db38a02c11a9351e782a84b6a45e7f33b6695638c88e3931
COPY --from=build /out/sola-agens /sola-agens
COPY agentes/ /agentes/
# /data pertence ao nonroot; um volume nomeado novo herda este dono.
COPY --from=build --chown=65532:65532 /out/data /data
ENV AGENS_DATA_DIR=/data \
    AGENS_AGENTES_DIR=/agentes \
    AGENS_LISTEN=0.0.0.0:4100
VOLUME /data
EXPOSE 4100
USER nonroot:nonroot
# Sem shell nem curl: o próprio binário faz o GET em /health (sem carregar a config).
# start-period cobre o boot (download da OpenAPI do Eliza, até 5 tentativas).
HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 CMD ["/sola-agens","health"]
ENTRYPOINT ["/sola-agens"]
