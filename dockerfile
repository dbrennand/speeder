FROM golang:alpine@sha256:116c17d8c68fa18fe4d06e6701246279c4640780f2b45d91282fa33b3bc8e3b1 as build
# Set working directory
WORKDIR /
# Required to clone the librespeed/speedtest-cli repo and install GCC to build the CLI
RUN apk add --no-cache git build-base
# Clone the librespeed/speedtest-cli repo
# renovate: datasource=github-releases depName=librespeed/speedtest-cli
RUN git clone --branch v1.0.15 https://github.com/librespeed/speedtest-cli.git
WORKDIR /speedtest-cli
# Build the librespeed CLI binary
RUN go build -o librespeed main.go

FROM ghcr.io/astral-sh/uv:python3.13-alpine@sha256:8d426e70ae19a7def674e86256c2eab0771f079b613932431667b1552fb284f9
COPY pyproject.toml /
COPY uv.lock /
COPY speeder.py /
WORKDIR /
RUN uv sync --no-dev
# Copy the librespeed CLI binary to the Python image to reduce size
COPY --from=build /speedtest-cli/librespeed .
# Run speedtest script
CMD ["uv", "run", "--no-dev", "speeder.py"]
